import 'dart:async';

import 'package:domain/domain.dart';

import '../local/connectivity.dart';
import '../local/db.dart';
import '../local/offline_repository.dart';
import '../local/offline_store.dart';

/// Drives all communication with the server:
///
/// - Replays the persistent pending-operation queue, oldest first. Every
///   request carries its stored idempotency key, so a replayed or duplicated
///   request can never be applied twice on the server.
/// - Refreshes the local catalogue cache (games, boards, leaderboards and
///   the signed-in user's submissions) and records the last successful
///   synchronization time.
/// - Monitors connectivity: when the server comes back - including right
///   after an application restart, because the queue is persisted - the
///   backlog is synchronized automatically.
class SyncEngine {
  SyncEngine({
    required AppDatabase db,
    required OfflineScoreboardStore store,
    required OfflineRepository repository,
    required ConnectivityChecker connectivity,
    required ScoreboardSource source,
    Duration retryInterval = const Duration(seconds: 30),
    Duration refreshInterval = const Duration(minutes: 2),
  }) : _db = db,
       _store = store,
       _repository = repository,
       _connectivity = connectivity,
       _source = source,
       _retryInterval = retryInterval,
       _refreshInterval = refreshInterval;

  final AppDatabase _db;
  final OfflineScoreboardStore _store;
  final OfflineRepository _repository;

  /// Used to report connectivity before the user is known and the catalog
  /// refresh can decide it.
  final ConnectivityChecker _connectivity;
  final ScoreboardSource _source;
  final Duration _retryInterval;
  final Duration _refreshInterval;

  Timer? _retryTimer;
  Timer? _refreshTimer;
  Timer? _connectivityTimer;
  bool _checkingConnectivity = false;
  StreamSubscription<void>? _syncRequestSubscription;
  bool _syncing = false;
  bool _rerunRequested = false;
  bool _online = false;
  String? _refreshError;
  bool _started = false;
  bool _disposed = false;

  /// Restores persisted state and starts the background loops. Safe to call
  /// on every application start.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    await _store.restoreSyncMeta();
    _publish();
    _syncRequestSubscription ??= _repository.onSyncRequested.listen(
      (_) => syncNow(),
    );
    _retryTimer ??= Timer.periodic(_retryInterval, (_) => syncNow());
    _refreshTimer ??= Timer.periodic(_refreshInterval, (_) => syncNow());
    _connectivityTimer ??= Timer.periodic(
      const Duration(seconds: 5),
      (_) => _checkConnectivity(),
    );
    unawaited(syncNow());
  }

  Future<void> stop() async {
    _started = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _refreshTimer?.cancel();
    _refreshTimer = null;
    _connectivityTimer?.cancel();
    _connectivityTimer = null;
    await _syncRequestSubscription?.cancel();
    _syncRequestSubscription = null;
  }

  Future<void> _checkConnectivity() async {
    if (_disposed || !_started || _checkingConnectivity) return;
    _checkingConnectivity = true;
    try {
      final online = await _connectivity.isOnline();
      if (_disposed || !_started || online == _online) return;
      _online = online;
      _publish();
      if (online) unawaited(syncNow());
    } finally {
      _checkingConnectivity = false;
    }
  }

  /// Synchronizes once: replays pending operations for the current user and
  /// then refreshes the catalogue cache. Calls arriving during a running
  /// synchronization request one more pass instead of being dropped.
  Future<void> syncNow() async {
    if (_disposed) return;
    if (_syncing) {
      _rerunRequested = true;
      return;
    }
    _syncing = true;
    try {
      do {
        _rerunRequested = false;
        await _runSyncOnce();
      } while (_rerunRequested && !_disposed);
    } finally {
      _syncing = false;
      _publish();
    }
  }

  Future<void> _runSyncOnce() async {
    final userId = _store.currentUserId;
    if (userId == null) {
      // Nobody is signed in yet (e.g. right after startup). Still report
      // actual connectivity so the UI does not claim "offline" while the
      // connection state is unknown.
      _online = await _connectivity.isOnline();
      _publish();
      return;
    }
    _publish(syncing: true);
    try {
      await _drainQueue(userId);
      final online = await _refreshCatalogue();
      _online = online;
      if (online) {
        await _store.setLastSyncedAt(DateTime.now().toUtc());
      }
    } finally {
      _publish();
    }
  }

  /// Replays queued operations for [userId] with their idempotency keys.
  Future<void> _drainQueue(String userId) async {
    final operations = await _db.pendingOperations(userId);
    for (final operation in operations) {
      if (_disposed || _store.currentUserId != userId) return;
      try {
        switch (operation.type) {
          case PendingOperationType.withdraw:
            await _source.withdrawScoreRemote(
              operation.scoreId,
              idempotencyKey: operation.idempotencyKey,
            );
          case PendingOperationType.modify:
            await _source.modifyScoreRemote(
              operation.scoreId,
              operation.value ?? 0,
              idempotencyKey: operation.idempotencyKey,
            );
          case PendingOperationType.submit:
            final gameId = operation.gameId;
            if (gameId == null) {
              await _store.markFailed(
                operation.idempotencyKey,
                'The queued submission is broken.',
              );
              continue;
            }
            final submitted = await _source.submitScore(
              gameId,
              operation.value ?? 0,
              idempotencyKey: operation.idempotencyKey,
            );
            // Replace the local placeholder with the server's row.
            await _db.deleteScoreRow(operation.scoreId);
            await _store.upsertScore(submitted);
        }
        await _store.markSynced(operation.idempotencyKey);
      } on NetworkException {
        _online = false;
        _publish();
        // Keep the remaining operations queued; they retry on the next pass.
        return;
      } on SessionExpiredException {
        return; // Keep the operation for its owner after signing in again.
      } on AuthException {
        return;
      } on ServerErrorException {
        return; // Temporary server failure.
      } on DomainException catch (error) {
        if (operation.type == PendingOperationType.submit &&
            operation.scoreId < 0) {
          await _db.deleteScoreRow(operation.scoreId);
        }

        await _store.markFailed(operation.idempotencyKey, error.message);
      }
    }
  }

  Future<bool> _refreshCatalogue() async {
    if (_disposed) return false;
    try {
      final games = await _source.fetchGames();
      final boards = <int, Board>{};
      final scores = <Score>[];
      for (final game in games) {
        boards[game.id] = await _source.fetchBoard(game.id);
        scores.addAll(await _source.fetchLeaderboard(game.id));
      }
      scores.addAll(await _source.fetchMyScores());
      await _store.replaceCatalogue(
        games: games,
        boards: boards,
        scores: scores,
      );
      _refreshError = null;
      return true;
    } on NetworkException {
      _refreshError = 'Cannot reach the server. Saved data is shown.';
      return false;
    } on DomainException {
      _refreshError = 'Refresh failed. Saved data is shown. Please try again.';
      return false;
    }
  }

  void _publish({bool syncing = false}) {
    _repository.publishStatus(
      online: _online,
      syncing: syncing || _syncing,
      refreshError: _refreshError,
    );
  }

  Future<void> dispose() async {
    _disposed = true;
    await stop();
  }
}
