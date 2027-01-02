import 'dart:async';

import 'package:domain/domain.dart';
import 'package:test/test.dart';

class StubRepository implements Repository {
  @override
  Future<List<Game>> fetchGames() async => const [];

  @override
  Future<Game> fetchGame(int id) async => throw UnimplementedError();

  @override
  Future<Board> fetchBoard(int gameId) async => throw UnimplementedError();

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) async =>
      throw UnimplementedError();

  @override
  Future<Score?> fetchScore(int id) async => throw UnimplementedError();

  @override
  Future<List<Score>> fetchMyScores() async => throw UnimplementedError();

  @override
  Future<List<Score>> fetchAllScores() async => throw UnimplementedError();

  @override
  Future<Score> submitScore(int gameId, int value) async =>
      throw UnimplementedError();

  @override
  Future<Score> modifyScore(int scoreId, int value) async =>
      throw UnimplementedError();

  @override
  Future<void> withdrawScore(int id) async => throw UnimplementedError();

  @override
  Future<void> approveScore(int id) async => throw UnimplementedError();

  @override
  Future<void> rejectScore(int id) async => throw UnimplementedError();

  @override
  User get currentUser => throw UnimplementedError();
}

class ScriptedAuthRepository implements AuthRepository {
  User? nextUser;
  String? nextError;
  bool loggedOut = false;
  bool accountDeleted = false;

  @override
  Future<User> login(String username, String password) async {
    final error = nextError;
    if (error != null) throw AuthException(error);
    return nextUser ?? const User(id: '1', username: 'gost', role: Role.guest);
  }

  @override
  Future<void> logout() async {
    loggedOut = true;
  }

  @override
  Future<User?> getSession() async => nextUser;

  @override
  Future<void> deleteAccount() async {
    final error = nextError;
    if (error != null) throw AuthException(error);
    accountDeleted = true;
  }
}


final class _FailingAuthRepository implements AuthRepository {
  @override
  Future<User> login(String username, String password) async =>
      throw StateError('unreachable');

  @override
  Future<void> logout() async => throw StateError('unreachable');

  @override
  Future<User?> getSession() async => throw StateError('unreachable');

  @override
  Future<void> deleteAccount() async => throw StateError('unreachable');
}

