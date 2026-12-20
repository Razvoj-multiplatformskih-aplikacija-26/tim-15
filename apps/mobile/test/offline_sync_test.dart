import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:scoreboard_system/local/db.dart';
import 'package:scoreboard_system/local/offline_repository.dart';
import 'package:scoreboard_system/local/offline_store.dart';
import 'package:scoreboard_system/local/session_manager.dart';
import 'package:scoreboard_system/local/connectivity.dart';
import 'package:scoreboard_system/sync/sync_engine.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import 'fakes.dart';

/// Offline behaviour of the mobile data layer: the local SQLite cache, the
/// optimistic queue of score operations and the synchronization engine.
void main() {
  late AppDatabase db;
  late OfflineScoreboardStore store;
  late ScriptedConnectivity connectivity;
  late RecordingSource source;
  late FakeOperations operations;
  late OfflineRepository repository;
  late SyncEngine engine;

  Future<void> pump() async {
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  late SyncStatus? _status;
  StreamSubscription<SyncStatus>? _statusSubscription;

  Future<void> awaitQuiescence() async {
    // Wait until no catalog refresh is running so assertions see a stable
    // state instead of racing the background sync loop.
    for (var i = 0; i < 100; i++) {
      final status = _status;
      if (status != null && !status.syncing) return;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    store = OfflineScoreboardStore(db);
    connectivity = ScriptedConnectivity(true);
    operations = FakeOperations();
    source = operations.source;
    repository = OfflineRepository(
      db: db,
      store: store,
      connectivity: connectivity,
      source: ApiScoreboardSource(operations: operations),
    );
    engine = SyncEngine(
      db: db,
      store: store,
      repository: repository,
      connectivity: connectivity,
      source: ApiScoreboardSource(operations: operations),
    );
    repository.setUser(_guest);
    await store.setUser(_guest.id);
    _statusSubscription =
        store.watchSyncStatus().listen((status) => _status = status);
    await engine.start();
    await pump();
  });

  tearDown(() async {
    connectivity.online = false; // stop background syncs from starting
    await engine.dispose();
    await pump(); // let any in-flight sync settle before closing the db
    await _statusSubscription?.cancel();
    await db.close();
  });

  test('startup populates the cache and records sync time', () async {
    expect(await repository.fetchGames(), hasLength(2));
    expect(repository.lastSyncedAt, isNotNull);
    final status = await repository.watchSyncStatus().first;
    expect(status.online, isTrue);
  });

  group('overview and detail screens read only from local storage', () {
    test('games stream reactively from the cache', () async {
      final games = repository.watchGames();
      final first = await games.first;
      expect(first.map((game) => game.name), ['Chess', 'Tetris']);
      await pump();

      final leaderStream = repository.watchLeaderboard(1);
      final entries = await leaderStream.first;
      expect(entries, hasLength(1));
      expect(entries.single.score, 50);
      expect(entries.single.board.game.name, 'Tetris');
    });

    test('reads never touch the network', () async {
      source.failWithNetwork = true;
      connectivity.online = false;
      expect(await repository.fetchGames(), hasLength(2));
      expect(await repository.fetchLeaderboard(1), hasLength(1));
      expect(await repository.fetchMyScores(), hasLength(1));
    });
  });

  group('offline score withdrawal', () {
    test('is applied immediately and queued with an idempotency key',
        () async {
      connectivity.online = false;
      source.failWithNetwork = true;

      await repository.withdrawScore(11);

      // Optimistic local state: archived right away.
      final archived = await repository.fetchScore(11);
      expect(archived!.state, ScoreState.archived);

      // Still waiting in the persistent queue with a unique key.
      final pending = await store.pending();
      expect(pending, hasLength(1));
      expect(pending.single.idempotencyKey, isNotEmpty);
      expect(pending.single.userId, _guest.id);
      expect(pending.single.type, PendingOperationType.withdraw);

      // Connectivity returns: the queue drains automatically.
      connectivity.online = true;
      source.failWithNetwork = false;
      await engine.syncNow();
      await pump();

      expect(operations.source.withdrawCalls,
          [(11, pending.single.idempotencyKey)]);
      expect(await store.pending(), isEmpty);
    });

    test('queues survive an application restart', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      await repository.withdrawScore(11);
      final key = (await store.pending()).single.idempotencyKey;

      // Simulate a restart: a new engine over the same database replays the
      // queued operation once the server is reachable again.
      await engine.dispose();
      connectivity.online = true;
      source.failWithNetwork = false;
      final restartedEngine = SyncEngine(
        db: db,
        store: store,
        repository: repository,
        connectivity: connectivity,
        source: ApiScoreboardSource(operations: operations),
      );
      await restartedEngine.start();
      await pump();

      expect(operations.source.withdrawCalls, [(11, key)]);
      final remaining = await store.pending();
      expect(remaining, isEmpty);
      await restartedEngine.dispose();
    });

    test('refuses to withdraw someone else\'s score', () async {
      final other = score(12,
          boardId: 10,
          userId: '2',
          username: 'megi',
          state: ScoreState.pending);
      await store.upsertScore(other);
      await expectLater(
          repository.withdrawScore(12),
          throwsA(isA<PermissionDeniedException>()));
      expect(await store.pending(), isEmpty);
    });

    test('repeated withdrawal of an archived score conflicts', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      await repository.withdrawScore(11);
      await expectLater(
          repository.withdrawScore(11),
          throwsA(isA<ConflictException>()));
    });
  });

  group('offline score modification', () {
    test('keeps a single entry and updates the value in place', () async {
      connectivity.online = false;
      source.failWithNetwork = true;

      final modified = await repository.modifyScore(11, 42);
      expect(modified.score, 42);

      // No duplicate entry was created.
      final mine = await repository.fetchMyScores();
      expect(mine.where((entry) => entry.id == 11), hasLength(1));

      final pending = await store.pending();
      expect(pending.single.type, PendingOperationType.modify);
      expect(pending.single.value, 42);

      connectivity.online = true;
      source.failWithNetwork = false;
      await engine.syncNow();
      await pump();
      await awaitQuiescence();
      expect(operations.source.modifyCalls,
          [(11, 42, pending.single.idempotencyKey)]);
    });

    test('rejects values outside the board range only on the server',
        () async {
      // The client queue stores the operation; the server remains the
      // authority for the rules and reports violations back.
      source.failWithError = ConflictException('over capacity');
      await repository.modifyScore(11, 999);
      await engine.syncNow();
      await pump();
      final failed = await db.failedOperationCount();
      expect(failed, 1);
    });
  });

  group('offline score submission', () {
    setUp(() async {
      source.includeInitialSubmission = false;
      await engine.syncNow();
      await pump();
    });

    test('queues the submission and shows it immediately', () async {
      connectivity.online = false;
      source.failWithNetwork = true;

      final submitted = await repository.submitScore(1, 55);

      // Visible right away from the local cache under a placeholder id.
      expect(submitted.score, 55);
      expect(submitted.id, lessThan(0));
      expect(
          (await repository.fetchMyScores())
              .where((score) => score.id == submitted.id),
          hasLength(1));
      // It does not appear on the approved leaderboard.
      expect(
          (await repository.fetchLeaderboard(1))
              .where((score) => score.id == submitted.id),
          isEmpty);

      // The queue holds it with a unique idempotency key and the game.
      final pending = await store.pending();
      expect(pending, hasLength(1));
      expect(pending.single.type, PendingOperationType.submit);
      expect(pending.single.gameId, 1);
      expect(pending.single.value, 55);
      expect(pending.single.idempotencyKey, isNotEmpty);
      expect(pending.single.userId, _guest.id);
    });

    test('synchronizes with the idempotency key and replaces the '
        'placeholder', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      final submitted = await repository.submitScore(1, 60);
      final key = (await store.pending()).single.idempotencyKey;

      connectivity.online = true;
      source.failWithNetwork = false;
      await engine.syncNow();
      await pump();
      await awaitQuiescence();

      expect(operations.source.submitCalls, [(1, 60, key)]);
      expect(await store.pending(), isEmpty);
      // The placeholder is gone and the server's row is cached.
      expect(
          await repository.fetchScore(submitted.id), isNull);
      expect(
          (await repository.fetchMyScores())
              .where((score) => score.score == 60),
          hasLength(1));
    });

    test('survives an application restart while offline', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      final submitted = await repository.submitScore(1, 65);
      final key = (await store.pending()).single.idempotencyKey;

      // Simulate a restart: a new engine over the same database must keep
      // the queued submission and its placeholder until it can be sent.
      await engine.dispose();
      final restartedEngine = SyncEngine(
        db: db,
        store: store,
        repository: repository,
        connectivity: connectivity,
        source: ApiScoreboardSource(operations: operations),
      );
      await restartedEngine.start();
      await pump();
      await awaitQuiescence();

      expect(operations.source.submitCalls, isEmpty);
      final pending = await store.pending();
      expect(pending, hasLength(1));
      expect(pending.single.idempotencyKey, key);
      expect(
          await repository.fetchScore(submitted.id), isNotNull);

      // Once the server is reachable again, the restarted engine sends it.
      connectivity.online = true;
      source.failWithNetwork = false;
      await restartedEngine.syncNow();
      await pump();
      await awaitQuiescence();
      expect(operations.source.submitCalls, [(1, 65, key)]);
      expect(await store.pending(), isEmpty);

      await restartedEngine.dispose();
    });

    test('withdrawing a not-yet-synced submission drops it entirely',
        () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      final submitted = await repository.submitScore(1, 70);

      await repository.withdrawScore(submitted.id);

      expect(await store.pending(), isEmpty);
      expect(await repository.fetchScore(submitted.id), isNull);
    });

    test('server rejection marks the operation failed without syncing '
        'it again', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      await repository.submitScore(1, 9999);

      connectivity.online = true;
      source.failWithNetwork = false;
      source.failWithError = ConflictException('over capacity');
      await engine.syncNow();
      await pump();
      await awaitQuiescence();

      expect(await store.failedCount(), 1);

      // A permanently rejected submission is not retried anymore.
      final attempts = operations.source.submitCalls.length;
      await engine.syncNow();
      await pump();
      await awaitQuiescence();
      expect(operations.source.submitCalls, hasLength(attempts));
    });

    test('online submission still goes straight to the server', () async {
      final submitted = await repository.submitScore(1, 30);
      expect(submitted.id, 500);
      final call = operations.source.submitCalls.single;
      expect(call.$1, 1);
      expect(call.$2, 30);
      expect(call.$3, isNotEmpty);
    });
  });

  group('cache integrity', () {
    test('repeated synchronizations never duplicate cached scores',
        () async {
      // The initial sync in setUp already ran once; force a third.
      await engine.syncNow();
      await pump();
      await awaitQuiescence();
      await engine.syncNow();
      await pump();
      await awaitQuiescence();

      final scores = await db.select(db.cachedScores).get();
      final ids = scores.map((row) => row.id).toList();
      expect(ids.toSet(), ids,
          reason: 'score ids must stay unique: $ids');

      final games = await db.select(db.cachedGames).get();
      expect(games, hasLength(2));
      final boards = await db.select(db.cachedBoards).get();
      expect(boards.length, boards.map((b) => b.id).toSet().length);
    });

    test('upsert replaces an existing score instead of appending', () async {
      await store.upsertScore(
          score(21, boardId: 10, value: 5, state: ScoreState.pending));
      await store.upsertScore(
          score(21, boardId: 10, value: 7, state: ScoreState.approved));

      final rows = await db.select(db.cachedScores).get();
      final row = rows.where((entry) => entry.id == 21);
      expect(row, hasLength(1));
      expect(row.first.value, 7);
      expect(row.first.state, 'approved');
    });
  });

  group('legacy database migration', () {
    test('v1 caches are rebuilt and the operation queue is preserved',
        () async {
      final dir = Directory.systemTemp.createTempSync('scoreboard_legacy_');
      final file = File(p.join(dir.path, 'scoreboard_offline.sqlite'));

      // Recreate the version 1 schema exactly as shipped: no primary keys
      // on the cache tables and pre-existing duplicate rows.
      final raw = sqlite3.sqlite3.open(file.path);
      raw.execute(
          'CREATE TABLE cached_games (id INTEGER NOT NULL, name TEXT NOT NULL, '
          'genre TEXT NOT NULL, release_date_ms INTEGER NOT NULL)');
      raw.execute(
          'CREATE TABLE cached_boards (id INTEGER NOT NULL, game_id INTEGER NOT NULL '
          'REFERENCES cached_games (id), max_score INTEGER NOT NULL, capacity INTEGER NOT NULL, '
          'game_name TEXT NOT NULL, game_genre TEXT NOT NULL, game_release_date_ms INTEGER NOT NULL)');
      raw.execute(
          "CREATE TABLE cached_scores (id INTEGER NOT NULL, user_id TEXT NOT NULL, "
          "username TEXT NOT NULL, role TEXT NOT NULL DEFAULT 'guest', "
          'board_id INTEGER NOT NULL REFERENCES cached_boards (id), score_name TEXT NOT NULL, '
          'value INTEGER NOT NULL, state TEXT NOT NULL, created_at_ms INTEGER NOT NULL, '
          'last_modified_ms INTEGER NOT NULL)');
      raw.execute(
          'CREATE TABLE cached_meta (key TEXT NOT NULL, value TEXT NOT NULL)');
      raw.execute(
          'CREATE TABLE cached_operations (idempotency_key TEXT NOT NULL, user_id TEXT NOT NULL, '
          "type TEXT NOT NULL, score_id INTEGER NOT NULL, value INTEGER, created_at_ms INTEGER NOT NULL, "
          "sync_state TEXT NOT NULL DEFAULT 'pending', last_error TEXT)");
      raw.execute('CREATE UNIQUE INDEX idx_meta_key ON cached_meta ("key")');
      raw.execute('CREATE UNIQUE INDEX idx_operations_idempotency_key '
          'ON cached_operations (idempotency_key)');
      // Drift tracks the schema version with this pragma on the VM engine.
      raw.execute('PRAGMA user_version = 1');
      // Duplicated legacy rows and a queued operation that must survive.
      raw.execute("INSERT INTO cached_scores (id, user_id, username, board_id, "
          "score_name, value, state, created_at_ms, last_modified_ms) "
          "VALUES (11, '1', 'gost', 10, 'Submission', 1, 'pending', 0, 0)");
      raw.execute("INSERT INTO cached_scores (id, user_id, username, board_id, "
          "score_name, value, state, created_at_ms, last_modified_ms) "
          "VALUES (11, '1', 'gost', 10, 'Submission', 2, 'pending', 0, 0)");
      raw.execute("INSERT INTO cached_operations (idempotency_key, user_id, type, "
          "score_id, created_at_ms, sync_state) "
          "VALUES ('legacy-key', '1', 'withdraw', 11, 0, 'pending')");
      raw.dispose();

      // Opening with the current schema rebuilds the cache tables.
      final migrated = AppDatabase(NativeDatabase(file));
      expect(await migrated.schemaVersion, 3);

      final scores = await migrated.select(migrated.cachedScores).get();
      expect(scores, isEmpty,
          reason: 'duplicated legacy cache rows are dropped with the rebuild');

      final queue = await migrated.pendingOperations();
      expect(queue, hasLength(1));
      expect(queue.single.idempotencyKey, 'legacy-key');
      // The rebuilt schema enforces uniqueness through a real primary key.
      await migrated.enqueueOperation(PendingOperation(
        idempotencyKey: 'legacy-key',
        userId: '1',
        type: PendingOperationType.withdraw,
        scoreId: 11,
        createdAt: DateTime.now(),
      ));
      final after = await migrated.pendingOperations();
      expect(after, hasLength(1));

      await migrated.close();
      await dir.delete(recursive: true);
    });
  });

  group('user isolation', () {
    test('logout clears user data but preserves the queue', () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      await repository.withdrawScore(11);

      final sessionManager = SessionManager(
        _StubAuthRepository(),
        db: db,
        store: store,
      );
      await sessionManager.login('gost', 'gost123');
      await sessionManager.logout();

      // Cached submissions and catalogue metadata are gone ...
      expect(await repository.fetchMyScores(), isEmpty);
      expect(repository.lastSyncedAt, isNull);
      // ... while the queued operation survives, still owned by its user.
      final pending = await store.pending();
      expect(pending, hasLength(1));
      expect(pending.single.userId, _guest.id);
    });

    test('a different account never syncs the previous user\'s queue',
        () async {
      connectivity.online = false;
      source.failWithNetwork = true;
      await repository.withdrawScore(11);
      await pump(); // let any triggered sync attempt fail first
      final queuedKey = (await store.pending()).single.idempotencyKey;

      // Another user signs in on the same device.
      final another = const User(id: '2', username: 'megi', role: Role.guest);
      repository.setUser(another);
      await store.setUser(another.id);
      source.failWithNetwork = false;
      connectivity.online = true;
      await engine.syncNow();
      await pump();

      expect(operations.source.withdrawCalls, isEmpty);
      expect(await store.pending(another.id), isEmpty);
      // The other user's operation is still queued for its owner.
      final remaining = await store.pending();
      expect(remaining, hasLength(1));
      expect(remaining.single.idempotencyKey, queuedKey);
    });
  });
}

const _guest = User(id: '1', username: 'gost', role: Role.guest);

class _StubAuthRepository implements AuthRepository {
  @override
  Future<User> login(String username, String password) async => _guest;

  @override
  Future<void> logout() async {}

  @override
  Future<User?> getSession() async => null;
}

