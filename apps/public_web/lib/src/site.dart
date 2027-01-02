import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:scoreboard_api/scoreboard_api.dart';

final class GameInfo {
  const GameInfo({
    required this.id,
    required this.name,
    required this.genre,
    required this.releaseDate,
  });

  factory GameInfo.fromDto(GameDto dto) => GameInfo(
        id: dto.id,
        name: dto.name,
        genre: dto.genre,
        releaseDate: dto.releaseDate,
      );

  final int id;
  final String name;
  final String genre;
  final DateTime? releaseDate;
}

final class LeaderboardRow {
  const LeaderboardRow({
    required this.rank,
    required this.player,
    required this.value,
  });

  final int rank;
  final String player;
  final int value;
}

final class GameEntry {
  const GameEntry({
    required this.game,
    required this.maxScore,
    required this.capacity,
    required this.leaderboard,
  });

  factory GameEntry.fromApi({
    required GameInfo game,
    required BoardDto board,
    required List<ScoreDto> scores,
  }) =>
      GameEntry(
        game: game,
        maxScore: board.maxScore,
        capacity: board.capacity,
        leaderboard: [
          for (var i = 0; i < scores.length; i++)
            LeaderboardRow(
              rank: i + 1,
              player: scores[i].name,
              value: scores[i].value,
            ),
        ],
      );

  final GameInfo game;
  final int maxScore;
  final int capacity;
  final List<LeaderboardRow> leaderboard;
}

final class SiteData {
  const SiteData({required this.games, required this.unavailable});

  final List<GameEntry> games;

  final bool unavailable;

  GameEntry? gameById(int id) {
    for (final entry in games) {
      if (entry.game.id == id) return entry;
    }
    return null;
  }

  int get approvedCount =>
      games.fold(0, (sum, entry) => sum + entry.leaderboard.length);

  static Future<SiteData> load(SiteApi api) async {
    try {
      final games = await api.games();
      final entries = await Future.wait(games.map((game) async {
        final board = await api.board(game.id);
        final leaderboard = await api.leaderboard(game.id);
        return GameEntry.fromApi(
          game: game,
          board: board,
          scores: leaderboard,
        );
      }));
      return SiteData(games: entries, unavailable: false);
    } on Object {
      return SiteData(games: fallbackGames(), unavailable: true);
    }
  }

  static List<GameEntry> fallbackGames() => const [
        GameEntry(
          game: GameInfo(
            id: 1,
            name: 'Tetris',
            genre: 'Puzzle',
            releaseDate: null,
          ),
          maxScore: 20000,
          capacity: 10,
          leaderboard: [
            LeaderboardRow(rank: 1, player: 'lena', value: 18000),
            LeaderboardRow(rank: 2, player: 'megi', value: 15000),
            LeaderboardRow(rank: 3, player: 'ivana', value: 13000),
          ],
        ),
        GameEntry(
          game: GameInfo(
            id: 2,
            name: 'Minecraft Speedrun',
            genre: 'Sandbox',
            releaseDate: null,
          ),
          maxScore: 10000,
          capacity: 10,
          leaderboard: [
            LeaderboardRow(rank: 1, player: 'gost', value: 400),
            LeaderboardRow(rank: 2, player: 'megi', value: 300),
          ],
        ),
        GameEntry(
          game: GameInfo(
            id: 3,
            name: 'CS2 Aim Trainer',
            genre: 'Shooter',
            releaseDate: null,
          ),
          maxScore: 5,
          capacity: 5,
          leaderboard: [
            LeaderboardRow(rank: 1, player: 'megi', value: 5),
          ],
        ),
        GameEntry(
          game: GameInfo(
            id: 4,
            name: 'Chess',
            genre: 'Strategy',
            releaseDate: null,
          ),
          maxScore: 100,
          capacity: 10,
          leaderboard: [],
        ),
      ];
}

final class SiteApi {
  SiteApi(
    this.baseUrl, {
    http.Client? client,
    this.timeout = const Duration(seconds: 5),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  final Duration timeout;

  Future<List<GameInfo>> games() => _getJson('/api/games').then(
        (decoded) => (decoded as List<dynamic>)
            .map((e) => GameInfo.fromDto(GameDto.fromJson(e as Map<String, dynamic>)))
            .toList(),
      );

  Future<BoardDto> board(int gameId) => _getJson('/api/games/$gameId/board')
      .then((decoded) => BoardDto.fromJson(decoded as Map<String, dynamic>));

  Future<List<ScoreDto>> leaderboard(int gameId) =>
      _getJson('/api/games/$gameId/leaderboard').then(
        (decoded) => (decoded as List<dynamic>)
            .map((e) => ScoreDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Future<Object?> _getJson(String path) async {
    final response =
        await _client.get(Uri.parse(baseUrl).resolve(path)).timeout(timeout);
    if (response.statusCode != 200) {
      throw StateError('The API answered $path with ${response.statusCode}.');
    }
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw StateError('The API answered $path with invalid JSON.');
    }
  }
}