void main() {
  Future<void> pump([int ticks = 20]) async {
    for (var i = 0; i < ticks; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('GamesBloc emits loading and loaded states', () async {
    final bloc = GamesBloc(StubRepository());
    expect(bloc.state, isA<GamesInitial>());
    final states = <GamesState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const GamesLoad());
    await pump();
    await subscription.cancel();
    expect(states, [isA<GamesLoading>(), isA<GamesLoaded>()]);
    expect(bloc.state, isA<GamesLoaded>());
  });

  test('AuthBloc restores a stored session', () async {
    final repo = ScriptedAuthRepository()
      ..nextUser = const User(id: '1', username: 'gost', role: Role.guest);
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthRestore());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthRestoring>(), isA<AuthLoggedIn>()]);
    expect((bloc.state as AuthLoggedIn).user.username, 'gost');
  });

  test('AuthBloc restores to logged out without a session', () async {
    final bloc = AuthBloc(ScriptedAuthRepository());
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthRestore());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthRestoring>(), isA<AuthLoggedOut>()]);
    expect(bloc.state, isA<AuthLoggedOut>());
  });

  test('AuthBloc logs in', () async {
    final repo = ScriptedAuthRepository()
      ..nextUser = const User(id: '7', username: 'Lena', role: Role.guest);
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthLogin(username: 'Lena', password: 'x'));
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthLoginLoading>(), isA<AuthLoggedIn>()]);
    expect((bloc.state as AuthLoggedIn).user.id, '7');
  });

  test('AuthBloc reports login failures from the server', () async {
    final repo = ScriptedAuthRepository()
      ..nextError = 'Wrong username or password.';
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthLogin(username: 'gost', password: 'wrong'));
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthLoginLoading>(), isA<AuthLoginError>()]);
    expect(
        (bloc.state as AuthLoginError).message, 'Wrong username or password.');
  });

  test('AuthBloc logs out', () async {
    final repo = ScriptedAuthRepository();
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthLogout());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthLoggedOut>()]);
    expect(repo.loggedOut, isTrue);
  });

  test('AuthBloc deletes the account and returns to logged out', () async {
    final repo = ScriptedAuthRepository();
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthDeleteAccount());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthDeleteLoading>(), isA<AuthLoggedOut>()]);
    expect(repo.accountDeleted, isTrue);
    expect((bloc.state as AuthLoggedOut).message, 'Your account has been deleted.');
  });

  test('AuthBloc reports account deletion failures', () async {
    final repo = ScriptedAuthRepository()
      ..nextError = 'Only administrators can do this.';
    final bloc = AuthBloc(repo);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthDeleteAccount());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthDeleteLoading>(), isA<AuthDeleteError>()]);
    expect(repo.accountDeleted, isFalse);
    expect((bloc.state as AuthDeleteError).message,
        'Only administrators can do this.');
  });

  test('AuthBloc reports unexpected account deletion failures', () async {
    final bloc = AuthBloc(_FailingAuthRepository());
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);
    bloc.add(const AuthDeleteAccount());
    await pump();
    await subscription.cancel();
    expect(states, [isA<AuthDeleteLoading>(), isA<AuthDeleteError>()]);
    expect((bloc.state as AuthDeleteError).message,
        'The account could not be deleted. Please try again.');
  });

  group('rules', () {
    test('validateScoreValue rejects out of range values', () {
      expect(
          validateScoreValue(value: -1, maxScore: 100),
          'The result cannot be negative.');
      expect(
          validateScoreValue(value: 101, maxScore: 100),
          'The result cannot be bigger than 100.');
      expect(validateScoreValue(value: 50, maxScore: 100), isNull);
      expect(validateScoreValue(value: 0, maxScore: 100), isNull);
    });

    test('ranksInTopResults enforces board capacity', () {
      expect(
        ranksInTopResults(value: 100, rankedValues: [90, 80, 70], capacity: 3),
        isTrue,
      );
      expect(
        ranksInTopResults(value: 100, rankedValues: [50, 40, 30], capacity: 3),
        isTrue,
      );
      expect(
        ranksInTopResults(value: 20, rankedValues: [50, 40, 30], capacity: 3),
        isFalse,
      );
      expect(
        ranksInTopResults(value: 100, rankedValues: [50, 40], capacity: 3),
        isTrue,
      );
    });

    test('state transition guards', () {
      expect(canDecide(ScoreState.pending), isTrue);
      expect(canDecide(ScoreState.approved), isFalse);
      expect(canWithdraw(ScoreState.pending), isTrue);
      expect(canWithdraw(ScoreState.approved), isTrue);
      expect(canWithdraw(ScoreState.archived), isFalse);
      expect(canWithdraw(ScoreState.rejected), isFalse);
      expect(canModify(ScoreState.pending), isTrue);
      expect(canModify(ScoreState.approved), isTrue);
      expect(canModify(ScoreState.archived), isFalse);
      expect(canModify(ScoreState.rejected), isFalse);
    });
  });

  group('offline cache integration', () {
    test('GamesBloc streams from the local cache reactively', () async {
      final repository = _OfflineStubRepository()
        ..games = [_game(1, 'Tetris')];
      final bloc = GamesBloc(repository);
      final states = <GamesState>[];
      final subscription = bloc.stream.listen(states.add);
      bloc.add(const GamesLoad());
      await pump();

      expect(states.last, isA<GamesLoaded>());
      expect((states.last as GamesLoaded).games, hasLength(1));


      repository.games = [
        _game(1, 'Tetris'),
        _game(2, 'Chess'),
      ];
      await pump();
      expect((bloc.state as GamesLoaded).games, hasLength(2));

      await subscription.cancel();
      await bloc.close();
    });

    test('LeaderboardBloc streams scores and game from the cache',
        () async {
      final repository = _OfflineStubRepository()
        ..games = [_game(1, 'Tetris')];
      repository.pushLeaderboard(1, [_score(10, 1, 100, ScoreState.approved)]);
      final bloc = LeaderboardBloc(repository);
      final subscription = bloc.stream.listen((_) {});
      bloc.add(const LeaderboardLoad(1));
      await pump();

      expect(bloc.state, isA<LeaderboardLoaded>());
      final loaded = bloc.state as LeaderboardLoaded;
      expect(loaded.scores, hasLength(1));
      expect(loaded.game.name, 'Tetris');

      repository.pushLeaderboard(1, [
        _score(10, 1, 100, ScoreState.approved),
        _score(11, 1, 90, ScoreState.approved),
      ]);
      await pump();
      expect((bloc.state as LeaderboardLoaded).scores, hasLength(2));

      await subscription.cancel();
      await bloc.close();
    });
  });
}

