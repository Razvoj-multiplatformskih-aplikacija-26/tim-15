import 'package:domain/domain.dart';
import 'package:test/test.dart';

class FakeRepository implements Repository {
  FakeRepository({
    this.maxScore = 100,
    this.capacity = 3,
    this.rankedValues = const [95, 90, 80],
    this.submitError,
  });

  final int maxScore;
  final int capacity;
  final List<int> rankedValues;
  DomainException? submitError;

  final submitted = <(int, int)>[];

  Board _board(int gameId) => Board(
        id: gameId,
        maxScore: maxScore,
        capacity: capacity,
        game: Game(
          id: gameId,
          name: 'Tetris',
          genre: 'Puzzle',
          releaseDate: DateTime.utc(1984),
        ),
      );

  Score _score(int value) => Score(
        id: 99,
        name: 'gost',
        createdAt: DateTime.utc(2025),
        lastModified: DateTime.utc(2025),
        score: value,
        board: _board(1),
        user: User(id: '1', username: 'gost', role: Role.guest),
      );

  @override
  Future<List<Game>> fetchGames() async => const [];

  @override
  Future<Game> fetchGame(int id) async => _board(id).game;

  @override
  Future<Board> fetchBoard(int gameId) async => _board(gameId);

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) async => [
        for (final value in rankedValues)
          Score(
            id: value,
            name: 'other',
            createdAt: DateTime.utc(2025),
            lastModified: DateTime.utc(2025),
            score: value,
            board: _board(gameId),
            user: User(id: '2', username: 'other', role: Role.guest),
          ),
      ];

  @override
  Future<Score?> fetchScore(int id) async => null;

  @override
  Future<List<Score>> fetchMyScores() async => const [];

  @override
  Future<List<Score>> fetchAllScores() async => const [];

  @override
  Future<Score> submitScore(int gameId, int value) async {
    submitted.add((gameId, value));
    final error = submitError;
    if (error != null) throw error;
    return _score(value);
  }

  @override
  Future<Score> modifyScore(int scoreId, int value) async =>
      throw UnimplementedError();

  @override
  Future<void> withdrawScore(int id) async {}

  @override
  Future<void> approveScore(int id) async {}

  @override
  Future<void> rejectScore(int id) async {}

  @override
  User get currentUser =>
      const User(id: '1', username: 'gost', role: Role.guest);
}

Future<void> pump([int ticks = 20]) async {
  for (var i = 0; i < ticks; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  test('SubmitScoreBloc loads the board and succeeds on a valid result',
      () async {
    final repository = FakeRepository();
    final bloc = SubmitScoreBloc(repository, gameId: 1)
      ..add(const SubmitScoreLoad());
    final states = <SubmitScoreState>[];
    final subscription = bloc.stream.listen(states.add);
    await pump();
    expect(bloc.state, isA<SubmitScoreLoaded>());

    bloc.add(const SubmitScoreSubmit(96));
    await pump();
    await subscription.cancel();

    expect(states.last, isA<SubmitScoreSuccess>());
    expect(
      (states.last as SubmitScoreSuccess).score.score,
      96,
    );
    expect(repository.submitted, [(1, 96)]);
  });

  test('SubmitScoreBloc rejects out of range values without calling the '
      'server', () async {
    final repository = FakeRepository();
    final bloc = SubmitScoreBloc(repository, gameId: 1)
      ..add(const SubmitScoreLoad());
    await pump();

    bloc.add(const SubmitScoreSubmit(101));
    await pump();

    expect(bloc.state, isA<SubmitScoreError>());
    expect(
      (bloc.state as SubmitScoreError).message,
      'The result cannot be bigger than 100.',
    );
    expect(repository.submitted, isEmpty);
  });

  test('SubmitScoreBloc rejects results that miss the board capacity',
      () async {
    final repository = FakeRepository(rankedValues: const [95, 90, 80]);
    final bloc = SubmitScoreBloc(repository, gameId: 1)
      ..add(const SubmitScoreLoad());
    await pump();

    bloc.add(const SubmitScoreSubmit(10));
    await pump();

    expect(bloc.state, isA<SubmitScoreError>());
    expect(
      (bloc.state as SubmitScoreError).message,
      contains('does not rank in the top 3'),
    );
    expect(repository.submitted, isEmpty);
  });

  test('SubmitScoreBloc surfaces server rejections as errors', () async {
    final repository = FakeRepository(
      submitError: ConflictException('A pending submission already exists.'),
    );
    final bloc = SubmitScoreBloc(repository, gameId: 1)
      ..add(const SubmitScoreLoad());
    await pump();

    bloc.add(const SubmitScoreSubmit(96));
    await pump();

    expect(bloc.state, isA<SubmitScoreError>());
    expect(
      (bloc.state as SubmitScoreError).message,
      'A pending submission already exists.',
    );
    expect(repository.submitted, [(1, 96)]);
  });

  test('SubmitScoreBloc reports load failures', () async {
    final bloc = SubmitScoreBloc(_FailingRepository(), gameId: 1)
      ..add(const SubmitScoreLoad());
    await pump();
    expect(bloc.state, isA<SubmitScoreError>());
  });
}

final class _FailingRepository extends FakeRepository {
  @override
  Future<Board> fetchBoard(int gameId) async =>
      throw NetworkException('offline');
}
