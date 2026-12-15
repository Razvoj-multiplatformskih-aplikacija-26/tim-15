import 'package:domain/domain.dart';
import 'package:scoreboard_api/scoreboard_api.dart';
import 'package:scoreboard_api_client/scoreboard_api_client.dart';

import 'offline_repository.dart';

/// [OnlineScoreboardOperations] backed directly by the HTTP API client.
class ApiClientOperations implements OnlineScoreboardOperations {
  ApiClientOperations(this._client);

  final ScoreboardApiClient _client;

  @override
  Future<List<Game>> fetchGames() =>
      _client.games().then((games) => games.map(toDomainGame).toList());

  @override
  Future<Board> fetchBoard(int gameId) async =>
      toDomainBoard(await _client.board(gameId));

  @override
  Future<List<Score>> fetchLeaderboard(int gameId) => _client
      .leaderboard(gameId)
      .then((scores) => scores.map(toDomainScore).toList());

  @override
  Future<List<Score>> fetchMyScores() =>
      _client.myScores().then((scores) => scores.map(toDomainScore).toList());

  @override
  Future<Score> submitScore(int gameId, int value,
          {String? idempotencyKey}) async =>
      toDomainScore(await _client.submitScore(gameId,
          SubmitScoreRequest(value: value),
          idempotencyKey: idempotencyKey));

  @override
  Future<void> withdrawScore(int scoreId, {String? idempotencyKey}) =>
      _client.withdrawScore(scoreId, idempotencyKey: idempotencyKey);

  @override
  Future<void> modifyScore(int scoreId, int value,
          {String? idempotencyKey}) =>
      _client.modifyScore(scoreId, value, idempotencyKey: idempotencyKey);

  @override
  Future<void> health() => _client.health();
}