Game _game(int id, String name) => Game(
      id: id,
      name: name,
      genre: 'Puzzle',
      releaseDate: DateTime.utc(2000),
    );

Board _board(int gameId) => Board(
      id: gameId * 10,
      maxScore: 100,
      capacity: 5,
      game: _game(gameId, 'Tetris'),
    );

Score _score(
        int id, int gameId, int value, ScoreState state) {
  final score = Score(
    id: id,
    name: 'Submission',
    createdAt: DateTime.utc(2025),
    lastModified: DateTime.utc(2025),
    score: value,
    board: _board(gameId),
    user: const User(id: '1', username: 'gost', role: Role.guest),
  );
  score.state = state;
  return score;
}


class _OfflineStubRepository implements Repository, ScoreboardCache {
  final _games = StreamController<List<Game>>.broadcast();
  final _leaderboardUpdates =
      StreamController<MapEntry<int, List<Score>>>.broadcast();
  final _status = StreamController<SyncStatus>.broadcast();

  List<Game> _latestGames = const [];
  final gameSubjects = <int, Game>{};
  final leaderboards = <int, List<Score>>{};


  set games(List<Game> value) {
    _latestGames = value;
    for (final game in value) {
      gameSubjects[game.id] = game;
    }
    scheduleMicrotask(() => _games.add(value));
  }


  void pushLeaderboard(int gameId, List<Score> scores) {
    leaderboards[gameId] = scores;
    _leaderboardUpdates.add(MapEntry(gameId, scores));
  }

  @override
  User get currentUser =>
      const User(id: '1', username: 'gost', role: Role.guest);

  @override
  Future<List<Game>> fetchGames() async => _latestGames;

  @override
  Future<Game> fetchGame(int id) async => gameSubjects[id]!;

  @override
  Future<Board> fetchBoard(int gameId) async => _boardFor(gameId)!;

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) async =>
      leaderboards[gameId] ?? const [];

  @override
  Future<Score?> fetchScore(int id) async => null;

  @override
  Future<List<Score>> fetchMyScores() async => const [];

  @override
  Future<List<Score>> fetchAllScores() async => const [];

  @override
  Future<Score> submitScore(int gameId, int value) =>
      throw UnimplementedError();

  @override
  Future<Score> modifyScore(int scoreId, int value) =>
      throw UnimplementedError();

  @override
  Future<void> withdrawScore(int id) async {}

  @override
  Future<void> approveScore(int id) async {}

  @override
  Future<void> rejectScore(int id) async {}

  @override
  Stream<List<Game>> watchGames() async* {
    yield _latestGames;
    yield* _games.stream;
  }

  @override
  Stream<Game?> watchGame(int gameId) async* {
    yield gameSubjects[gameId];
    yield* _games.stream.map((_) => gameSubjects[gameId]);
  }

  @override
  Stream<Board?> watchBoard(int gameId) =>
      Stream.value(_boardFor(gameId));

  Board? _boardFor(int gameId) {
    final game = gameSubjects[gameId];
    if (game == null) return null;
    return Board(id: gameId * 10, maxScore: 100, capacity: 5, game: game);
  }

  @override
  Stream<List<Score>> watchLeaderboard(int gameId) async* {
    yield leaderboards[gameId] ?? const [];
    yield* _leaderboardUpdates.stream
        .where((update) => update.key == gameId)
        .map((update) => update.value);
  }

  @override
  Stream<Score?> watchScore(int scoreId) => const Stream<Score?>.empty();

  @override
  Stream<List<Score>> watchMyScores(String userId) =>
      const Stream<List<Score>>.empty();

  @override
  Stream<SyncStatus> watchSyncStatus() => _status.stream;

  @override
  DateTime? get lastSyncedAt => null;

  @override
  Future<void> setLastSyncedAt(DateTime time) async {}

  @override
  Future<CacheState> cacheState() async => CacheState.populated;

  @override
  Future<void> replaceCatalogue({
    required List<Game> games,
    required Map<int, Board> boards,
    required List<Score> scores,
  }) async {}

  @override
  Future<void> upsertScore(Score score) async {}

  @override
  Future<void> applyLocalState({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  }) async {}

  @override
  Future<void> clearUserData() async {}

  @override
  Future<void> clearAll() async {}
}

