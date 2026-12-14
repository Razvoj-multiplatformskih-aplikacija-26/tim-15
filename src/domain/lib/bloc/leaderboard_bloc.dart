import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:domain/board.dart';
import 'package:domain/errors.dart';
import 'package:domain/game.dart';
import 'package:domain/repository.dart';
import 'package:domain/sync.dart';

sealed class LeaderboardEvent {
  const LeaderboardEvent();
}

class LeaderboardLoad extends LeaderboardEvent {
  const LeaderboardLoad(this.gameId);

  final int gameId;
}

class LeaderboardReload extends LeaderboardEvent {
  const LeaderboardReload();
}

/// Internal: a change in the locally cached leaderboard or game.
class _LeaderboardCacheUpdated extends LeaderboardEvent {
  const _LeaderboardCacheUpdated(this.scores);

  final List<Score> scores;
}

class _LeaderboardGameUpdated extends LeaderboardEvent {
  const _LeaderboardGameUpdated(this.game);

  final Game game;
}

sealed class LeaderboardState {
  const LeaderboardState();
}

class LeaderboardInitial extends LeaderboardState {}

class LeaderboardLoading extends LeaderboardState {}

class LeaderboardLoaded extends LeaderboardState {
  const LeaderboardLoaded(this.game, this.scores);

  final Game game;
  final List<Score> scores;
}

class LeaderboardError extends LeaderboardState {
  const LeaderboardError(this.message);

  final String message;
}

/// Shows one game's leaderboard. When the repository supports
/// [ScoreboardCache] the board is streamed from the local cache and the UI
/// updates reactively as the cache is synchronized.
class LeaderboardBloc extends Bloc<LeaderboardEvent, LeaderboardState> {
  LeaderboardBloc(this._repository) : super(LeaderboardInitial()) {
    on<LeaderboardLoad>(_onLoad);
    on<LeaderboardReload>(_onReload);
    on<_LeaderboardGameUpdated>(_onGameUpdated);
    on<_LeaderboardCacheUpdated>(_onScoresUpdated);
  }

  final Repository _repository;
  int? _gameId;
  Game? _game;
  List<Score> _scores = const [];
  bool _scoresLoaded = false;
  StreamSubscription<Game?>? _gameSubscription;
  StreamSubscription<List<Score>>? _scoresSubscription;

  ScoreboardCache? get _cache =>
      _repository is ScoreboardCache ? _repository as ScoreboardCache : null;

  Future<void> _onLoad(LeaderboardLoad event, Emitter<LeaderboardState> emit) async {
    _gameId = event.gameId;
    await _runLoad(emit);
  }

  Future<void> _onReload(LeaderboardReload event, Emitter<LeaderboardState> emit) async {
    final gameId = _gameId;
    if (gameId == null) return;
    await _runLoad(emit);
  }

  void _onGameUpdated(_LeaderboardGameUpdated event, Emitter<LeaderboardState> emit) {
    _game = event.game;
    _push(emit);
  }

  void _onScoresUpdated(_LeaderboardCacheUpdated event, Emitter<LeaderboardState> emit) {
    _scores = event.scores;
    _scoresLoaded = true;
    _push(emit);
  }

  void _push(Emitter<LeaderboardState> emit) {
    final game = _game;
    if (game == null || !_scoresLoaded) return;
    emit(LeaderboardLoaded(game, _scores));
  }

  Future<void> _runLoad(Emitter<LeaderboardState> emit) async {
    final gameId = _gameId!;
    final cache = _cache;
    if (cache != null) {
      await _gameSubscription?.cancel();
      await _scoresSubscription?.cancel();
      _scoresLoaded = false;
      emit(LeaderboardLoading());
      // Cache updates are replayed as events so they can be emitted safely
      // after the load handler completed.
      _gameSubscription = cache.watchGame(gameId).listen((game) {
        if (game != null) add(_LeaderboardGameUpdated(game));
      });
      _scoresSubscription = cache.watchLeaderboard(gameId).listen(
          (scores) => add(_LeaderboardCacheUpdated(scores)));
      return;
    }

    emit(LeaderboardLoading());
    try {
      final result = await Future.wait([
        _repository.fetchGame(gameId),
        _repository.fetchLeaderboard(gameId),
      ]);
      final game = result[0] as Game;
      final scores = result[1] as List<Score>;
      emit(LeaderboardLoaded(game, scores));
    } on DomainException catch (error) {
      emit(LeaderboardError(error.message));
    } catch (error) {
      emit(LeaderboardError(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _gameSubscription?.cancel();
    await _scoresSubscription?.cancel();
    return super.close();
  }
}