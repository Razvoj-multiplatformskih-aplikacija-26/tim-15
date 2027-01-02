
library;

import 'board.dart';
import 'game.dart';
import 'user.dart';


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


enum CacheState { empty, populated }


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


  final int? value;


  final int? gameId;
}

enum PendingOperationType { submit, withdraw, modify }


abstract interface class PendingOperationQueue {
  Future<void> enqueue(PendingOperation operation);


  Future<List<PendingOperation>> pending([String? userId]);

  Stream<List<PendingOperation>> watchPending([String? userId]);

  Future<void> markSynced(String idempotencyKey);

  Future<void> markFailed(String idempotencyKey, String message);


  Future<int> failedCount([String? userId]);


  Future<void> clearUser(String userId);
}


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


  Future<void> applyLocalState({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  });


  Future<void> clearUserData();

  Future<void> clearAll();
}


abstract interface class SyncController {
  Future<void> syncNow();

  Stream<SyncStatus> watchStatus();
}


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


abstract interface class UserCache {
  Future<CachedSession?> read();

  Future<void> write(User user, String token);

  Future<void> clear();
}
