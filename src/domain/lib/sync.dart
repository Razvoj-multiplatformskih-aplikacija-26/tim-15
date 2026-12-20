/// Pure-Dart contracts for offline storage and background synchronization.
///
/// Platform-specific implementations (SQLite via Drift, secure storage, ...)
/// live outside the shared packages and implement these interfaces.
/// ignore_for_file: dangling_library_doc_comment
library;

import 'board.dart';
import 'game.dart';
import 'user.dart';

/// Current connectivity and cache freshness of the offline client.
class SyncStatus {
  const SyncStatus({
    required this.online,
    required this.lastSyncedAt,
    this.cachePopulated = true,
    this.syncing = false,
    this.refreshError,
  });

  final bool online;
  final DateTime? lastSyncedAt;
  final bool cachePopulated;
  final bool syncing;
  final String? refreshError;
}

/// Whether the local cache already holds data for the signed-in user.
enum CacheState { empty, populated }

/// A locally queued operation that still has to reach the server.
class PendingOperation {
  const PendingOperation({
    required this.idempotencyKey,
    required this.userId,
    required this.type,
    required this.scoreId,
    required this.createdAt,
    this.value,
    this.gameId,
  });

  final String idempotencyKey;
  final String userId;
  final PendingOperationType type;
  final int scoreId;
  final DateTime createdAt;

  /// Replacement result value; set for [PendingOperationType.modify] and
  /// [PendingOperationType.submit], where it is the submitted result.
  final int? value;

  /// Game the score belongs to; set for [PendingOperationType.submit],
  /// whose score does not exist on the server yet.
  final int? gameId;
}

enum PendingOperationType { submit, withdraw, modify }

/// Persistent queue of operations created while the device was offline.
abstract interface class PendingOperationQueue {
  Future<void> enqueue(PendingOperation operation);

  /// Operations waiting for synchronization, oldest first.
  ///
  /// When [userId] is null, operations of every user are returned.
  Future<List<PendingOperation>> pending([String? userId]);

  Stream<List<PendingOperation>> watchPending([String? userId]);

  Future<void> markSynced(String idempotencyKey);

  Future<void> markFailed(String idempotencyKey, String message);

  /// Number of failed operations still waiting to be retried.
  Future<int> failedCount([String? userId]);

  /// Removes every cached operation of [userId], e.g. after a successful
  /// sign on for a different account.
  Future<void> clearUser(String userId);
}

/// The locally cached, server-replicated catalogue and score data.
///
/// Mobile clients read from this store exclusively; the synchronization
/// engine writes into it after fetching from the server.
abstract interface class ScoreboardCache {
  Future<CacheState> cacheState();

  Stream<List<Game>> watchGames();

  Stream<Game?> watchGame(int gameId);

  Stream<Board?> watchBoard(int gameId);

  Stream<List<Score>> watchLeaderboard(int gameId);

  Stream<Score?> watchScore(int scoreId);

  Stream<List<Score>> watchMyScores(String userId);

  Stream<SyncStatus> watchSyncStatus();

  DateTime? get lastSyncedAt;

  Future<void> setLastSyncedAt(DateTime time);

  Future<void> replaceCatalogue({
    required List<Game> games,
    required Map<int, Board> boards,
    required List<Score> scores,
  });

  Future<void> upsertScore(Score score);

  /// Marks a locally queued score change as applied, so the UI reflects it
  /// immediately while the operation waits for synchronization.
  Future<void> applyLocalState({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  });

  /// Drops all cached user data. Pending operations are preserved by the
  /// queue itself and must survive a logout.
  Future<void> clearUserData();

  Future<void> clearAll();
}

/// Runs catalog and queued-operation synchronization with the server.
abstract interface class SyncController {
  Future<void> syncNow();

  Stream<SyncStatus> watchStatus();
}

/// Persisted authentication context so the app can start offline.
class CachedSession {
  const CachedSession({
    required this.user,
    required this.token,
    required this.cachedAt,
  });

  final User user;
  final String token;
  final DateTime cachedAt;
}

/// Durable storage for the last successful authentication.
abstract interface class UserCache {
  Future<CachedSession?> read();

  Future<void> write(User user, String token);

  Future<void> clear();
}
