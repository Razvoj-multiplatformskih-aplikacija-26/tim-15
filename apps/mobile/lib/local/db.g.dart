// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $CachedGamesTable extends CachedGames
    with TableInfo<$CachedGamesTable, CachedGame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedGamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
    'genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _releaseDateMsMeta = const VerificationMeta(
    'releaseDateMs',
  );
  @override
  late final GeneratedColumn<int> releaseDateMs = GeneratedColumn<int>(
    'release_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, genre, releaseDateMs];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_games';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedGame> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
        _genreMeta,
        genre.isAcceptableOrUnknown(data['genre']!, _genreMeta),
      );
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('release_date_ms')) {
      context.handle(
        _releaseDateMsMeta,
        releaseDateMs.isAcceptableOrUnknown(
          data['release_date_ms']!,
          _releaseDateMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_releaseDateMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedGame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedGame(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      genre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genre'],
      )!,
      releaseDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}release_date_ms'],
      )!,
    );
  }

  @override
  $CachedGamesTable createAlias(String alias) {
    return $CachedGamesTable(attachedDatabase, alias);
  }
}

class CachedGame extends DataClass implements Insertable<CachedGame> {
  final int id;
  final String name;
  final String genre;
  final int releaseDateMs;
  const CachedGame({
    required this.id,
    required this.name,
    required this.genre,
    required this.releaseDateMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['genre'] = Variable<String>(genre);
    map['release_date_ms'] = Variable<int>(releaseDateMs);
    return map;
  }

  CachedGamesCompanion toCompanion(bool nullToAbsent) {
    return CachedGamesCompanion(
      id: Value(id),
      name: Value(name),
      genre: Value(genre),
      releaseDateMs: Value(releaseDateMs),
    );
  }

  factory CachedGame.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedGame(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      genre: serializer.fromJson<String>(json['genre']),
      releaseDateMs: serializer.fromJson<int>(json['releaseDateMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'genre': serializer.toJson<String>(genre),
      'releaseDateMs': serializer.toJson<int>(releaseDateMs),
    };
  }

  CachedGame copyWith({
    int? id,
    String? name,
    String? genre,
    int? releaseDateMs,
  }) => CachedGame(
    id: id ?? this.id,
    name: name ?? this.name,
    genre: genre ?? this.genre,
    releaseDateMs: releaseDateMs ?? this.releaseDateMs,
  );
  CachedGame copyWithCompanion(CachedGamesCompanion data) {
    return CachedGame(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      genre: data.genre.present ? data.genre.value : this.genre,
      releaseDateMs: data.releaseDateMs.present
          ? data.releaseDateMs.value
          : this.releaseDateMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedGame(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('genre: $genre, ')
          ..write('releaseDateMs: $releaseDateMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, genre, releaseDateMs);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedGame &&
          other.id == this.id &&
          other.name == this.name &&
          other.genre == this.genre &&
          other.releaseDateMs == this.releaseDateMs);
}

class CachedGamesCompanion extends UpdateCompanion<CachedGame> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> genre;
  final Value<int> releaseDateMs;
  const CachedGamesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.genre = const Value.absent(),
    this.releaseDateMs = const Value.absent(),
  });
  CachedGamesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String genre,
    required int releaseDateMs,
  }) : name = Value(name),
       genre = Value(genre),
       releaseDateMs = Value(releaseDateMs);
  static Insertable<CachedGame> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? genre,
    Expression<int>? releaseDateMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (genre != null) 'genre': genre,
      if (releaseDateMs != null) 'release_date_ms': releaseDateMs,
    });
  }

  CachedGamesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? genre,
    Value<int>? releaseDateMs,
  }) {
    return CachedGamesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      genre: genre ?? this.genre,
      releaseDateMs: releaseDateMs ?? this.releaseDateMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (releaseDateMs.present) {
      map['release_date_ms'] = Variable<int>(releaseDateMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedGamesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('genre: $genre, ')
          ..write('releaseDateMs: $releaseDateMs')
          ..write(')'))
        .toString();
  }
}

class $CachedBoardsTable extends CachedBoards
    with TableInfo<$CachedBoardsTable, CachedBoard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedBoardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_games (id)',
    ),
  );
  static const VerificationMeta _maxScoreMeta = const VerificationMeta(
    'maxScore',
  );
  @override
  late final GeneratedColumn<int> maxScore = GeneratedColumn<int>(
    'max_score',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _capacityMeta = const VerificationMeta(
    'capacity',
  );
  @override
  late final GeneratedColumn<int> capacity = GeneratedColumn<int>(
    'capacity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameNameMeta = const VerificationMeta(
    'gameName',
  );
  @override
  late final GeneratedColumn<String> gameName = GeneratedColumn<String>(
    'game_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameGenreMeta = const VerificationMeta(
    'gameGenre',
  );
  @override
  late final GeneratedColumn<String> gameGenre = GeneratedColumn<String>(
    'game_genre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameReleaseDateMsMeta = const VerificationMeta(
    'gameReleaseDateMs',
  );
  @override
  late final GeneratedColumn<int> gameReleaseDateMs = GeneratedColumn<int>(
    'game_release_date_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    gameId,
    maxScore,
    capacity,
    gameName,
    gameGenre,
    gameReleaseDateMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_boards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedBoard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    } else if (isInserting) {
      context.missing(_gameIdMeta);
    }
    if (data.containsKey('max_score')) {
      context.handle(
        _maxScoreMeta,
        maxScore.isAcceptableOrUnknown(data['max_score']!, _maxScoreMeta),
      );
    } else if (isInserting) {
      context.missing(_maxScoreMeta);
    }
    if (data.containsKey('capacity')) {
      context.handle(
        _capacityMeta,
        capacity.isAcceptableOrUnknown(data['capacity']!, _capacityMeta),
      );
    } else if (isInserting) {
      context.missing(_capacityMeta);
    }
    if (data.containsKey('game_name')) {
      context.handle(
        _gameNameMeta,
        gameName.isAcceptableOrUnknown(data['game_name']!, _gameNameMeta),
      );
    } else if (isInserting) {
      context.missing(_gameNameMeta);
    }
    if (data.containsKey('game_genre')) {
      context.handle(
        _gameGenreMeta,
        gameGenre.isAcceptableOrUnknown(data['game_genre']!, _gameGenreMeta),
      );
    } else if (isInserting) {
      context.missing(_gameGenreMeta);
    }
    if (data.containsKey('game_release_date_ms')) {
      context.handle(
        _gameReleaseDateMsMeta,
        gameReleaseDateMs.isAcceptableOrUnknown(
          data['game_release_date_ms']!,
          _gameReleaseDateMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gameReleaseDateMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedBoard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedBoard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      )!,
      maxScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_score'],
      )!,
      capacity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}capacity'],
      )!,
      gameName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_name'],
      )!,
      gameGenre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}game_genre'],
      )!,
      gameReleaseDateMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_release_date_ms'],
      )!,
    );
  }

  @override
  $CachedBoardsTable createAlias(String alias) {
    return $CachedBoardsTable(attachedDatabase, alias);
  }
}

