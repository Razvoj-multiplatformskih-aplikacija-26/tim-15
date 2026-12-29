abstract final class RoutePatterns {
  static const health = '/api/health';

  static const login = '/api/auth/login';
  static const logout = '/api/auth/logout';
  static const me = '/api/auth/me';
  static const account = '/api/auth/account';

  static const games = '/api/games';
  static const game = '/api/games/:gameId';
  static const board = '/api/games/:gameId/board';
  static const leaderboard = '/api/games/:gameId/leaderboard';

  static const scores = '/api/scores';
  static const myScores = '/api/scores/me';
  static const score = '/api/scores/:scoreId';
  static const submit = '/api/games/:gameId/scores';
  static const withdraw = '/api/scores/:scoreId/withdraw';
  static const modify = '/api/scores/:scoreId/modify';
  static const approve = '/api/scores/:scoreId/approve';
  static const reject = '/api/scores/:scoreId/reject';

  static const List<String> all = [
    health,
    login,
    logout,
    me,
    account,
    games,
    game,
    board,
    leaderboard,
    scores,
    myScores,
    score,
    submit,
    withdraw,
    modify,
    approve,
    reject,
  ];
}
