import 'dart:async';

import 'package:domain/domain.dart';
import 'package:uuid/uuid.dart';

import 'connectivity.dart';
import 'db.dart';
import 'feedback.dart';
import 'offline_store.dart';

/// The mobile app's primary [Repository].
///
/// Read operations are served exclusively from the local Drift cache, which
/// keeps the overview and detail screens fully offline-capable and reactive.
/// The offline-capable mutations (withdraw and modify) are stored in the
/// persistent queue with a unique idempotency key and applied optimistically
/// to the cache, so the UI reflects them immediately. The [SyncEngine]
/// replays the queue against the server whenever connectivity returns,
/// including after an application restart.
class OfflineRepository implements Repository, ScoreboardCache {
  OfflineRepository({
    required AppDatabase db,
    required OfflineScoreboardStore store,
    required ConnectivityChecker connectivity,
    required ScoreboardSource source,
    ScoreFeedback? feedback,
    Uuid? uuid,
  }) : _db = db,
       _store = store,
       _connectivity = connectivity,
       _source = source,
       _feedback = feedback ?? const NoFeedback(),
       _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final OfflineScoreboardStore _store;
  final ConnectivityChecker _connectivity;
  final ScoreboardSource _source;
  final ScoreFeedback _feedback;
  final Uuid _uuid;
  final Set<int> _submittingGames = <int>{};

  final _syncRequests = StreamController<void>.broadcast();

  User? _currentUser;

  OfflineScoreboardStore get store => _store;

  /// Fires whenever a queued operation should be synchronized immediately.
  /// The [SyncEngine] listens to it.
  Stream<void> get onSyncRequested => _syncRequests.stream;

  void retrySync() => _syncRequests.add(null);

  /// Queued operations of the signed-in user, for status indicators.
  Stream<List<PendingOperation>> watchMyPending() {
    final userId = _currentUser?.id ?? _store.currentUserId;
    if (userId == null) return Stream.value(const []);
    return _store.watchPending(userId);
  }

  Future<List<({String key, String message})>> failedOperations(
    String userId,
  ) => _db.failedOperations(userId);

  Future<void> acknowledgeFailedOperation(
    String userId,
    String idempotencyKey,
  ) => _db.acknowledgeFailedOperation(userId, idempotencyKey);

  Stream<List<({String key, String message})>> watchFailedOperations(
    String userId,
  ) => _db.watchFailedOperations(userId);

  /// Id of the signed-in user, for UI ownership checks.
  String? get currentUserOrNullId => _currentUser?.id ?? _store.currentUserId;

  /// Sets the signed-in user; the user id is embedded into every queued
  /// operation so operations always stay associated with the right account.
  void setUser(User? user) {
    _currentUser = user;
    unawaited(_store.setUser(user?.id));
  }

