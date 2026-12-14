import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:scoreboard_api/scoreboard_api.dart';

import 'api_client.dart';
import 'mappers.dart';

/// Durable fallback for the authenticated identity so the app can still
/// start offline with the previously signed-in user.
abstract interface class CachedUserStore {
  Future<String?> readUserJson();

  Future<void> writeUserJson(String userJson, String token);

  Future<void> clear();
}

final class ServerAuthRepository implements AuthRepository {
  ServerAuthRepository(this._client, {CachedUserStore? userStore})
      : _userStore = userStore;

  final ScoreboardApiClient _client;
  final CachedUserStore? _userStore;
  User? currentUser;

  @override
  Future<User> login(String username, String password) async {
    final response =
        await _client.login(LoginRequest(username: username, password: password));
    currentUser = toDomainUser(response.user);
    await _persistSession(currentUser!);
    return currentUser!;
  }

  @override
  Future<void> logout() async {
    _client.logout().ignore();
    currentUser = null;
    await _userStore?.clear();
  }

  @override
  Future<User?> getSession() async {
    try {
      final dto = await _client.me();
      currentUser = toDomainUser(dto);
      final token = await _client.activeToken();
      if (token != null) await _persistSession(currentUser!, token);
      return currentUser;
    } on SessionExpiredException {
      currentUser = null;
      await _userStore?.clear();
      return null;
    } on AuthException {
      currentUser = null;
      await _userStore?.clear();
      return null;
    } on NetworkException {
      // Offline startup: fall back to the previously signed-in user.
      return _readCachedUser();
    }
  }

  Future<void> _persistSession(User user, [String? token]) async {
    final store = _userStore;
    if (store == null) return;
    final effectiveToken = token ?? await _client.activeToken();
    if (effectiveToken == null) return;
    await store.writeUserJson(jsonEncode(userDtoEquivalent(user)), effectiveToken);
  }

  Future<User?> _readCachedUser() async {
    final store = _userStore;
    if (store == null) return null;
    final raw = await store.readUserJson();
    if (raw == null) return null;
    try {
      currentUser = toDomainUser(UserDto.fromJson(
          jsonDecode(raw) as Map<String, dynamic>));
      return currentUser;
    } on Object {
      return null;
    }
  }

  static Map<String, dynamic> userDtoEquivalent(User user) => {
        'id': user.id,
        'username': user.username,
        'role': user.isAdmin ? 'admin' : 'guest',
        'active': user.active,
      };
}


