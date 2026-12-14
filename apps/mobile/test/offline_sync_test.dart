import 'dart:async';

import 'package:drift/native.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scoreboard_system/local/db.dart';
import 'package:scoreboard_system/local/offline_repository.dart';
import 'package:scoreboard_system/local/offline_store.dart';
import 'package:scoreboard_system/local/session_manager.dart';
import 'package:scoreboard_system/local/connectivity.dart';
import 'package:scoreboard_system/sync/sync_engine.dart';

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