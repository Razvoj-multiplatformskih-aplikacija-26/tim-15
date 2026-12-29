import 'dart:async';

import 'package:domain/domain.dart';
import 'package:uuid/uuid.dart';

import 'db.dart';


class OfflineScoreboardStore implements ScoreboardCache, PendingOperationQueue {
  OfflineScoreboardStore(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  String? _currentUserId;

  static const _lastSyncKey = 'last_synced_at';


  Future<void> setUser(String? userId) async {
    _currentUserId = userId;
  }

  String? get currentUserId => _currentUserId;



  @override
  Future<CacheState> cacheState() async =>
      await _db.hasCachedData() ? CacheState.populated : CacheState.empty;

  @override
  Stream<List<Game>> watchGames() => _db.watchGames();

  @override
  Stream<Game?> watchGame(int gameId) => _db.watchGame(gameId);

  @override
  Stream<Board?> watchBoard(int gameId) => _db.watchBoard(gameId);

  @override
  Stream<List<Score>> watchLeaderboard(int gameId) =>
      _db.watchLeaderboard(gameId);

  @override
  Stream<Score?> watchScore(int scoreId) => _db.watchScore(scoreId);

  @override
  Stream<List<Score>> watchMyScores(String userId) =>
      _db.watchMyScores(userId);

  DateTime? _lastSyncedAt;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  final StreamController<SyncStatus> _statusController =
      StreamController<SyncStatus>.broadcast();

  SyncStatus? _lastStatus;

  @override
  Stream<SyncStatus> watchSyncStatus() async* {

    final latest = _lastStatus;
    if (latest != null) {
      yield latest;
    }
    yield* _statusController.stream;
  }


  void publishStatus(SyncStatus status) {
    _lastStatus = status;
    if (!_statusController.isClosed) {
      _statusController.add(status);
    }
  }


  Future<void> restoreSyncMeta() async {
    final raw = await _db.readMeta(_lastSyncKey);
    if (raw != null) {
      _lastSyncedAt = DateTime.tryParse(raw);
    }
  }

  @override
  Future<void> setLastSyncedAt(DateTime time) async {
    _lastSyncedAt = time;
    await _db.writeMeta(_lastSyncKey, time.toIso8601String());
  }

  @override
  Future<void> replaceCatalogue({
    required List<Game> games,
    required Map<int, Board> boards,
    required List<Score> scores,
  }) =>
      _db.replaceCatalogue(games: games, boards: boards, scores: scores);

  @override
  Future<void> upsertScore(Score score) => _db.upsertScores([score]);

  @override
  Future<void> applyLocalState({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  }) =>
      _db.applyLocal(
        scoreId: scoreId,
        state: state,
        value: value,
        lastModified: lastModified,
      );

  @override
  Future<void> clearUserData() async {
    _currentUserId = null;
    _lastSyncedAt = null;
    await _db.clearUserData();
  }

  @override
  Future<void> clearAll() async {
    _currentUserId = null;
    _lastSyncedAt = null;
    await _db.clearAll();
  }




  Future<PendingOperation> queueOperation({
    required PendingOperationType type,
    required int scoreId,
    int? value,
    String? userId,
  }) async {
    final owner = userId ?? _currentUserId;
    if (owner == null) {
      throw StateError('Cannot queue an operation without a signed-in user.');
    }
    final operation = PendingOperation(
      idempotencyKey: _uuid.v4(),
      userId: owner,
      type: type,
      scoreId: scoreId,
      value: value,
      createdAt: DateTime.now().toUtc(),
    );
    await _db.enqueueOperation(operation);
    return operation;
  }

  @override
  Future<void> enqueue(PendingOperation operation) =>
      _db.enqueueOperation(operation);

  @override
  Future<List<PendingOperation>> pending([String? userId]) =>
      _db.pendingOperations(userId);

  @override
  Stream<List<PendingOperation>> watchPending([String? userId]) =>
      _db.watchOperations(userId);

  @override
  Future<void> markSynced(String idempotencyKey) =>
      _db.removeOperation(idempotencyKey);

  @override
  Future<void> markFailed(String idempotencyKey, String message) =>
      _db.markOperationFailed(idempotencyKey, message);

  @override
  Future<int> failedCount([String? userId]) =>
      _db.failedOperationCount(userId);

  @override
  Future<void> clearUser(String userId) =>
      _db.clearOperationsOfUser(userId);

  Future<void> dispose() => _statusController.close();
}
