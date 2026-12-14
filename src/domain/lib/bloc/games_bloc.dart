import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:domain/errors.dart';
import 'package:domain/game.dart';
import 'package:domain/repository.dart';
import 'package:domain/sync.dart';

sealed class GamesEvent {
  const GamesEvent();
}

class GamesLoad extends GamesEvent {
  const GamesLoad();
}

/// Internal: a change in the local catalogue cache.
class _GamesCacheUpdated extends GamesEvent {
  const _GamesCacheUpdated(this.games);

  final List<Game> games;
}

sealed class GamesState {
  const GamesState();
}

class GamesInitial extends GamesState {}

class GamesLoading extends GamesState {}

class GamesLoaded extends GamesState {
  const GamesLoaded(this.games);

  final List<Game> games;
}

class GamesError extends GamesState {
  const GamesError(this.message);

  final String message;
}

/// Emits the list of games, reactively re-emitting whenever the catalogue
/// changes when the repository supports [ScoreboardCache].
class GamesBloc extends Bloc<GamesEvent, GamesState> {
  GamesBloc(this._repository) : super(GamesInitial()) {
    on<GamesLoad>(_onLoad);
    on<_GamesCacheUpdated>((event, emit) => emit(GamesLoaded(event.games)));
  }

  final Repository _repository;
  StreamSubscription<List<Game>>? _subscription;

  ScoreboardCache? get _cache =>
      _repository is ScoreboardCache ? _repository as ScoreboardCache : null;

  Future<void> _onLoad(GamesLoad event, Emitter<GamesState> emit) async {
    final cache = _cache;
    if (cache != null) {
      await _subscription?.cancel();
      _subscription = cache.watchGames().listen((games) {
        // Cache updates are replayed as events so they can be emitted
        // safely after the load handler completed.
        add(_GamesCacheUpdated(games));
      });
      return;
    }

    emit(GamesLoading());
    try {
      final games = await _repository.fetchGames();
      emit(GamesLoaded(games));
    } on DomainException catch (error) {
      emit(GamesError(error.message));
    } catch (error) {
      emit(GamesError(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}