  /// Publishes a connectivity/sync status update to cache observers.
  void publishStatus({
    required bool online,
    bool syncing = false,
    String? refreshError,
  }) {
    _store.publishStatus(
      SyncStatus(
        online: online,
        lastSyncedAt: _store.lastSyncedAt,
        syncing: syncing,
        refreshError: refreshError,
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Repository reads - served exclusively from the local database
  // ---------------------------------------------------------------------------

  @override
  User get currentUser {
    final user = _currentUser;
    if (user == null) throw StateError('Not signed in.');
    return user;
  }

  @override
  Future<List<Game>> fetchGames() => _db.watchGames().first;

  @override
  Future<Game> fetchGame(int id) async {
    final game = await _db.gameById(id);
    if (game == null) throw NotFoundException('The game does not exist.');
    return game;
  }

  @override
  Future<Board> fetchBoard(int gameId) async {
    final board = await _db.boardByGameId(gameId);
    if (board == null) throw NotFoundException('The game does not exist.');
    return board;
  }

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) => _db.leaderboardOf(gameId);

  @override
  Future<Score?> fetchScore(int id) => _db.scoreById(id);

  @override
  Future<List<Score>> fetchMyScores() => _db.myScoresOf(currentUser.id);

  @override
  Future<List<Score>> fetchAllScores() => _db.allScoresCached();

  @override
  Future<void> approveScore(int id) async => throw PermissionDeniedException(
    'Only administrators can approve submissions.',
  );

  @override
  Future<void> rejectScore(int id) async => throw PermissionDeniedException(
    'Only administrators can reject submissions.',
  );

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------

  @override
  Future<Score> submitScore(
    int gameId,
    int value, {
    String? idempotencyKey,
  }) async {
    if (!_submittingGames.add(gameId)) {
      throw ConflictException(
        'A submission is already being sent for this game.',
      );
    }
    try {
      final key = idempotencyKey ?? _uuid.v4();
      final mine = await _db.myScoresOf(currentUser.id);
      if (mine.any(
        (score) =>
            score.board.game.id == gameId && score.state == ScoreState.pending,
      )) {
        throw ConflictException(
          'You already have a pending submission for this game. '
          'Withdraw it or wait for an admin decision.',
        );
      }
      if (idempotencyKey == null && await _connectivity.isOnline()) {
        try {
          final score = await _source.submitScore(
            gameId,
            value,
            idempotencyKey: key,
          );
          await _store.upsertScore(score);
          await _feedback.scoreSubmitted();
          return score;
        } on NetworkException {
          publishStatus(online: false);
          // Queue the submission for synchronization.
        }
      }
      final score = await _queueSubmission(gameId, value, idempotencyKey: key);
      await _feedback.scoreSubmitted();
      return score;
    } finally {
      _submittingGames.remove(gameId);
    }
  }

  /// Stores a not-yet-accepted submission in the persistent queue and shows
  /// it in the UI right away under a local placeholder id. The queue row
  /// carries that placeholder as its score id, so the UI, later withdrawals
  /// and the sync engine can all find the pending submission. The queue row
  /// and the placeholder row are removed once the server accepted (or
  /// permanently rejected) it.
  Future<Score> _queueSubmission(
    int gameId,
    int value, {
    required String idempotencyKey,
  }) async {
    final user = currentUser;
    final board = await _db.boardByGameId(gameId);
    if (board == null) throw NotFoundException('The game does not exist.');

    final placeholderId = await _nextTemporaryScoreId();
    final operation = PendingOperation(
      idempotencyKey: idempotencyKey,
      userId: user.id,
      type: PendingOperationType.submit,
      scoreId: placeholderId,
      value: value,
      gameId: gameId,
      createdAt: DateTime.now().toUtc(),
    );
    await _db.enqueueOperation(operation);
    final placeholder = Score(
      id: placeholderId,
      name: 'Submission',
      createdAt: operation.createdAt,
      lastModified: operation.createdAt,
      score: value,
      board: board,
      user: user,
    );
    placeholder.state = ScoreState.pending;
    await _store.upsertScore(placeholder);
    _syncRequests.add(null);
    return placeholder;
  }

  /// Deterministic negative placeholder ids for locally queued submissions,
  /// so they survive application restarts without colliding with server ids.
  Future<int> _nextTemporaryScoreId() async {
    final key = 'temp_score_seq';
    final current = int.tryParse(await _db.readMeta(key) ?? '') ?? 0;
    final next = current + 1;
    await _db.writeMeta(key, '$next');
    return -next;
  }

  /// The queued submission operation for placeholder [scoreId], if any.
  Future<PendingOperation?> _pendingSubmission(int scoreId) async {
    if (scoreId >= 0) return null;
    final operations = await _db.pendingOperations(currentUser.id);
    for (final operation in operations) {
      if (operation.type == PendingOperationType.submit &&
          operation.scoreId == scoreId) {
        return operation;
      }
    }
    return null;
  }

  @override
  Future<Score> modifyScore(int scoreId, int value) async {
    final user = currentUser;
    final existing = await _db.scoreById(scoreId);
    if (existing == null) {
      throw NotFoundException('The submission does not exist.');
    }

    // A submission that never reached the server yet is simply updated in
    // the queue instead of being modified remotely.
    final queued = await _pendingSubmission(scoreId);
    if (queued != null) {
      await _db.enqueueOperation(
        PendingOperation(
          idempotencyKey: queued.idempotencyKey,
          userId: queued.userId,
          type: queued.type,
          scoreId: queued.scoreId,
          value: value,
          gameId: queued.gameId,
          createdAt: queued.createdAt,
        ),
      );
      await _store.applyLocalState(
        scoreId: scoreId,
        value: value,
        lastModified: DateTime.now().toUtc(),
      );
      _syncRequests.add(null);
      return (await _db.scoreById(scoreId))!;
    }

    if (existing.user.id != user.id) {
      throw PermissionDeniedException(
        'You can only modify your own submissions.',
      );
    }
    if (!canModify(existing.state)) {
      throw ConflictException('This submission can no longer be modified.');
    }

    final operation = PendingOperation(
      idempotencyKey: _uuid.v4(),
      userId: user.id,
      type: PendingOperationType.modify,
      scoreId: scoreId,
      value: value,
      createdAt: DateTime.now().toUtc(),
    );
    await _db.enqueueOperation(operation);
    // Optimistic local update: the UI reflects the change immediately while
    // the operation waits in the persistent queue.
    await _store.applyLocalState(
      scoreId: scoreId,
      value: value,
      lastModified: operation.createdAt,
    );
    _syncRequests.add(null);
    return (await _db.scoreById(scoreId))!;
  }

  @override
  Future<void> withdrawScore(int id) async {
    final user = currentUser;
    final existing = await _db.scoreById(id);
    if (existing == null) {
      throw NotFoundException('The submission does not exist.');
    }

    // A submission that never reached the server is withdrawn by removing
    // its placeholder and dropping the queued operation entirely.
    final queued = await _pendingSubmission(id);
    if (queued != null) {
      await _db.deleteScoreRow(id);
      await _db.removeOperation(queued.idempotencyKey);
      return;
    }

    if (existing.user.id != user.id) {
      throw PermissionDeniedException(
        'You can only withdraw your own submissions.',
      );
    }
    if (!canWithdraw(existing.state)) {
      throw ConflictException('This submission can no longer be withdrawn.');
    }

    final operation = PendingOperation(
      idempotencyKey: _uuid.v4(),
      userId: user.id,
      type: PendingOperationType.withdraw,
      scoreId: id,
      createdAt: DateTime.now().toUtc(),
    );
    await _db.enqueueOperation(operation);
    // Optimistic local update: the UI reflects the withdrawal immediately
    // while the operation waits in the persistent queue.
    await _store.applyLocalState(
      scoreId: id,
      state: ScoreState.archived,
      lastModified: operation.createdAt,
    );
    _syncRequests.add(null);
    await _feedback.scoreWithdrawn();
  }

  // ---------------------------------------------------------------------------
  // ScoreboardCache - delegates to the store
  // ---------------------------------------------------------------------------

  @override
  Future<CacheState> cacheState() => _store.cacheState();

  @override
  Stream<List<Game>> watchGames() => _store.watchGames();

  @override
  Stream<Game?> watchGame(int gameId) => _store.watchGame(gameId);

  @override
  Stream<Board?> watchBoard(int gameId) => _store.watchBoard(gameId);

  @override
  Stream<List<Score>> watchLeaderboard(int gameId) =>
      _store.watchLeaderboard(gameId);

  @override
  Stream<Score?> watchScore(int scoreId) => _store.watchScore(scoreId);

  @override
  Stream<List<Score>> watchMyScores(String userId) =>
      _store.watchMyScores(userId);

  @override
  Stream<SyncStatus> watchSyncStatus() => _store.watchSyncStatus();

  @override
  DateTime? get lastSyncedAt => _store.lastSyncedAt;

  @override
  Future<void> setLastSyncedAt(DateTime time) => _store.setLastSyncedAt(time);

  @override
  Future<void> replaceCatalogue({
    required List<Game> games,
    required Map<int, Board> boards,
    required List<Score> scores,
  }) => _store.replaceCatalogue(games: games, boards: boards, scores: scores);

  @override
  Future<void> upsertScore(Score score) => _store.upsertScore(score);

  @override
  Future<void> applyLocalState({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  }) => _store.applyLocalState(
    scoreId: scoreId,
    state: state,
    value: value,
    lastModified: lastModified,
  );

  @override
  Future<void> clearUserData() => _store.clearUserData();

  @override
  Future<void> clearAll() => _store.clearAll();

  Future<void> dispose() async {
    await _syncRequests.close();
    await _store.dispose();
  }
}

/// The minimal server surface used by [OfflineRepository] and the
/// [SyncEngine]; implemented by wrapping the API client.
abstract interface class ScoreboardSource {
  Future<List<Game>> fetchGames();

  Future<Board> fetchBoard(int gameId);

  Future<List<Score>> fetchLeaderboard(int gameId);

  Future<List<Score>> fetchMyScores();

  /// Submits a new score. [idempotencyKey] is only set when replaying a
  /// queued submission so the server applies it exactly once.
  Future<Score> submitScore(int gameId, int value, {String? idempotencyKey});

  /// Remote counterpart of a queued modify operation.
  Future<void> modifyScoreRemote(
    int scoreId,
    int value, {
    required String idempotencyKey,
  });

  /// Remote counterpart of a queued withdraw operation.
  Future<void> withdrawScoreRemote(
    int scoreId, {
    required String idempotencyKey,
  });

  /// Cheap reachability probe used by the connectivity monitor.
  Future<bool> probeHealth();
}

/// The online operations the mobile app performs directly (through the API
/// client while a connection is available).
abstract interface class OnlineScoreboardOperations {
  Future<List<Game>> fetchGames();

  Future<Board> fetchBoard(int gameId);

  Future<List<Score>> fetchLeaderboard(int gameId);

  Future<List<Score>> fetchMyScores();

  Future<Score> submitScore(int gameId, int value, {String? idempotencyKey});

  Future<void> withdrawScore(int scoreId, {String? idempotencyKey});

  Future<void> modifyScore(int scoreId, int value, {String? idempotencyKey});

  Future<void> health();
}

/// [ScoreboardSource] backed by the online API client.
class ApiScoreboardSource implements ScoreboardSource {
  ApiScoreboardSource({
    required OnlineScoreboardOperations operations,
    Duration? probeTimeout,
  }) : _operations = operations,
       _probeTimeout = probeTimeout ?? const Duration(seconds: 3);

  final OnlineScoreboardOperations _operations;
  final Duration _probeTimeout;

  @override
  Future<List<Game>> fetchGames() => _operations.fetchGames();

  @override
  Future<Board> fetchBoard(int gameId) => _operations.fetchBoard(gameId);

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) =>
      _operations.fetchLeaderboard(gameId);

  @override
  Future<List<Score>> fetchMyScores() => _operations.fetchMyScores();

  @override
  Future<Score> submitScore(int gameId, int value, {String? idempotencyKey}) =>
      _operations.submitScore(gameId, value, idempotencyKey: idempotencyKey);

  @override
  Future<void> modifyScoreRemote(
    int scoreId,
    int value, {
    required String idempotencyKey,
  }) => _operations.modifyScore(scoreId, value, idempotencyKey: idempotencyKey);

  @override
  Future<void> withdrawScoreRemote(
    int scoreId, {
    required String idempotencyKey,
  }) => _operations.withdrawScore(scoreId, idempotencyKey: idempotencyKey);

  @override
  Future<bool> probeHealth() async {
    try {
      await _operations.health().timeout(_probeTimeout);
      return true;
    } on Object {
      return false;
    }
  }
}