class CachedBoard extends DataClass implements Insertable<CachedBoard> {
  final int id;
  final int gameId;
  final int maxScore;
  final int capacity;
  final String gameName;
  final String gameGenre;
  final int gameReleaseDateMs;
  const CachedBoard({
    required this.id,
    required this.gameId,
    required this.maxScore,
    required this.capacity,
    required this.gameName,
    required this.gameGenre,
    required this.gameReleaseDateMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['game_id'] = Variable<int>(gameId);
    map['max_score'] = Variable<int>(maxScore);
    map['capacity'] = Variable<int>(capacity);
    map['game_name'] = Variable<String>(gameName);
    map['game_genre'] = Variable<String>(gameGenre);
    map['game_release_date_ms'] = Variable<int>(gameReleaseDateMs);
    return map;
  }

  CachedBoardsCompanion toCompanion(bool nullToAbsent) {
    return CachedBoardsCompanion(
      id: Value(id),
      gameId: Value(gameId),
      maxScore: Value(maxScore),
      capacity: Value(capacity),
      gameName: Value(gameName),
      gameGenre: Value(gameGenre),
      gameReleaseDateMs: Value(gameReleaseDateMs),
    );
  }

  factory CachedBoard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedBoard(
      id: serializer.fromJson<int>(json['id']),
      gameId: serializer.fromJson<int>(json['gameId']),
      maxScore: serializer.fromJson<int>(json['maxScore']),
      capacity: serializer.fromJson<int>(json['capacity']),
      gameName: serializer.fromJson<String>(json['gameName']),
      gameGenre: serializer.fromJson<String>(json['gameGenre']),
      gameReleaseDateMs: serializer.fromJson<int>(json['gameReleaseDateMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameId': serializer.toJson<int>(gameId),
      'maxScore': serializer.toJson<int>(maxScore),
      'capacity': serializer.toJson<int>(capacity),
      'gameName': serializer.toJson<String>(gameName),
      'gameGenre': serializer.toJson<String>(gameGenre),
      'gameReleaseDateMs': serializer.toJson<int>(gameReleaseDateMs),
    };
  }

  CachedBoard copyWith({
    int? id,
    int? gameId,
    int? maxScore,
    int? capacity,
    String? gameName,
    String? gameGenre,
    int? gameReleaseDateMs,
  }) => CachedBoard(
    id: id ?? this.id,
    gameId: gameId ?? this.gameId,
    maxScore: maxScore ?? this.maxScore,
    capacity: capacity ?? this.capacity,
    gameName: gameName ?? this.gameName,
    gameGenre: gameGenre ?? this.gameGenre,
    gameReleaseDateMs: gameReleaseDateMs ?? this.gameReleaseDateMs,
  );
  CachedBoard copyWithCompanion(CachedBoardsCompanion data) {
    return CachedBoard(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
      maxScore: data.maxScore.present ? data.maxScore.value : this.maxScore,
      capacity: data.capacity.present ? data.capacity.value : this.capacity,
      gameName: data.gameName.present ? data.gameName.value : this.gameName,
      gameGenre: data.gameGenre.present ? data.gameGenre.value : this.gameGenre,
      gameReleaseDateMs: data.gameReleaseDateMs.present
          ? data.gameReleaseDateMs.value
          : this.gameReleaseDateMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedBoard(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('maxScore: $maxScore, ')
          ..write('capacity: $capacity, ')
          ..write('gameName: $gameName, ')
          ..write('gameGenre: $gameGenre, ')
          ..write('gameReleaseDateMs: $gameReleaseDateMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    gameId,
    maxScore,
    capacity,
    gameName,
    gameGenre,
    gameReleaseDateMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedBoard &&
          other.id == this.id &&
          other.gameId == this.gameId &&
          other.maxScore == this.maxScore &&
          other.capacity == this.capacity &&
          other.gameName == this.gameName &&
          other.gameGenre == this.gameGenre &&
          other.gameReleaseDateMs == this.gameReleaseDateMs);
}

class CachedBoardsCompanion extends UpdateCompanion<CachedBoard> {
  final Value<int> id;
  final Value<int> gameId;
  final Value<int> maxScore;
  final Value<int> capacity;
  final Value<String> gameName;
  final Value<String> gameGenre;
  final Value<int> gameReleaseDateMs;
  const CachedBoardsCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
    this.maxScore = const Value.absent(),
    this.capacity = const Value.absent(),
    this.gameName = const Value.absent(),
    this.gameGenre = const Value.absent(),
    this.gameReleaseDateMs = const Value.absent(),
  });
  CachedBoardsCompanion.insert({
    this.id = const Value.absent(),
    required int gameId,
    required int maxScore,
    required int capacity,
    required String gameName,
    required String gameGenre,
    required int gameReleaseDateMs,
  }) : gameId = Value(gameId),
       maxScore = Value(maxScore),
       capacity = Value(capacity),
       gameName = Value(gameName),
       gameGenre = Value(gameGenre),
       gameReleaseDateMs = Value(gameReleaseDateMs);
  static Insertable<CachedBoard> custom({
    Expression<int>? id,
    Expression<int>? gameId,
    Expression<int>? maxScore,
    Expression<int>? capacity,
    Expression<String>? gameName,
    Expression<String>? gameGenre,
    Expression<int>? gameReleaseDateMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
      if (maxScore != null) 'max_score': maxScore,
      if (capacity != null) 'capacity': capacity,
      if (gameName != null) 'game_name': gameName,
      if (gameGenre != null) 'game_genre': gameGenre,
      if (gameReleaseDateMs != null) 'game_release_date_ms': gameReleaseDateMs,
    });
  }

  CachedBoardsCompanion copyWith({
    Value<int>? id,
    Value<int>? gameId,
    Value<int>? maxScore,
    Value<int>? capacity,
    Value<String>? gameName,
    Value<String>? gameGenre,
    Value<int>? gameReleaseDateMs,
  }) {
    return CachedBoardsCompanion(
      id: id ?? this.id,
      gameId: gameId ?? this.gameId,
      maxScore: maxScore ?? this.maxScore,
      capacity: capacity ?? this.capacity,
      gameName: gameName ?? this.gameName,
      gameGenre: gameGenre ?? this.gameGenre,
      gameReleaseDateMs: gameReleaseDateMs ?? this.gameReleaseDateMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (maxScore.present) {
      map['max_score'] = Variable<int>(maxScore.value);
    }
    if (capacity.present) {
      map['capacity'] = Variable<int>(capacity.value);
    }
    if (gameName.present) {
      map['game_name'] = Variable<String>(gameName.value);
    }
    if (gameGenre.present) {
      map['game_genre'] = Variable<String>(gameGenre.value);
    }
    if (gameReleaseDateMs.present) {
      map['game_release_date_ms'] = Variable<int>(gameReleaseDateMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedBoardsCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId, ')
          ..write('maxScore: $maxScore, ')
          ..write('capacity: $capacity, ')
          ..write('gameName: $gameName, ')
          ..write('gameGenre: $gameGenre, ')
          ..write('gameReleaseDateMs: $gameReleaseDateMs')
          ..write(')'))
        .toString();
  }
}

class $CachedScoresTable extends CachedScores
    with TableInfo<$CachedScoresTable, CachedScore> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedScoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('guest'),
  );
  static const VerificationMeta _boardIdMeta = const VerificationMeta(
    'boardId',
  );
  @override
  late final GeneratedColumn<int> boardId = GeneratedColumn<int>(
    'board_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cached_boards (id)',
    ),
  );
  static const VerificationMeta _scoreNameMeta = const VerificationMeta(
    'scoreName',
  );
  @override
  late final GeneratedColumn<String> scoreName = GeneratedColumn<String>(
    'score_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastModifiedMsMeta = const VerificationMeta(
    'lastModifiedMs',
  );
  @override
  late final GeneratedColumn<int> lastModifiedMs = GeneratedColumn<int>(
    'last_modified_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    username,
    role,
    boardId,
    scoreName,
    value,
    state,
    createdAtMs,
    lastModifiedMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_scores';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedScore> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('board_id')) {
      context.handle(
        _boardIdMeta,
        boardId.isAcceptableOrUnknown(data['board_id']!, _boardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_boardIdMeta);
    }
    if (data.containsKey('score_name')) {
      context.handle(
        _scoreNameMeta,
        scoreName.isAcceptableOrUnknown(data['score_name']!, _scoreNameMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreNameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('last_modified_ms')) {
      context.handle(
        _lastModifiedMsMeta,
        lastModifiedMs.isAcceptableOrUnknown(
          data['last_modified_ms']!,
          _lastModifiedMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastModifiedMsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedScore map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedScore(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      )!,
      boardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}board_id'],
      )!,
      scoreName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}score_name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      lastModifiedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_modified_ms'],
      )!,
    );
  }

  @override
  $CachedScoresTable createAlias(String alias) {
    return $CachedScoresTable(attachedDatabase, alias);
  }
}

class CachedScore extends DataClass implements Insertable<CachedScore> {
  final int id;
  final String userId;
  final String username;
  final String role;
  final int boardId;
  final String scoreName;
  final int value;
  final String state;
  final int createdAtMs;
  final int lastModifiedMs;
  const CachedScore({
    required this.id,
    required this.userId,
    required this.username,
    required this.role,
    required this.boardId,
    required this.scoreName,
    required this.value,
    required this.state,
    required this.createdAtMs,
    required this.lastModifiedMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['username'] = Variable<String>(username);
    map['role'] = Variable<String>(role);
    map['board_id'] = Variable<int>(boardId);
    map['score_name'] = Variable<String>(scoreName);
    map['value'] = Variable<int>(value);
    map['state'] = Variable<String>(state);
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['last_modified_ms'] = Variable<int>(lastModifiedMs);
    return map;
  }

  CachedScoresCompanion toCompanion(bool nullToAbsent) {
    return CachedScoresCompanion(
      id: Value(id),
      userId: Value(userId),
      username: Value(username),
      role: Value(role),
      boardId: Value(boardId),
      scoreName: Value(scoreName),
      value: Value(value),
      state: Value(state),
      createdAtMs: Value(createdAtMs),
      lastModifiedMs: Value(lastModifiedMs),
    );
  }

  factory CachedScore.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedScore(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      username: serializer.fromJson<String>(json['username']),
      role: serializer.fromJson<String>(json['role']),
      boardId: serializer.fromJson<int>(json['boardId']),
      scoreName: serializer.fromJson<String>(json['scoreName']),
      value: serializer.fromJson<int>(json['value']),
      state: serializer.fromJson<String>(json['state']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      lastModifiedMs: serializer.fromJson<int>(json['lastModifiedMs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'username': serializer.toJson<String>(username),
      'role': serializer.toJson<String>(role),
      'boardId': serializer.toJson<int>(boardId),
      'scoreName': serializer.toJson<String>(scoreName),
      'value': serializer.toJson<int>(value),
      'state': serializer.toJson<String>(state),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'lastModifiedMs': serializer.toJson<int>(lastModifiedMs),
    };
  }

  CachedScore copyWith({
    int? id,
    String? userId,
    String? username,
    String? role,
    int? boardId,
    String? scoreName,
    int? value,
    String? state,
    int? createdAtMs,
    int? lastModifiedMs,
  }) => CachedScore(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    username: username ?? this.username,
    role: role ?? this.role,
    boardId: boardId ?? this.boardId,
    scoreName: scoreName ?? this.scoreName,
    value: value ?? this.value,
    state: state ?? this.state,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    lastModifiedMs: lastModifiedMs ?? this.lastModifiedMs,
  );
  CachedScore copyWithCompanion(CachedScoresCompanion data) {
    return CachedScore(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      username: data.username.present ? data.username.value : this.username,
      role: data.role.present ? data.role.value : this.role,
      boardId: data.boardId.present ? data.boardId.value : this.boardId,
      scoreName: data.scoreName.present ? data.scoreName.value : this.scoreName,
      value: data.value.present ? data.value.value : this.value,
      state: data.state.present ? data.state.value : this.state,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      lastModifiedMs: data.lastModifiedMs.present
          ? data.lastModifiedMs.value
          : this.lastModifiedMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedScore(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('boardId: $boardId, ')
          ..write('scoreName: $scoreName, ')
          ..write('value: $value, ')
          ..write('state: $state, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('lastModifiedMs: $lastModifiedMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    username,
    role,
    boardId,
    scoreName,
    value,
    state,
    createdAtMs,
    lastModifiedMs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedScore &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.username == this.username &&
          other.role == this.role &&
          other.boardId == this.boardId &&
          other.scoreName == this.scoreName &&
          other.value == this.value &&
          other.state == this.state &&
          other.createdAtMs == this.createdAtMs &&
          other.lastModifiedMs == this.lastModifiedMs);
}

class CachedScoresCompanion extends UpdateCompanion<CachedScore> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> username;
  final Value<String> role;
  final Value<int> boardId;
  final Value<String> scoreName;
  final Value<int> value;
  final Value<String> state;
  final Value<int> createdAtMs;
  final Value<int> lastModifiedMs;
  const CachedScoresCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.username = const Value.absent(),
    this.role = const Value.absent(),
    this.boardId = const Value.absent(),
    this.scoreName = const Value.absent(),
    this.value = const Value.absent(),
    this.state = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.lastModifiedMs = const Value.absent(),
  });
  CachedScoresCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String username,
    this.role = const Value.absent(),
    required int boardId,
    required String scoreName,
    required int value,
    required String state,
    required int createdAtMs,
    required int lastModifiedMs,
  }) : userId = Value(userId),
       username = Value(username),
       boardId = Value(boardId),
       scoreName = Value(scoreName),
       value = Value(value),
       state = Value(state),
       createdAtMs = Value(createdAtMs),
       lastModifiedMs = Value(lastModifiedMs);
  static Insertable<CachedScore> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? username,
    Expression<String>? role,
    Expression<int>? boardId,
    Expression<String>? scoreName,
    Expression<int>? value,
    Expression<String>? state,
    Expression<int>? createdAtMs,
    Expression<int>? lastModifiedMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (username != null) 'username': username,
      if (role != null) 'role': role,
      if (boardId != null) 'board_id': boardId,
      if (scoreName != null) 'score_name': scoreName,
      if (value != null) 'value': value,
      if (state != null) 'state': state,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (lastModifiedMs != null) 'last_modified_ms': lastModifiedMs,
    });
  }

  CachedScoresCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? username,
    Value<String>? role,
    Value<int>? boardId,
    Value<String>? scoreName,
    Value<int>? value,
    Value<String>? state,
    Value<int>? createdAtMs,
    Value<int>? lastModifiedMs,
  }) {
    return CachedScoresCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      username: username ?? this.username,
      role: role ?? this.role,
      boardId: boardId ?? this.boardId,
      scoreName: scoreName ?? this.scoreName,
      value: value ?? this.value,
      state: state ?? this.state,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      lastModifiedMs: lastModifiedMs ?? this.lastModifiedMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (boardId.present) {
      map['board_id'] = Variable<int>(boardId.value);
    }
    if (scoreName.present) {
      map['score_name'] = Variable<String>(scoreName.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (lastModifiedMs.present) {
      map['last_modified_ms'] = Variable<int>(lastModifiedMs.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedScoresCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('username: $username, ')
          ..write('role: $role, ')
          ..write('boardId: $boardId, ')
          ..write('scoreName: $scoreName, ')
          ..write('value: $value, ')
          ..write('state: $state, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('lastModifiedMs: $lastModifiedMs')
          ..write(')'))
        .toString();
  }
}

class $CachedMetaTable extends CachedMeta
    with TableInfo<$CachedMetaTable, CachedMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMetaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMetaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMetaData(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $CachedMetaTable createAlias(String alias) {
    return $CachedMetaTable(attachedDatabase, alias);
  }
}

class CachedMetaData extends DataClass implements Insertable<CachedMetaData> {
  final String key;
  final String value;
  const CachedMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  CachedMetaCompanion toCompanion(bool nullToAbsent) {
    return CachedMetaCompanion(key: Value(key), value: Value(value));
  }

  factory CachedMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMetaData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  CachedMetaData copyWith({String? key, String? value}) =>
      CachedMetaData(key: key ?? this.key, value: value ?? this.value);
  CachedMetaData copyWithCompanion(CachedMetaCompanion data) {
    return CachedMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMetaData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class CachedMetaCompanion extends UpdateCompanion<CachedMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const CachedMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<CachedMetaData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return CachedMetaCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedOperationsTable extends CachedOperations
    with TableInfo<$CachedOperationsTable, CachedOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta(
    'idempotencyKey',
  );
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scoreIdMeta = const VerificationMeta(
    'scoreId',
  );
  @override
  late final GeneratedColumn<int> scoreId = GeneratedColumn<int>(
    'score_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMsMeta = const VerificationMeta(
    'createdAtMs',
  );
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
    'created_at_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncStateMeta = const VerificationMeta(
    'syncState',
  );
  @override
  late final GeneratedColumn<String> syncState = GeneratedColumn<String>(
    'sync_state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    idempotencyKey,
    userId,
    type,
    scoreId,
    value,
    createdAtMs,
    syncState,
    lastError,
    gameId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(
          data['idempotency_key']!,
          _idempotencyKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('score_id')) {
      context.handle(
        _scoreIdMeta,
        scoreId.isAcceptableOrUnknown(data['score_id']!, _scoreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scoreIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
        _createdAtMsMeta,
        createdAtMs.isAcceptableOrUnknown(
          data['created_at_ms']!,
          _createdAtMsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('sync_state')) {
      context.handle(
        _syncStateMeta,
        syncState.isAcceptableOrUnknown(data['sync_state']!, _syncStateMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => const {};
  @override
  CachedOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedOperation(
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      scoreId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score_id'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      ),
      createdAtMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_ms'],
      )!,
      syncState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_state'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      ),
    );
  }

  @override
  $CachedOperationsTable createAlias(String alias) {
    return $CachedOperationsTable(attachedDatabase, alias);
  }
}

class CachedOperation extends DataClass implements Insertable<CachedOperation> {
  final String idempotencyKey;
  final String userId;
  final String type;
  final int scoreId;
  final int? value;
  final int createdAtMs;
  final String syncState;
  final String? lastError;

  /// Game of a queued submission; the score row itself does not exist
  /// server-side until the operation is synchronized.
  final int? gameId;
  const CachedOperation({
    required this.idempotencyKey,
    required this.userId,
    required this.type,
    required this.scoreId,
    this.value,
    required this.createdAtMs,
    required this.syncState,
    this.lastError,
    this.gameId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['user_id'] = Variable<String>(userId);
    map['type'] = Variable<String>(type);
    map['score_id'] = Variable<int>(scoreId);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<int>(value);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['sync_state'] = Variable<String>(syncState);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || gameId != null) {
      map['game_id'] = Variable<int>(gameId);
    }
    return map;
  }

  CachedOperationsCompanion toCompanion(bool nullToAbsent) {
    return CachedOperationsCompanion(
      idempotencyKey: Value(idempotencyKey),
      userId: Value(userId),
      type: Value(type),
      scoreId: Value(scoreId),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      createdAtMs: Value(createdAtMs),
      syncState: Value(syncState),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      gameId: gameId == null && nullToAbsent
          ? const Value.absent()
          : Value(gameId),
    );
  }

  factory CachedOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedOperation(
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      userId: serializer.fromJson<String>(json['userId']),
      type: serializer.fromJson<String>(json['type']),
      scoreId: serializer.fromJson<int>(json['scoreId']),
      value: serializer.fromJson<int?>(json['value']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      syncState: serializer.fromJson<String>(json['syncState']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      gameId: serializer.fromJson<int?>(json['gameId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'userId': serializer.toJson<String>(userId),
      'type': serializer.toJson<String>(type),
      'scoreId': serializer.toJson<int>(scoreId),
      'value': serializer.toJson<int?>(value),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'syncState': serializer.toJson<String>(syncState),
      'lastError': serializer.toJson<String?>(lastError),
      'gameId': serializer.toJson<int?>(gameId),
    };
  }

  CachedOperation copyWith({
    String? idempotencyKey,
    String? userId,
    String? type,
    int? scoreId,
    Value<int?> value = const Value.absent(),
    int? createdAtMs,
    String? syncState,
    Value<String?> lastError = const Value.absent(),
    Value<int?> gameId = const Value.absent(),
  }) => CachedOperation(
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    userId: userId ?? this.userId,
    type: type ?? this.type,
    scoreId: scoreId ?? this.scoreId,
    value: value.present ? value.value : this.value,
    createdAtMs: createdAtMs ?? this.createdAtMs,
    syncState: syncState ?? this.syncState,
    lastError: lastError.present ? lastError.value : this.lastError,
    gameId: gameId.present ? gameId.value : this.gameId,
  );
  CachedOperation copyWithCompanion(CachedOperationsCompanion data) {
    return CachedOperation(
      idempotencyKey: data.idempotencyKey.present
          ? data.idempotencyKey.value
          : this.idempotencyKey,
      userId: data.userId.present ? data.userId.value : this.userId,
      type: data.type.present ? data.type.value : this.type,
      scoreId: data.scoreId.present ? data.scoreId.value : this.scoreId,
      value: data.value.present ? data.value.value : this.value,
      createdAtMs: data.createdAtMs.present
          ? data.createdAtMs.value
          : this.createdAtMs,
      syncState: data.syncState.present ? data.syncState.value : this.syncState,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedOperation(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('type: $type, ')
          ..write('scoreId: $scoreId, ')
          ..write('value: $value, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('lastError: $lastError, ')
          ..write('gameId: $gameId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    idempotencyKey,
    userId,
    type,
    scoreId,
    value,
    createdAtMs,
    syncState,
    lastError,
    gameId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedOperation &&
          other.idempotencyKey == this.idempotencyKey &&
          other.userId == this.userId &&
          other.type == this.type &&
          other.scoreId == this.scoreId &&
          other.value == this.value &&
          other.createdAtMs == this.createdAtMs &&
          other.syncState == this.syncState &&
          other.lastError == this.lastError &&
          other.gameId == this.gameId);
}

class CachedOperationsCompanion extends UpdateCompanion<CachedOperation> {
  final Value<String> idempotencyKey;
  final Value<String> userId;
  final Value<String> type;
  final Value<int> scoreId;
  final Value<int?> value;
  final Value<int> createdAtMs;
  final Value<String> syncState;
  final Value<String?> lastError;
  final Value<int?> gameId;
  final Value<int> rowid;
  const CachedOperationsCompanion({
    this.idempotencyKey = const Value.absent(),
    this.userId = const Value.absent(),
    this.type = const Value.absent(),
    this.scoreId = const Value.absent(),
    this.value = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.syncState = const Value.absent(),
    this.lastError = const Value.absent(),
    this.gameId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedOperationsCompanion.insert({
    required String idempotencyKey,
    required String userId,
    required String type,
    required int scoreId,
    this.value = const Value.absent(),
    required int createdAtMs,
    this.syncState = const Value.absent(),
    this.lastError = const Value.absent(),
    this.gameId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       userId = Value(userId),
       type = Value(type),
       scoreId = Value(scoreId),
       createdAtMs = Value(createdAtMs);
  static Insertable<CachedOperation> custom({
    Expression<String>? idempotencyKey,
    Expression<String>? userId,
    Expression<String>? type,
    Expression<int>? scoreId,
    Expression<int>? value,
    Expression<int>? createdAtMs,
    Expression<String>? syncState,
    Expression<String>? lastError,
    Expression<int>? gameId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (userId != null) 'user_id': userId,
      if (type != null) 'type': type,
      if (scoreId != null) 'score_id': scoreId,
      if (value != null) 'value': value,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (syncState != null) 'sync_state': syncState,
      if (lastError != null) 'last_error': lastError,
      if (gameId != null) 'game_id': gameId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedOperationsCompanion copyWith({
    Value<String>? idempotencyKey,
    Value<String>? userId,
    Value<String>? type,
    Value<int>? scoreId,
    Value<int?>? value,
    Value<int>? createdAtMs,
    Value<String>? syncState,
    Value<String?>? lastError,
    Value<int?>? gameId,
    Value<int>? rowid,
  }) {
    return CachedOperationsCompanion(
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      scoreId: scoreId ?? this.scoreId,
      value: value ?? this.value,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      syncState: syncState ?? this.syncState,
      lastError: lastError ?? this.lastError,
      gameId: gameId ?? this.gameId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (scoreId.present) {
      map['score_id'] = Variable<int>(scoreId.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (syncState.present) {
      map['sync_state'] = Variable<String>(syncState.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedOperationsCompanion(')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('userId: $userId, ')
          ..write('type: $type, ')
          ..write('scoreId: $scoreId, ')
          ..write('value: $value, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('syncState: $syncState, ')
          ..write('lastError: $lastError, ')
          ..write('gameId: $gameId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedGamesTable cachedGames = $CachedGamesTable(this);
  late final $CachedBoardsTable cachedBoards = $CachedBoardsTable(this);
  late final $CachedScoresTable cachedScores = $CachedScoresTable(this);
  late final $CachedMetaTable cachedMeta = $CachedMetaTable(this);
  late final $CachedOperationsTable cachedOperations = $CachedOperationsTable(
    this,
  );
  late final Index idxMetaKey = Index(
    'idx_meta_key',
    'CREATE UNIQUE INDEX idx_meta_key ON cached_meta ("key")',
  );
  late final Index idxOperationsIdempotencyKey = Index(
    'idx_operations_idempotency_key',
    'CREATE UNIQUE INDEX idx_operations_idempotency_key ON cached_operations (idempotency_key)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedGames,
    cachedBoards,
    cachedScores,
    cachedMeta,
    cachedOperations,
    idxMetaKey,
    idxOperationsIdempotencyKey,
  ];
}

typedef $$CachedGamesTableCreateCompanionBuilder =
    CachedGamesCompanion Function({
      Value<int> id,
      required String name,
      required String genre,
      required int releaseDateMs,
    });
typedef $$CachedGamesTableUpdateCompanionBuilder =
    CachedGamesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> genre,
      Value<int> releaseDateMs,
    });

final class $$CachedGamesTableReferences
    extends BaseReferences<_$AppDatabase, $CachedGamesTable, CachedGame> {
  $$CachedGamesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CachedBoardsTable, List<CachedBoard>>
  _cachedBoardsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedBoards,
    aliasName: 'cached_games__id__cached_boards__game_id',
  );

  $$CachedBoardsTableProcessedTableManager get cachedBoardsRefs {
    final manager = $$CachedBoardsTableTableManager(
      $_db,
      $_db.cachedBoards,
    ).filter((f) => f.gameId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cachedBoardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CachedGamesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedGamesTable> {
  $$CachedGamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releaseDateMs => $composableBuilder(
    column: $table.releaseDateMs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cachedBoardsRefs(
    Expression<bool> Function($$CachedBoardsTableFilterComposer f) f,
  ) {
    final $$CachedBoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedBoards,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBoardsTableFilterComposer(
            $db: $db,
            $table: $db.cachedBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedGamesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedGamesTable> {
  $$CachedGamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genre => $composableBuilder(
    column: $table.genre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releaseDateMs => $composableBuilder(
    column: $table.releaseDateMs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedGamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedGamesTable> {
  $$CachedGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<int> get releaseDateMs => $composableBuilder(
    column: $table.releaseDateMs,
    builder: (column) => column,
  );

  Expression<T> cachedBoardsRefs<T extends Object>(
    Expression<T> Function($$CachedBoardsTableAnnotationComposer a) f,
  ) {
    final $$CachedBoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedBoards,
      getReferencedColumn: (t) => t.gameId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedGamesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedGamesTable,
          CachedGame,
          $$CachedGamesTableFilterComposer,
          $$CachedGamesTableOrderingComposer,
          $$CachedGamesTableAnnotationComposer,
          $$CachedGamesTableCreateCompanionBuilder,
          $$CachedGamesTableUpdateCompanionBuilder,
          (CachedGame, $$CachedGamesTableReferences),
          CachedGame,
          PrefetchHooks Function({bool cachedBoardsRefs})
        > {
  $$CachedGamesTableTableManager(_$AppDatabase db, $CachedGamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> genre = const Value.absent(),
                Value<int> releaseDateMs = const Value.absent(),
              }) => CachedGamesCompanion(
                id: id,
                name: name,
                genre: genre,
                releaseDateMs: releaseDateMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String genre,
                required int releaseDateMs,
              }) => CachedGamesCompanion.insert(
                id: id,
                name: name,
                genre: genre,
                releaseDateMs: releaseDateMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedGamesTable, CachedGame>(table),
                  $$CachedGamesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cachedBoardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cachedBoardsRefs) db.cachedBoards],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cachedBoardsRefs)
                    await $_getPrefetchedDataByColumns<
                      CachedGame,
                      $CachedGamesTable,
                      CachedBoard,
                      $CachedBoardsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CachedGamesTableReferences
                          ._cachedBoardsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CachedGamesTableReferences(
                            db,
                            table,
                            p0,
                          ).cachedBoardsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'game_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CachedGamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedGamesTable,
      CachedGame,
      $$CachedGamesTableFilterComposer,
      $$CachedGamesTableOrderingComposer,
      $$CachedGamesTableAnnotationComposer,
      $$CachedGamesTableCreateCompanionBuilder,
      $$CachedGamesTableUpdateCompanionBuilder,
      (CachedGame, $$CachedGamesTableReferences),
      CachedGame,
      PrefetchHooks Function({bool cachedBoardsRefs})
    >;
typedef $$CachedBoardsTableCreateCompanionBuilder =
    CachedBoardsCompanion Function({
      Value<int> id,
      required int gameId,
      required int maxScore,
      required int capacity,
      required String gameName,
      required String gameGenre,
      required int gameReleaseDateMs,
    });
typedef $$CachedBoardsTableUpdateCompanionBuilder =
    CachedBoardsCompanion Function({
      Value<int> id,
      Value<int> gameId,
      Value<int> maxScore,
      Value<int> capacity,
      Value<String> gameName,
      Value<String> gameGenre,
      Value<int> gameReleaseDateMs,
    });

final class $$CachedBoardsTableReferences
    extends BaseReferences<_$AppDatabase, $CachedBoardsTable, CachedBoard> {
  $$CachedBoardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedGamesTable _gameIdTable(_$AppDatabase db) =>
      db.cachedGames.createAlias('cached_boards__game_id__cached_games__id');

  $$CachedGamesTableProcessedTableManager get gameId {
    final $_column = $_itemColumn<int>('game_id')!;

    final manager = $$CachedGamesTableTableManager(
      $_db,
      $_db.cachedGames,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_gameIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CachedScoresTable, List<CachedScore>>
  _cachedScoresRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cachedScores,
    aliasName: 'cached_boards__id__cached_scores__board_id',
  );

  $$CachedScoresTableProcessedTableManager get cachedScoresRefs {
    final manager = $$CachedScoresTableTableManager(
      $_db,
      $_db.cachedScores,
    ).filter((f) => f.boardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cachedScoresRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CachedBoardsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedBoardsTable> {
  $$CachedBoardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameName => $composableBuilder(
    column: $table.gameName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gameGenre => $composableBuilder(
    column: $table.gameGenre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameReleaseDateMs => $composableBuilder(
    column: $table.gameReleaseDateMs,
    builder: (column) => ColumnFilters(column),
  );

  $$CachedGamesTableFilterComposer get gameId {
    final $$CachedGamesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.cachedGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedGamesTableFilterComposer(
            $db: $db,
            $table: $db.cachedGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cachedScoresRefs(
    Expression<bool> Function($$CachedScoresTableFilterComposer f) f,
  ) {
    final $$CachedScoresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedScores,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedScoresTableFilterComposer(
            $db: $db,
            $table: $db.cachedScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedBoardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedBoardsTable> {
  $$CachedBoardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxScore => $composableBuilder(
    column: $table.maxScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capacity => $composableBuilder(
    column: $table.capacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameName => $composableBuilder(
    column: $table.gameName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gameGenre => $composableBuilder(
    column: $table.gameGenre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameReleaseDateMs => $composableBuilder(
    column: $table.gameReleaseDateMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$CachedGamesTableOrderingComposer get gameId {
    final $$CachedGamesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.cachedGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedGamesTableOrderingComposer(
            $db: $db,
            $table: $db.cachedGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedBoardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedBoardsTable> {
  $$CachedBoardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get maxScore =>
      $composableBuilder(column: $table.maxScore, builder: (column) => column);

  GeneratedColumn<int> get capacity =>
      $composableBuilder(column: $table.capacity, builder: (column) => column);

  GeneratedColumn<String> get gameName =>
      $composableBuilder(column: $table.gameName, builder: (column) => column);

  GeneratedColumn<String> get gameGenre =>
      $composableBuilder(column: $table.gameGenre, builder: (column) => column);

  GeneratedColumn<int> get gameReleaseDateMs => $composableBuilder(
    column: $table.gameReleaseDateMs,
    builder: (column) => column,
  );

  $$CachedGamesTableAnnotationComposer get gameId {
    final $$CachedGamesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.gameId,
      referencedTable: $db.cachedGames,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedGamesTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedGames,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cachedScoresRefs<T extends Object>(
    Expression<T> Function($$CachedScoresTableAnnotationComposer a) f,
  ) {
    final $$CachedScoresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cachedScores,
      getReferencedColumn: (t) => t.boardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedScoresTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedScores,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CachedBoardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedBoardsTable,
          CachedBoard,
          $$CachedBoardsTableFilterComposer,
          $$CachedBoardsTableOrderingComposer,
          $$CachedBoardsTableAnnotationComposer,
          $$CachedBoardsTableCreateCompanionBuilder,
          $$CachedBoardsTableUpdateCompanionBuilder,
          (CachedBoard, $$CachedBoardsTableReferences),
          CachedBoard,
          PrefetchHooks Function({bool gameId, bool cachedScoresRefs})
        > {
  $$CachedBoardsTableTableManager(_$AppDatabase db, $CachedBoardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedBoardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedBoardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedBoardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> gameId = const Value.absent(),
                Value<int> maxScore = const Value.absent(),
                Value<int> capacity = const Value.absent(),
                Value<String> gameName = const Value.absent(),
                Value<String> gameGenre = const Value.absent(),
                Value<int> gameReleaseDateMs = const Value.absent(),
              }) => CachedBoardsCompanion(
                id: id,
                gameId: gameId,
                maxScore: maxScore,
                capacity: capacity,
                gameName: gameName,
                gameGenre: gameGenre,
                gameReleaseDateMs: gameReleaseDateMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int gameId,
                required int maxScore,
                required int capacity,
                required String gameName,
                required String gameGenre,
                required int gameReleaseDateMs,
              }) => CachedBoardsCompanion.insert(
                id: id,
                gameId: gameId,
                maxScore: maxScore,
                capacity: capacity,
                gameName: gameName,
                gameGenre: gameGenre,
                gameReleaseDateMs: gameReleaseDateMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedBoardsTable, CachedBoard>(table),
                  $$CachedBoardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({gameId = false, cachedScoresRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cachedScoresRefs) db.cachedScores],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (gameId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.gameId,
                        referencedTable: $$CachedBoardsTableReferences
                            ._gameIdTable(db),
                        referencedColumn: $$CachedBoardsTableReferences
                            ._gameIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cachedScoresRefs)
                    await $_getPrefetchedDataByColumns<
                      CachedBoard,
                      $CachedBoardsTable,
                      CachedScore,
                      $CachedScoresTable
                    >(
                      currentTable: table,
                      referencedTable: $$CachedBoardsTableReferences
                          ._cachedScoresRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CachedBoardsTableReferences(
                            db,
                            table,
                            p0,
                          ).cachedScoresRefs,
                      currentColumn: 'id',
                      referencedColumn: 'board_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CachedBoardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedBoardsTable,
      CachedBoard,
      $$CachedBoardsTableFilterComposer,
      $$CachedBoardsTableOrderingComposer,
      $$CachedBoardsTableAnnotationComposer,
      $$CachedBoardsTableCreateCompanionBuilder,
      $$CachedBoardsTableUpdateCompanionBuilder,
      (CachedBoard, $$CachedBoardsTableReferences),
      CachedBoard,
      PrefetchHooks Function({bool gameId, bool cachedScoresRefs})
    >;
typedef $$CachedScoresTableCreateCompanionBuilder =
    CachedScoresCompanion Function({
      Value<int> id,
      required String userId,
      required String username,
      Value<String> role,
      required int boardId,
      required String scoreName,
      required int value,
      required String state,
      required int createdAtMs,
      required int lastModifiedMs,
    });
typedef $$CachedScoresTableUpdateCompanionBuilder =
    CachedScoresCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> username,
      Value<String> role,
      Value<int> boardId,
      Value<String> scoreName,
      Value<int> value,
      Value<String> state,
      Value<int> createdAtMs,
      Value<int> lastModifiedMs,
    });

final class $$CachedScoresTableReferences
    extends BaseReferences<_$AppDatabase, $CachedScoresTable, CachedScore> {
  $$CachedScoresTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CachedBoardsTable _boardIdTable(_$AppDatabase db) =>
      db.cachedBoards.createAlias('cached_scores__board_id__cached_boards__id');

  $$CachedBoardsTableProcessedTableManager get boardId {
    final $_column = $_itemColumn<int>('board_id')!;

    final manager = $$CachedBoardsTableTableManager(
      $_db,
      $_db.cachedBoards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_boardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CachedScoresTableFilterComposer
    extends Composer<_$AppDatabase, $CachedScoresTable> {
  $$CachedScoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scoreName => $composableBuilder(
    column: $table.scoreName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastModifiedMs => $composableBuilder(
    column: $table.lastModifiedMs,
    builder: (column) => ColumnFilters(column),
  );

  $$CachedBoardsTableFilterComposer get boardId {
    final $$CachedBoardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.cachedBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBoardsTableFilterComposer(
            $db: $db,
            $table: $db.cachedBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedScoresTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedScoresTable> {
  $$CachedScoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scoreName => $composableBuilder(
    column: $table.scoreName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastModifiedMs => $composableBuilder(
    column: $table.lastModifiedMs,
    builder: (column) => ColumnOrderings(column),
  );

  $$CachedBoardsTableOrderingComposer get boardId {
    final $$CachedBoardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.cachedBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBoardsTableOrderingComposer(
            $db: $db,
            $table: $db.cachedBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedScoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedScoresTable> {
  $$CachedScoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get scoreName =>
      $composableBuilder(column: $table.scoreName, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastModifiedMs => $composableBuilder(
    column: $table.lastModifiedMs,
    builder: (column) => column,
  );

  $$CachedBoardsTableAnnotationComposer get boardId {
    final $$CachedBoardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.boardId,
      referencedTable: $db.cachedBoards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CachedBoardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cachedBoards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CachedScoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedScoresTable,
          CachedScore,
          $$CachedScoresTableFilterComposer,
          $$CachedScoresTableOrderingComposer,
          $$CachedScoresTableAnnotationComposer,
          $$CachedScoresTableCreateCompanionBuilder,
          $$CachedScoresTableUpdateCompanionBuilder,
          (CachedScore, $$CachedScoresTableReferences),
          CachedScore,
          PrefetchHooks Function({bool boardId})
        > {
  $$CachedScoresTableTableManager(_$AppDatabase db, $CachedScoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedScoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedScoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedScoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> role = const Value.absent(),
                Value<int> boardId = const Value.absent(),
                Value<String> scoreName = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<int> lastModifiedMs = const Value.absent(),
              }) => CachedScoresCompanion(
                id: id,
                userId: userId,
                username: username,
                role: role,
                boardId: boardId,
                scoreName: scoreName,
                value: value,
                state: state,
                createdAtMs: createdAtMs,
                lastModifiedMs: lastModifiedMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String username,
                Value<String> role = const Value.absent(),
                required int boardId,
                required String scoreName,
                required int value,
                required String state,
                required int createdAtMs,
                required int lastModifiedMs,
              }) => CachedScoresCompanion.insert(
                id: id,
                userId: userId,
                username: username,
                role: role,
                boardId: boardId,
                scoreName: scoreName,
                value: value,
                state: state,
                createdAtMs: createdAtMs,
                lastModifiedMs: lastModifiedMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedScoresTable, CachedScore>(table),
                  $$CachedScoresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({boardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (boardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.boardId,
                        referencedTable: $$CachedScoresTableReferences
                            ._boardIdTable(db),
                        referencedColumn: $$CachedScoresTableReferences
                            ._boardIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CachedScoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedScoresTable,
      CachedScore,
      $$CachedScoresTableFilterComposer,
      $$CachedScoresTableOrderingComposer,
      $$CachedScoresTableAnnotationComposer,
      $$CachedScoresTableCreateCompanionBuilder,
      $$CachedScoresTableUpdateCompanionBuilder,
      (CachedScore, $$CachedScoresTableReferences),
      CachedScore,
      PrefetchHooks Function({bool boardId})
    >;
typedef $$CachedMetaTableCreateCompanionBuilder = CachedMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$CachedMetaTableUpdateCompanionBuilder = CachedMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$CachedMetaTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMetaTable> {
  $$CachedMetaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMetaTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMetaTable> {
  $$CachedMetaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMetaTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMetaTable> {
  $$CachedMetaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$CachedMetaTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMetaTable,
          CachedMetaData,
          $$CachedMetaTableFilterComposer,
          $$CachedMetaTableOrderingComposer,
          $$CachedMetaTableAnnotationComposer,
          $$CachedMetaTableCreateCompanionBuilder,
          $$CachedMetaTableUpdateCompanionBuilder,
          (
            CachedMetaData,
            BaseReferences<_$AppDatabase, $CachedMetaTable, CachedMetaData>,
          ),
          CachedMetaData,
          PrefetchHooks Function()
        > {
  $$CachedMetaTableTableManager(_$AppDatabase db, $CachedMetaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMetaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMetaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMetaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CachedMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => CachedMetaCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMetaTable, CachedMetaData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMetaTable,
                    CachedMetaData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMetaTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMetaTable,
      CachedMetaData,
      $$CachedMetaTableFilterComposer,
      $$CachedMetaTableOrderingComposer,
      $$CachedMetaTableAnnotationComposer,
      $$CachedMetaTableCreateCompanionBuilder,
      $$CachedMetaTableUpdateCompanionBuilder,
      (
        CachedMetaData,
        BaseReferences<_$AppDatabase, $CachedMetaTable, CachedMetaData>,
      ),
      CachedMetaData,
      PrefetchHooks Function()
    >;
typedef $$CachedOperationsTableCreateCompanionBuilder =
    CachedOperationsCompanion Function({
      required String idempotencyKey,
      required String userId,
      required String type,
      required int scoreId,
      Value<int?> value,
      required int createdAtMs,
      Value<String> syncState,
      Value<String?> lastError,
      Value<int?> gameId,
      Value<int> rowid,
    });
typedef $$CachedOperationsTableUpdateCompanionBuilder =
    CachedOperationsCompanion Function({
      Value<String> idempotencyKey,
      Value<String> userId,
      Value<String> type,
      Value<int> scoreId,
      Value<int?> value,
      Value<int> createdAtMs,
      Value<String> syncState,
      Value<String?> lastError,
      Value<int?> gameId,
      Value<int> rowid,
    });

class $$CachedOperationsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedOperationsTable> {
  $$CachedOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scoreId => $composableBuilder(
    column: $table.scoreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedOperationsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedOperationsTable> {
  $$CachedOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scoreId => $composableBuilder(
    column: $table.scoreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncState => $composableBuilder(
    column: $table.syncState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedOperationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedOperationsTable> {
  $$CachedOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get idempotencyKey => $composableBuilder(
    column: $table.idempotencyKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get scoreId =>
      $composableBuilder(column: $table.scoreId, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
    column: $table.createdAtMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncState =>
      $composableBuilder(column: $table.syncState, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);
}

class $$CachedOperationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedOperationsTable,
          CachedOperation,
          $$CachedOperationsTableFilterComposer,
          $$CachedOperationsTableOrderingComposer,
          $$CachedOperationsTableAnnotationComposer,
          $$CachedOperationsTableCreateCompanionBuilder,
          $$CachedOperationsTableUpdateCompanionBuilder,
          (
            CachedOperation,
            BaseReferences<
              _$AppDatabase,
              $CachedOperationsTable,
              CachedOperation
            >,
          ),
          CachedOperation,
          PrefetchHooks Function()
        > {
  $$CachedOperationsTableTableManager(
    _$AppDatabase db,
    $CachedOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> scoreId = const Value.absent(),
                Value<int?> value = const Value.absent(),
                Value<int> createdAtMs = const Value.absent(),
                Value<String> syncState = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> gameId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedOperationsCompanion(
                idempotencyKey: idempotencyKey,
                userId: userId,
                type: type,
                scoreId: scoreId,
                value: value,
                createdAtMs: createdAtMs,
                syncState: syncState,
                lastError: lastError,
                gameId: gameId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String idempotencyKey,
                required String userId,
                required String type,
                required int scoreId,
                Value<int?> value = const Value.absent(),
                required int createdAtMs,
                Value<String> syncState = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> gameId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedOperationsCompanion.insert(
                idempotencyKey: idempotencyKey,
                userId: userId,
                type: type,
                scoreId: scoreId,
                value: value,
                createdAtMs: createdAtMs,
                syncState: syncState,
                lastError: lastError,
                gameId: gameId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedOperationsTable, CachedOperation>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedOperationsTable,
                    CachedOperation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedOperationsTable,
      CachedOperation,
      $$CachedOperationsTableFilterComposer,
      $$CachedOperationsTableOrderingComposer,
      $$CachedOperationsTableAnnotationComposer,
      $$CachedOperationsTableCreateCompanionBuilder,
      $$CachedOperationsTableUpdateCompanionBuilder,
      (
        CachedOperation,
        BaseReferences<_$AppDatabase, $CachedOperationsTable, CachedOperation>,
      ),
      CachedOperation,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedGamesTableTableManager get cachedGames =>
      $$CachedGamesTableTableManager(_db, _db.cachedGames);
  $$CachedBoardsTableTableManager get cachedBoards =>
      $$CachedBoardsTableTableManager(_db, _db.cachedBoards);
  $$CachedScoresTableTableManager get cachedScores =>
      $$CachedScoresTableTableManager(_db, _db.cachedScores);
  $$CachedMetaTableTableManager get cachedMeta =>
      $$CachedMetaTableTableManager(_db, _db.cachedMeta);
  $$CachedOperationsTableTableManager get cachedOperations =>
      $$CachedOperationsTableTableManager(_db, _db.cachedOperations);
}
