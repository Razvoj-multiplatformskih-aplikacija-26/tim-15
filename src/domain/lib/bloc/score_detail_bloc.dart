import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:domain/board.dart';
import 'package:domain/errors.dart';
import 'package:domain/repository.dart';
import 'package:domain/sync.dart';

sealed class ScoreDetailEvent {
  const ScoreDetailEvent();
}

class ScoreDetailLoad extends ScoreDetailEvent {
  const ScoreDetailLoad(this.scoreId);

  final int scoreId;
}

class ScoreDetailWithdraw extends ScoreDetailEvent {
  const ScoreDetailWithdraw();
}

class ScoreDetailModify extends ScoreDetailEvent {
  const ScoreDetailModify(this.value);

  final int value;
}

/// Internal: a change in the locally cached submission.
class _ScoreCacheUpdated extends ScoreDetailEvent {
  const _ScoreCacheUpdated(this.score);

  final Score score;
}

sealed class ScoreDetailState {
  const ScoreDetailState();
}

class ScoreDetailInitial extends ScoreDetailState {
  const ScoreDetailInitial();
}

class ScoreDetailLoading extends ScoreDetailState {
  const ScoreDetailLoading();
}

abstract class ScoreDetailWithScore extends ScoreDetailState {
  const ScoreDetailWithScore();

  Score get score;
}

class ScoreDetailLoaded extends ScoreDetailWithScore {
  const ScoreDetailLoaded(this.score);

  @override
  final Score score;
}

class ScoreDetailWithdrawn extends ScoreDetailWithScore {
  const ScoreDetailWithdrawn(this.score);

  @override
  final Score score;
}

class ScoreDetailNotFound extends ScoreDetailState {
  const ScoreDetailNotFound();
}

class ScoreDetailError extends ScoreDetailState {
  const ScoreDetailError(this.message);

  final String message;
}

/// Shows one submission and supports withdrawing or modifying it.
///
/// With the mobile offline repository the score is streamed from the local
/// cache, so withdrawals and modifications made offline appear immediately
/// even while the synchronization is still pending.
class ScoreDetailBloc extends Bloc<ScoreDetailEvent, ScoreDetailState> {
  ScoreDetailBloc(this._repository) : super(const ScoreDetailInitial()) {
    on<ScoreDetailLoad>(_onLoad);
    on<ScoreDetailWithdraw>(_onWithdraw);
    on<ScoreDetailModify>(_onModify);
    on<_ScoreCacheUpdated>((event, emit) =>
        emit(ScoreDetailLoaded(event.score)));
  }

  final Repository _repository;
  StreamSubscription<Score?>? _subscription;

  ScoreboardCache? get _cache =>
      _repository is ScoreboardCache ? _repository as ScoreboardCache : null;

  Future<void> _onLoad(ScoreDetailLoad event, Emitter<ScoreDetailState> emit) async {
    final cache = _cache;
    if (cache != null) {
      await _subscription?.cancel();
      _subscription = cache.watchScore(event.scoreId).listen(
          // Cache updates are replayed as events so they can be emitted
          // safely after the load handler completed.
          (score) => score == null ? null : add(_ScoreCacheUpdated(score)));
      // A row-scoped query emits nothing for a missing score, so also run a
      // one-shot check to reach the not-found path.
      final current = await _repository.fetchScore(event.scoreId);
      if (current == null) {
        emit(const ScoreDetailNotFound());
      }
      return;
    }

    emit(const ScoreDetailLoading());
    try {
      final score = await _repository.fetchScore(event.scoreId);
      if (score == null) {
        emit(const ScoreDetailNotFound());
      } else {
        emit(ScoreDetailLoaded(score));
      }
    } on DomainException catch (error) {
      emit(ScoreDetailError(error.message));
    } catch (error) {
      emit(ScoreDetailError(error.toString()));
    }
  }

  Future<void> _onWithdraw(ScoreDetailWithdraw event, Emitter<ScoreDetailState> emit) async {
    if (state is! ScoreDetailWithScore) return;
    try {
      final withScore = state as ScoreDetailWithScore;
      await _repository.withdrawScore(withScore.score.id);
      emit(ScoreDetailWithdrawn(withScore.score));
    } on DomainException catch (error) {
      emit(ScoreDetailError(error.message));
    } catch (error) {
      emit(ScoreDetailError(error.toString()));
    }
  }

  Future<void> _onModify(ScoreDetailModify event, Emitter<ScoreDetailState> emit) async {
    if (state is! ScoreDetailWithScore) return;
    final withScore = state as ScoreDetailWithScore;
    try {
      await _repository.modifyScore(withScore.score.id, event.value);
    } on DomainException catch (error) {
      emit(ScoreDetailError(error.message));
    } catch (error) {
      emit(ScoreDetailError(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}