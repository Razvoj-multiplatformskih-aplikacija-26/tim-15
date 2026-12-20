import 'package:domain/domain.dart';
import 'package:scoreboard_system/local/connectivity.dart';
import 'package:scoreboard_system/local/offline_repository.dart';

Game game(int id, {String name = 'Tetris'}) => Game(
      id: id,
      name: name,
      genre: 'Puzzle',
      releaseDate: DateTime.utc(1984),
    );

Board board(int id, int gameId, {int maxScore = 100, int capacity = 5}) =>
    Board(
      id: id,
      maxScore: maxScore,
      capacity: capacity,
      game: game(gameId),
    );

Score score(
  int id, {
  required int boardId,
  int gameId = 1,
  String userId = '1',
  String username = 'gost',
  int value = 10,
  ScoreState state = ScoreState.pending,
}) {
  final result = Score(
    id: id,
    name: 'Submission',
    createdAt: DateTime.utc(2025, 1, 1),
    lastModified: DateTime.utc(2025, 1, 1),
    score: value,
    board: board(boardId, gameId),
    user: User(id: userId, username: username, role: Role.guest),
  );
  result.state = state;
  return result;
}

const _guest = User(id: '1', username: 'gost', role: Role.guest);

class RecordingSource implements ScoreboardSource {
  final withdrawCalls = <(int, String)>[];
  final modifyCalls = <(int, int, String)>[];
  final submitCalls = <(int, int, String?)>[];

  /// Submissions the fake "server" accepted; returned by fetchMyScores so
  /// catalogue refreshes keep them, mirroring the real server.
  final serverSubmissions = <Score>[];

  bool includeInitialSubmission = true;
  bool failWithNetwork = false;
  DomainException? failWithError;

  @override
  Future<List<Game>> fetchGames() async {
    if (failWithNetwork) throw NetworkException('offline');
    return [game(1), game(2, name: 'Chess')];
  }

  @override
  Future<Board> fetchBoard(int gameId) async {
    if (failWithNetwork) throw NetworkException('offline');
    return board(gameId * 10, gameId);
  }

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) async {
    if (failWithNetwork) throw NetworkException('offline');
    return [
      score(gameId * 100,
          boardId: gameId * 10,
          gameId: gameId,
          userId: '7',
          username: 'other',
          value: 50,
          state: ScoreState.approved),
    ];
  }

  @override
  Future<List<Score>> fetchMyScores() async {
    if (failWithNetwork) throw NetworkException('offline');
    return [
      if (includeInitialSubmission)
        score(11, boardId: 10, value: 12, state: ScoreState.pending),
      ...serverSubmissions,
    ];
  }

  @override
  Future<Score> submitScore(int gameId, int value,
      {String? idempotencyKey}) async {
    if (failWithNetwork) throw NetworkException('offline');
    if (failWithError != null) throw failWithError!;
    submitCalls.add((gameId, value, idempotencyKey));
    final id = 500 + serverSubmissions.length;
    final created = score(id,
        boardId: gameId * 10, gameId: gameId, value: value);
    serverSubmissions.add(created);
    return created;
  }

  @override
  Future<void> modifyScoreRemote(int scoreId, int value,
      {required String idempotencyKey}) async {
    if (failWithNetwork) throw NetworkException('offline');
    if (failWithError != null) throw failWithError!;
    modifyCalls.add((scoreId, value, idempotencyKey));
  }

  @override
  Future<void> withdrawScoreRemote(int scoreId,
      {required String idempotencyKey}) async {
    if (failWithNetwork) throw NetworkException('offline');
    if (failWithError != null) throw failWithError!;
    withdrawCalls.add((scoreId, idempotencyKey));
  }

  @override
  Future<bool> probeHealth() async => !failWithNetwork;
}

class FakeOperations implements OnlineScoreboardOperations {
  final source = RecordingSource();

  @override
  Future<List<Game>> fetchGames() => source.fetchGames();

  @override
  Future<Board> fetchBoard(int gameId) => source.fetchBoard(gameId);

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) =>
      source.fetchLeaderboard(gameId);

  @override
  Future<List<Score>> fetchMyScores() => source.fetchMyScores();

  @override
  Future<Score> submitScore(int gameId, int value,
          {String? idempotencyKey}) =>
      source.submitScore(gameId, value, idempotencyKey: idempotencyKey);

  @override
  Future<void> withdrawScore(int scoreId, {String? idempotencyKey}) =>
      source.withdrawScoreRemote(scoreId,
          idempotencyKey: idempotencyKey ?? 'missing');

  @override
  Future<void> modifyScore(int scoreId, int value,
          {String? idempotencyKey}) =>
      source.modifyScoreRemote(scoreId, value,
          idempotencyKey: idempotencyKey ?? 'missing');

  @override
  Future<void> health() async {
    if (source.failWithNetwork) throw NetworkException('offline');
  }
}
