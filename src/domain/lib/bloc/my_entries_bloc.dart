import 'dart:async';

import 'package:bloc/bloc.dart';

import 'package:domain/board.dart';
import 'package:domain/errors.dart';
import 'package:domain/repository.dart';
import 'package:domain/rules.dart';
import 'package:domain/sync.dart';

sealed class MyEntriesEvent {
  const MyEntriesEvent();
}

class MyEntriesLoad extends MyEntriesEvent {
  const MyEntriesLoad();
}

class MyEntriesLoadAll extends MyEntriesEvent {
  const MyEntriesLoadAll();
}

class MyEntriesWithdraw extends MyEntriesEvent {
  const MyEntriesWithdraw(this.scoreId);

  final int scoreId;
}

class MyEntriesApprove extends MyEntriesEvent {
  const MyEntriesApprove(this.scoreId);

  final int scoreId;
}

sealed class MyEntriesState {
  const MyEntriesState();
}

class MyEntriesInitial extends MyEntriesState {
  const MyEntriesInitial();
}

class MyEntriesLoading extends MyEntriesState {
  const MyEntriesLoading();
}

abstract class MyEntriesWithScores extends MyEntriesState {
  const MyEntriesWithScores();

  List<Score> get scores;
}

class MyEntriesLoaded extends MyEntriesWithScores {
  const MyEntriesLoaded(this.scores);

  @override
  final List<Score> scores;
}

class MyEntriesWithdrawn extends MyEntriesWithScores {
  const MyEntriesWithdrawn(this.scores);

  @override
  final List<Score> scores;
}

class MyEntriesApproved extends MyEntriesWithScores {
  const MyEntriesApproved(this.scores);

  @override
  final List<Score> scores;
}

class MyEntriesError extends MyEntriesState {
  const MyEntriesError(this.message);

  final String message;
}

class MyEntriesReject extends MyEntriesEvent {
  const MyEntriesReject(this.scoreId);

  final int scoreId;
}

class MyEntriesModify extends MyEntriesEvent {
  const MyEntriesModify(this.scoreId, this.value);

  final int scoreId;
  final int value;
}

/// Internal: a change in the locally cached submissions.
class _MyScoresCacheUpdated extends MyEntriesEvent {
  const _MyScoresCacheUpdated(this.scores);

  final List<Score> scores;
}

class MyEntriesBloc extends Bloc<MyEntriesEvent, MyEntriesState> {
  MyEntriesBloc(this._repository) : super(const MyEntriesInitial()) {
    on<MyEntriesLoad>(_onLoad);
    on<MyEntriesLoadAll>(_onLoadAll);
    on<MyEntriesWithdraw>(_onWithdraw);
    on<MyEntriesApprove>(_onApprove);
    on<MyEntriesReject>(_onReject);
    on<MyEntriesModify>(_onModify);
    on<_MyScoresCacheUpdated>((event, emit) {
      if (state is MyEntriesWithScores) {
        emit(MyEntriesLoaded(event.scores));
      }
    });
  }

  final Repository _repository;
  StreamSubscription<List<Score>>? _myScoresSubscription;

  ScoreboardCache? get _cache =>
      _repository is ScoreboardCache ? _repository as ScoreboardCache : null;

  String? get _currentUserId {
    try {
      return _repository.currentUser.id;
    } on Object {
      return null;
    }
  }

  Future<void> _onLoad(MyEntriesLoad event, Emitter<MyEntriesState> emit) async {
    final cache = _cache;
    final userId = _currentUserId;
    if (cache != null && userId != null) {
      await _myScoresSubscription?.cancel();
      _myScoresSubscription = cache.watchMyScores(userId).listen(
          // Cache updates are replayed as events so they can be emitted
          // safely after the load handler completed.
          (scores) => add(_MyScoresCacheUpdated(scores)));
      // With the offline repository the entries come exclusively from the
      // local cache.
      emit(MyEntriesLoaded(await _repository.fetchMyScores()));
      return;
    }
    emit(const MyEntriesLoading());
    try {
      final scores = await _repository.fetchMyScores();
      emit(MyEntriesLoaded(scores));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  Future<void> _onLoadAll(MyEntriesLoadAll event, Emitter<MyEntriesState> emit) async {
    emit(const MyEntriesLoading());
    try {
      final scores = await _repository.fetchAllScores();
      emit(MyEntriesLoaded(scores));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  Future<void> _onWithdraw(MyEntriesWithdraw event, Emitter<MyEntriesState> emit) async {
    if (state is! MyEntriesWithScores) return;
    try {
      await _repository.withdrawScore(event.scoreId);
      final withScores = state as MyEntriesWithScores;
      emit(MyEntriesWithdrawn(List<Score>.from(withScores.scores)));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  Future<void> _onApprove(MyEntriesApprove event, Emitter<MyEntriesState> emit) async {
    if (state is! MyEntriesWithScores) return;
    try {
      await _repository.approveScore(event.scoreId);
      final scores = await _repository.fetchAllScores();
      emit(MyEntriesApproved(scores));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  Future<void> _onReject(MyEntriesReject event, Emitter<MyEntriesState> emit) async {
    if (state is! MyEntriesWithScores) return;
    try {
      await _repository.rejectScore(event.scoreId);
      final scores = await _repository.fetchAllScores();
      emit(MyEntriesLoaded(scores));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  Future<void> _onModify(MyEntriesModify event, Emitter<MyEntriesState> emit) async {
    final current = state;
    if (current is! MyEntriesWithScores) return;
    final target =
        current.scores.where((score) => score.id == event.scoreId);
    if (target.isEmpty) return;
    final valueProblem = validateScoreValue(
      value: event.value,
      maxScore: target.first.board.maxScore,
    );
    if (valueProblem != null) {
      emit(MyEntriesError(valueProblem));
      return;
    }
    try {
      await _repository.modifyScore(event.scoreId, event.value);
      emit(MyEntriesLoaded(List<Score>.from(current.scores)));
    } on DomainException catch (error) {
      emit(MyEntriesError(error.message));
    } catch (error) {
      emit(MyEntriesError(error.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _myScoresSubscription?.cancel();
    return super.close();
  }
}
