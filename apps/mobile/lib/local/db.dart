import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'db.g.dart';

/// Cached copy of the games catalogue.
class CachedGames extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get genre => text()();
  IntColumn get releaseDateMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Denormalised board + game so a board row is self-contained.
class CachedBoards extends Table {
  IntColumn get id => integer()();
  IntColumn get gameId => integer().references(CachedGames, #id)();
  IntColumn get maxScore => integer()();
  IntColumn get capacity => integer()();
  TextColumn get gameName => text()();
  TextColumn get gameGenre => text()();
  IntColumn get gameReleaseDateMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Every score the client knows about (leaderboards and own submissions).
class CachedScores extends Table {
  IntColumn get id => integer()();
  TextColumn get userId => text()();
  TextColumn get username => text()();
  TextColumn get role => text().withDefault(const Constant('guest'))();
  IntColumn get boardId => integer().references(CachedBoards, #id)();
  TextColumn get scoreName => text()();
  IntColumn get value => integer()();
  TextColumn get state => text()();
  IntColumn get createdAtMs => integer()();
  IntColumn get lastModifiedMs => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Key/value metadata such as the last successful synchronization time.
@TableIndex(
  name: 'idx_meta_key',
  columns: {#key},
  unique: true,
)
class CachedMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Persistent queue of score operations that still have to reach the
/// server. Rows survive logout and application restarts; each row carries
/// the user it belongs to and the key that makes its synchronization
/// idempotent.
@TableIndex(
  name: 'idx_operations_idempotency_key',
  columns: {#idempotencyKey},
  unique: true,
)
class CachedOperations extends Table {
  TextColumn get idempotencyKey => text()();
  TextColumn get userId => text()();
  TextColumn get type => text()();
  IntColumn get scoreId => integer()();
  IntColumn get value => integer().nullable()();
  IntColumn get createdAtMs => integer()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get lastError => text().nullable()();

  /// Game of a queued submission; the score row itself does not exist
  /// server-side until the operation is synchronized.
  IntColumn get gameId => integer().nullable()();
}

@DriftDatabase(
  tables: [CachedGames, CachedBoards, CachedScores, CachedMeta, CachedOperations],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  AppDatabase.local() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  /// Version 1 created the cache tables without primary keys, which let
  /// every synchronization insert duplicate rows; version 3 adds the game
  /// of queued submissions to the operation queue. Cache content is derived
  /// from the server and is rebuilt on the next sync, while the queued
  /// operations are carried over to the rebuilt schema.
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (migrator, from, to) async {
          if (from >= 3) return;
          // Read the queue before any schema change; older schema versions
          // do not have the game_id column yet.
          final queueRows = await (customSelect(
            'SELECT idempotency_key, user_id, type, score_id, value, '
            'created_at_ms, sync_state, last_error FROM cached_operations',
          )).get();
          if (from < 2) {
            // Version 1 shipped its index outside the drift schema
            // metadata, so drop it explicitly before recreating the table.
            await customStatement('DROP INDEX IF EXISTS idx_meta_key');
            for (final entity in <DatabaseSchemaEntity>[
              cachedScores,
              cachedBoards,
              cachedGames,
              cachedMeta,
            ]) {
              await migrator.drop(entity);
            }
            await migrator.create(cachedGames);
            await migrator.create(cachedBoards);
            await migrator.create(cachedScores);
            await migrator.create(cachedMeta);
            await customStatement(
                'CREATE UNIQUE INDEX IF NOT EXISTS idx_meta_key '
                'ON cached_meta ("key")');
          }
          await migrator.addColumn(
              cachedOperations, cachedOperations.gameId);
          final operations = [
            for (final row in queueRows)
              CachedOperation(
                idempotencyKey: row.read<String>('idempotency_key'),
                userId: row.read<String>('user_id'),
                type: row.read<String>('type'),
                scoreId: row.read<int>('score_id'),
                value: row.readNullable<int>('value'),
                createdAtMs: row.read<int>('created_at_ms'),
                syncState: row.read<String>('sync_state'),
                lastError: row.readNullable<String>('last_error'),
              ),
          ];
          await batch((batch) {
            batch.insertAll(cachedOperations, operations,
                mode: InsertMode.insertOrIgnore);
          });
        },
      );

  static QueryExecutor _openConnection() => LazyDatabase(() async {
        final dir = await getApplicationDocumentsDirectory();
        final file = File(p.join(dir.path, 'scoreboard_offline.sqlite'));
        return NativeDatabase.createInBackground(file);
      });

// ---------------------------------------------------------------------------
// Mapping helpers
// ---------------------------------------------------------------------------

  CachedGame toGameRow(Game game) => CachedGame(
        id: game.id,
        name: game.name,
        genre: game.genre,
        releaseDateMs: game.releaseDate.millisecondsSinceEpoch,
      );

  CachedBoard toBoardRow(Board board) => CachedBoard(
        id: board.id,
        gameId: board.game.id,
        maxScore: board.maxScore,
        capacity: board.capacity,
        gameName: board.game.name,
        gameGenre: board.game.genre,
        gameReleaseDateMs: board.game.releaseDate.millisecondsSinceEpoch,
      );

  CachedScore toScoreRow(Score score) => CachedScore(
        id: score.id,
        userId: score.user.id,
        username: score.user.username,
        role: score.user.isAdmin ? 'admin' : 'guest',
        boardId: score.board.id,
        scoreName: score.name,
        value: score.score,
        state: score.state.name,
        createdAtMs: score.createdAt.millisecondsSinceEpoch,
        lastModifiedMs: score.lastModified.millisecondsSinceEpoch,
      );

  Game rowToGame(CachedGame row) => Game(
        id: row.id,
        name: row.name,
        genre: row.genre,
        releaseDate:
            DateTime.fromMillisecondsSinceEpoch(row.releaseDateMs, isUtc: true),
      );

  Game boardRowToGame(CachedBoard row) => Game(
        id: row.gameId,
        name: row.gameName,
        genre: row.gameGenre,
        releaseDate: DateTime.fromMillisecondsSinceEpoch(row.gameReleaseDateMs,
            isUtc: true),
      );

  Board rowToBoard(CachedBoard row) => Board(
        id: row.id,
        maxScore: row.maxScore,
        capacity: row.capacity,
        game: boardRowToGame(row),
      );

  Score scoreFromJoined(TypedResult row) => Score(
        id: row.readTable(cachedScores).id,
        name: row.readTable(cachedScores).scoreName,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.readTable(cachedScores).createdAtMs,
            isUtc: true),
        lastModified: DateTime.fromMillisecondsSinceEpoch(
            row.readTable(cachedScores).lastModifiedMs,
            isUtc: true),
        score: row.readTable(cachedScores).value,
        board: rowToBoard(row.readTable(cachedBoards)),
        user: User(
          id: row.readTable(cachedScores).userId,
          username: row.readTable(cachedScores).username,
          role: row.readTable(cachedScores).role == 'admin'
              ? Role.admin
              : Role.guest,
        ),
      )..state = ScoreState.values.firstWhere(
          (state) => state.name == row.readTable(cachedScores).state,
          orElse: () => ScoreState.pending);

  JoinedSelectStatement<HasResultSet, dynamic> _scoresQuery() =>
      select(cachedScores).join([
        innerJoin(cachedBoards, cachedBoards.id.equalsExp(cachedScores.boardId)),
      ]);

// ---------------------------------------------------------------------------
// Catalogue cache writes
// ---------------------------------------------------------------------------

  Future<void> replaceCatalogue({
    required List<Game> games,
    required Map<int, Board> boards,
    required List<Score> scores,
  }) =>
      transaction(() async {
        // The server catalogue is authoritative: scores that no longer
        // exist on the server (including stale rows from previous
        // accounts) must not survive a refresh. Negative ids are local
        // placeholders for submissions still waiting in the queue and are
        // kept until they are synchronized.
        await (delete(cachedScores)
              ..where((row) => row.id.isBiggerOrEqualValue(0)))
            .go();
        await delete(cachedGames).go();
        await delete(cachedBoards).go();
        await batch((batch) {
          batch.insertAll(cachedGames, games.map(toGameRow),
              mode: InsertMode.insertOrReplace);
          batch.insertAll(
              cachedBoards, boards.values.map(toBoardRow),
              mode: InsertMode.insertOrReplace);
        });
        await upsertScores(scores);
      });

  Future<void> upsertScores(List<Score> scores) => batch((batch) {
        batch.insertAll(cachedScores, scores.map(toScoreRow),
            mode: InsertMode.insertOrReplace);
      });

  Future<void> applyLocal({
    required int scoreId,
    ScoreState? state,
    int? value,
    DateTime? lastModified,
  }) {
    final companion = CachedScoresCompanion(
      state: state == null ? const Value.absent() : Value(state.name),
      value: value == null ? const Value.absent() : Value(value),
      lastModifiedMs: lastModified == null
          ? const Value.absent()
          : Value(lastModified.millisecondsSinceEpoch),
    );
    return (update(cachedScores)
          ..where((row) => row.id.equals(scoreId)))
        .write(companion);
  }

  /// Removes a locally queued submission placeholder.
  Future<void> deleteScoreRow(int scoreId) =>
      (delete(cachedScores)..where((row) => row.id.equals(scoreId))).go();

  Future<void> clearUserData() async {
    await delete(cachedScores).go();
    await delete(cachedMeta).go();
  }

  Future<void> clearAll() async {
    await delete(cachedScores).go();
    await delete(cachedGames).go();
    await delete(cachedBoards).go();
    await delete(cachedMeta).go();
  }

  Future<bool> hasCachedData() async {
    final rows = await select(cachedGames).get();
    return rows.isNotEmpty;
  }

  Future<String?> readMeta(String key) async {
    final row = await (select(cachedMeta)
          ..where((m) => m.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> writeMeta(String key, String value) =>
      into(cachedMeta).insert(
        CachedMetaData(key: key, value: value),
        onConflict: DoUpdate(
          (_) => CachedMetaCompanion(value: Value(value)),
          target: [cachedMeta.key],
        ),
      );

// ---------------------------------------------------------------------------
// Reactive cache reads
// ---------------------------------------------------------------------------

  Stream<List<Game>> watchGames() =>
      (select(cachedGames)..orderBy([(row) => OrderingTerm.asc(row.name)]))
          .watch()
          .map((rows) => rows.map(rowToGame).toList(growable: false));

  Stream<Game?> watchGame(int gameId) =>
      (select(cachedGames)..where((row) => row.id.equals(gameId)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : rowToGame(row));

  Future<Game?> gameById(int gameId) async {
    final row = await (select(cachedGames)
          ..where((t) => t.id.equals(gameId)))
        .getSingleOrNull();
    return row == null ? null : rowToGame(row);
  }

  Stream<Board?> watchBoard(int gameId) =>
      (select(cachedBoards)..where((row) => row.gameId.equals(gameId)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : rowToBoard(row));

  Future<Board?> boardByGameId(int gameId) async {
    final row = await (select(cachedBoards)
          ..where((t) => t.gameId.equals(gameId)))
        .getSingleOrNull();
    return row == null ? null : rowToBoard(row);
  }

  Stream<List<Score>> watchLeaderboard(int gameId) {
    final query = _scoresQuery()
      ..where(cachedBoards.gameId.equals(gameId) &
          cachedScores.state.equals('approved'))
      ..orderBy([OrderingTerm.desc(cachedScores.value)]);
    return query
        .watch()
        .map((rows) => rows.map(scoreFromJoined).toList(growable: false));
  }

  Future<List<Score>> leaderboardOf(int gameId) async {
    final query = _scoresQuery()
      ..where(cachedBoards.gameId.equals(gameId) &
          cachedScores.state.equals('approved'))
      ..orderBy([OrderingTerm.desc(cachedScores.value)]);
    final rows = await query.get();
    return rows.map(scoreFromJoined).toList(growable: false);
  }

  Stream<Score?> watchScore(int scoreId) {
    final query = _scoresQuery()..where(cachedScores.id.equals(scoreId));
    return query.watchSingleOrNull().map((row) => row?.let(scoreFromJoined));
  }

  Future<Score?> scoreById(int scoreId) async {
    final query = _scoresQuery()..where(cachedScores.id.equals(scoreId));
    final row = await query.getSingleOrNull();
    return row?.let(scoreFromJoined);
  }

  Stream<List<Score>> watchMyScores(String userId) {
    final query = _scoresQuery()
      ..where(cachedScores.userId.equals(userId))
      ..orderBy([
        OrderingTerm.desc(cachedScores.createdAtMs),
        OrderingTerm.desc(cachedScores.id),
      ]);
    return query
        .watch()
        .map((rows) => rows.map(scoreFromJoined).toList(growable: false));
  }

  Future<List<Score>> myScoresOf(String userId) async {
    final query = _scoresQuery()
      ..where(cachedScores.userId.equals(userId))
      ..orderBy([
        OrderingTerm.desc(cachedScores.createdAtMs),
        OrderingTerm.desc(cachedScores.id),
      ]);
    final rows = await query.get();
    return rows.map(scoreFromJoined).toList(growable: false);
  }

  Future<List<Score>> allScoresCached() async {
    final query = _scoresQuery()
      ..orderBy([OrderingTerm.desc(cachedScores.createdAtMs)]);
    final rows = await query.get();
    return rows.map(scoreFromJoined).toList(growable: false);
  }

// ---------------------------------------------------------------------------
// Persistent pending-operation queue
// ---------------------------------------------------------------------------

  CachedOperation toOperationRow(PendingOperation operation) =>
      CachedOperation(
        idempotencyKey: operation.idempotencyKey,
        userId: operation.userId,
        type: operation.type.name,
        scoreId: operation.scoreId,
        value: operation.value,
        createdAtMs: operation.createdAt.millisecondsSinceEpoch,
        syncState: 'pending',
        lastError: null,
        gameId: operation.gameId,
      );

  PendingOperation operationFromRow(CachedOperation row) =>
      PendingOperation(
        idempotencyKey: row.idempotencyKey,
        userId: row.userId,
        type: switch (row.type) {
          'modify' => PendingOperationType.modify,
          'submit' => PendingOperationType.submit,
          _ => PendingOperationType.withdraw,
        },
        scoreId: row.scoreId,
        value: row.value,
        gameId: row.gameId,
        createdAt: DateTime.fromMillisecondsSinceEpoch(row.createdAtMs),
      );

  Future<void> enqueueOperation(PendingOperation operation) =>
      into(cachedOperations).insert(toOperationRow(operation),
          onConflict: DoUpdate((_) => CachedOperationsCompanion(
                syncState: const Value('pending'),
                value: Value<int?>(operation.value),
                createdAtMs:
                    Value(operation.createdAt.millisecondsSinceEpoch),
                lastError: const Value<String?>(null),
              ), target: [cachedOperations.idempotencyKey]));

  Future<List<PendingOperation>> pendingOperations([String? userId]) async {
    // Only genuinely pending operations are replayed; permanently failed
    // ones (rejected by the server rules) stay out of the queue and are
    // surfaced separately via failedCount.
    final query = select(cachedOperations)
      ..where((row) => row.syncState.equals('pending'));
    if (userId != null) {
      query.where((row) => row.userId.equals(userId));
    }
    query.orderBy([(row) => OrderingTerm.asc(row.createdAtMs)]);
    final rows = await query.get();
    return rows.map(operationFromRow).toList(growable: false);
  }

  Stream<List<PendingOperation>> watchOperations([String? userId]) {
    final query = select(cachedOperations)
      ..where((row) => row.syncState.isIn(<String>['pending', 'failed']));
    if (userId != null) {
      query.where((row) => row.userId.equals(userId));
    }
    query.orderBy([(row) => OrderingTerm.asc(row.createdAtMs)]);
    return query.watch().map((rows) =>
        rows.map(operationFromRow).toList(growable: false));
  }

  Future<void> removeOperation(String idempotencyKey) =>
      (delete(cachedOperations)
            ..where((row) => row.idempotencyKey.equals(idempotencyKey)))
          .go();

  Future<void> markOperationFailed(String idempotencyKey, String message) =>
      (update(cachedOperations)
            ..where((row) => row.idempotencyKey.equals(idempotencyKey)))
          .write(CachedOperationsCompanion(
        syncState: const Value('failed'),
        lastError: Value(message),
      ));

  Future<List<({String key, String message})>>
    failedOperations(String userId) async {
      final rows = await (select(cachedOperations)
        ..where((row) =>
        row.userId.equals(userId) &
        row.syncState.equals('failed'))
        ..orderBy([
              (row) => OrderingTerm.asc(row.createdAtMs),
        ]))
          .get();

      return rows.map((row) => (
      key: row.idempotencyKey,
      message: row.lastError ?? 'The operation was rejected.',
      )).toList();
  }

  Stream<List<({String key, String message})>>
  watchFailedOperations(String userId) {
    final query = select(cachedOperations)
      ..where((row) =>
      row.userId.equals(userId) &
      row.syncState.equals('failed'))
      ..orderBy([
            (row) => OrderingTerm.asc(row.createdAtMs),
      ]);

    return query.watch().map(
          (rows) => rows.map((row) => (
      key: row.idempotencyKey,
      message: row.lastError ?? 'The operation was rejected.',
      )).toList(),
    );
  }

  Future<void> acknowledgeFailedOperation(
      String userId,
      String idempotencyKey,
      ) async {
    await (delete(cachedOperations)
      ..where((row) =>
      row.userId.equals(userId) &
      row.idempotencyKey.equals(idempotencyKey) &
      row.syncState.equals('failed')))
        .go();
  }

  Future<int> failedOperationCount([String? userId]) async {
    final query = select(cachedOperations)
      ..where((row) => row.syncState.equals('failed'));
    if (userId != null) {
      query.where((row) => row.userId.equals(userId));
    }
    final rows = await query.get();
    return rows.length;
  }

  Future<void> clearOperationsOfUser(String userId) =>
      (delete(cachedOperations)
            ..where((row) => row.userId.equals(userId)))
          .go();
}

extension<T> on T? {
  R? let<R>(R Function(T value) transform) {
    final value = this;
    return value == null ? null : transform(value);
  }
}