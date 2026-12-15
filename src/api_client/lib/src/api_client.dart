import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:scoreboard_api/scoreboard_api.dart';

import 'mappers.dart';
import 'server_auth_repository.dart';
import 'token_store.dart';

final class ScoreboardApiClient {
  ScoreboardApiClient(
    this._http, {
    required this._baseUrl,
    required this._tokenStore,
    this._onUnauthorized,
    this.userStore,
    this.timeout = const Duration(seconds: 15),
  });

  final http.Client _http;
  final Uri _baseUrl;
  final TokenStore _tokenStore;

  /// Optional durable fallback used by auth repositories to persist the
  /// signed-in identity for offline startup.
  final CachedUserStore? userStore;
  final Duration timeout;
  final void Function()? _onUnauthorized;
  String? _token;

  Future<String?> _resolveToken() async {
    final cached = _token;
    if (cached != null) return cached;
    final stored = await _tokenStore.readToken();
    _token = stored;
    return stored;
  }

  Future<void> _clearStoredToken() async {
    _token = null;
    _tokenStore.clear().ignore();
  }

  Future<LoginResponse> login(LoginRequest request) async {
    final response = await _send<LoginResponse>(
      'POST',
      Endpoints.login(),
      body: request.toJson(),
      auth: false,
      parse: (decoded) =>
          LoginResponse.fromJson(decoded as Map<String, dynamic>),
    );
    _token = response.token;
    await _tokenStore.writeToken(response.token);
    return response;
  }

  Future<void> logout() =>
      _send<void>('POST', Endpoints.logout());

  /// The token currently in use, for persisting the authenticated identity
  /// for offline startup.
  Future<String?> activeToken() => _tokenStore.readToken();

  Future<UserDto> me() => _send<UserDto>(
        'GET',
        Endpoints.me(),
        parse: (decoded) =>
            UserDto.fromJson(decoded as Map<String, dynamic>),
      );

  Future<List<GameDto>> games() => _send<List<GameDto>>(
        'GET',
        Endpoints.games(),
        parse: (decoded) => (decoded as List<dynamic>)
            .map((e) => GameDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<GameDto> game(int id) => _send<GameDto>(
        'GET',
        Endpoints.game(id),
        parse: (decoded) => GameDto.fromJson(decoded as Map<String, dynamic>),
      );

  Future<BoardDto> board(int gameId) => _send<BoardDto>(
        'GET',
        Endpoints.board(gameId),
        parse: (decoded) =>
            BoardDto.fromJson(decoded as Map<String, dynamic>),
      );

  Future<List<ScoreDto>> leaderboard(int gameId) =>
      _send<List<ScoreDto>>(
        'GET',
        Endpoints.leaderboard(gameId),
        parse: (decoded) => (decoded as List<dynamic>)
            .map((e) => ScoreDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<ScoreDto?> score(int id) => _send<ScoreDto?>(
        'GET',
        Endpoints.score(id),
        parse: (decoded) => decoded == null
            ? null
            : ScoreDto.fromJson(decoded as Map<String, dynamic>),
      );

  Future<List<ScoreDto>> myScores() => _send<List<ScoreDto>>(
        'GET',
        Endpoints.myScores(),
        parse: (decoded) => (decoded as List<dynamic>)
            .map((e) => ScoreDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<List<ScoreDto>> allScores() => _send<List<ScoreDto>>(
        'GET',
        Endpoints.scores(),
        parse: (decoded) => (decoded as List<dynamic>)
            .map((e) => ScoreDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  /// Submits a new score. When [idempotencyKey] is provided it is sent as
  /// the `Idempotency-Key` header, so offline retries never create the
  /// submission twice on the server.
  Future<ScoreDto> submitScore(
    int gameId,
    SubmitScoreRequest request, {
    String? idempotencyKey,
  }) =>
      _send<ScoreDto>(
        'POST',
        Endpoints.submit(gameId),
        body: request.toJson(),
        idempotencyKey: idempotencyKey,
        parse: (decoded) =>
            ScoreDto.fromJson(decoded as Map<String, dynamic>),
      );

  /// Withdraws (archives) a submission. When [idempotencyKey] is provided it
  /// is sent as the `Idempotency-Key` header so the server can replay the
  /// safe response of an earlier request with the same key and body instead
  /// of applying the effect twice.
  Future<void> withdrawScore(int id, {String? idempotencyKey}) =>
      _send<void>(
        'POST',
        Endpoints.withdraw(id),
        body: const <String, dynamic>{},
        idempotencyKey: idempotencyKey,
      );

  /// Changes the result of an existing submission in place. Also carries an
  /// [idempotencyKey] so offline retries never apply the change twice.
  Future<ScoreDto> modifyScore(
    int id,
    int value, {
    String? idempotencyKey,
  }) =>
      _send<ScoreDto>(
        'POST',
        Endpoints.modify(id),
        body: {'value': value},
        idempotencyKey: idempotencyKey,
        parse: (decoded) => ScoreDto.fromJson(decoded as Map<String, dynamic>),
      );

  Future<void> approveScore(int id) =>
      _send<void>('POST', Endpoints.approve(id));

  Future<void> rejectScore(int id) =>
      _send<void>('POST', Endpoints.reject(id));

  Future<void> health() =>
      _send<void>('GET', Endpoints.health(), auth: false);

  Future<T> _send<T>(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    bool retried = false,
    String? idempotencyKey,
    T Function(Object? decoded)? parse,
  }) async {
    final headers = <String, String>{'accept': 'application/json'};
    if (body != null) headers['content-type'] = 'application/json';
    if (idempotencyKey != null) {
      headers['idempotency-key'] = idempotencyKey;
    }
    if (auth) {
      final token = await _resolveToken();
      if (token != null) headers['authorization'] = 'Bearer $token';
    }

    final request = http.Request(method, _baseUrl.resolve(path))
      ..headers.addAll(headers);
    if (body != null) request.body = jsonEncode(body);

    final http.StreamedResponse response;
    try {
      response = await _http.send(request).timeout(timeout);
    } on TimeoutException {
      throw NetworkException(
          'The server did not respond in time. Please try again.');
    } catch (_) {
      throw NetworkException(
          'Cannot reach the server. Please check your connection and try again.');
    }

    final bytes = await response.stream.toBytes();
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      if (parse == null) return (null as T);
      return parse(_decodeJson(bytes));
    }

    if (status == 401 && auth && !retried && _token != null) {
      _token = null;
      await _clearStoredToken();
      _onUnauthorized?.call();
      return _send<T>(
        method,
        path,
        body: body,
        auth: auth,
        retried: true,
        idempotencyKey: idempotencyKey,
        parse: parse,
      );
    }

    throw _mapError(status, bytes);
  }

  Object? _decodeJson(List<int> bytes) {
    if (bytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      return null;
    }
  }

  DomainException _mapError(int status, List<int> bytes) {
    final decoded = _decodeJson(bytes);
    if (decoded is Map<String, dynamic>) {
      return toDomainApiError(ApiError.fromJson(decoded));
    }
    return toDomainApiError(const ApiError(
      code: ApiErrorCode.internal,
      message: 'Something went wrong. Please try again later.',
    ));
  }
}
