import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('rule 1: result range', () {
    test('accepts every value within 0..maxScore', () {
      for (var value = 0; value <= 100; value++) {
        expect(validateScoreValue(value: value, maxScore: 100), isNull,
            reason: 'value $value must be accepted');
      }
    });

    test('rejects negative results with a clear message', () {
      expect(
        validateScoreValue(value: -1, maxScore: 100),
        'The result cannot be negative.',
      );
      expect(
        validateScoreValue(value: -20000, maxScore: 20000),
        'The result cannot be negative.',
      );
    });

    test('rejects results above the maximum with a clear message', () {
      expect(
        validateScoreValue(value: 101, maxScore: 100),
        'The result cannot be bigger than 100.',
      );
      expect(
        validateScoreValue(value: 20001, maxScore: 20000),
        'The result cannot be bigger than 20000.',
        reason: 'the message reports the configured maximum',
      );
    });
  });

  group('rule 2: board capacity', () {
    test('a better result than the worst ranked one takes a place', () {
      expect(
        ranksInTopResults(value: 90, rankedValues: [95, 90, 80], capacity: 3),
        isTrue,
      );
    });

    test('an equal result pushes the last place out (ties favor the new '
        'result when strictly better)', () {

      expect(
        ranksInTopResults(value: 80, rankedValues: [95, 90, 80], capacity: 3),
        isFalse,
      );
    });

    test('a worse result never ranks in', () {
      expect(
        ranksInTopResults(value: 10, rankedValues: [95, 90, 80], capacity: 3),
        isFalse,
      );
    });

    test('a board with free places accepts anything', () {
      expect(
        ranksInTopResults(value: 1, rankedValues: [95, 10], capacity: 5),
        isTrue,
      );
    });

    test('the rejection message names the game, the value and the '
        'capacity', () {
      expect(
        leaderboardCapacityMessage(
          gameName: 'Tetris',
          value: 10,
          capacity: 3,
        ),
        'The Tetris leaderboard is full - your result of 10 '
        'does not rank in the top 3.',
      );
    });
  });

  group('rule 3: submission state machine', () {
    test('only pending submissions can be decided', () {
      expect(canDecide(ScoreState.pending), isTrue);
      expect(canDecide(ScoreState.approved), isFalse);
      expect(canDecide(ScoreState.rejected), isFalse);
      expect(canDecide(ScoreState.archived), isFalse);
    });

    test('only pending and approved submissions can be withdrawn', () {
      expect(canWithdraw(ScoreState.pending), isTrue);
      expect(canWithdraw(ScoreState.approved), isTrue);
      expect(canWithdraw(ScoreState.rejected), isFalse);
      expect(canWithdraw(ScoreState.archived), isFalse);
    });

    test('only pending and approved submissions can be modified', () {
      expect(canModify(ScoreState.pending), isTrue);
      expect(canModify(ScoreState.approved), isTrue);
      expect(canModify(ScoreState.rejected), isFalse);
      expect(canModify(ScoreState.archived), isFalse);
    });

    test('withdrawing archives the submission', () {
      final board = Board(
        id: 1,
        maxScore: 100,
        capacity: 3,
        game: Game(
          id: 1,
          name: 'Tetris',
          genre: 'Puzzle',
          releaseDate: DateTime.utc(1984),
        ),
      );
      final score = Score(
        id: 1,
        name: 'gost',
        createdAt: DateTime.utc(2025),
        lastModified: DateTime.utc(2025),
        score: 50,
        board: board,
        user: const User(id: '1', username: 'gost', role: Role.guest),
      );
      expect(score.state, ScoreState.pending);
      board.deleteScore(score);
      expect(score.state, ScoreState.archived);

      expect(canDecide(score.state), isFalse);
      expect(canModify(score.state), isFalse);
    });
  });
}
