import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_whistle_app/core/network/api_exception.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/goal_event.dart';
import 'package:final_whistle_app/models/lineup.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/models/match_stat.dart';
import 'package:final_whistle_app/services/goal_api_service.dart';

class MatchDetailsState {
  const MatchDetailsState({
    this.goals = const Section(),
    this.stats = const Section(),
    this.lineups = const Section(),
  });

  final Section<List<GoalEvent>> goals;
  final Section<List<MatchStat>> stats;
  final Section<MatchLineups> lineups;

  MatchDetailsState copyWith({
    Section<List<GoalEvent>>? goals,
    Section<List<MatchStat>>? stats,
    Section<MatchLineups>? lineups,
  }) {
    return MatchDetailsState(
      goals: goals ?? this.goals,
      stats: stats ?? this.stats,
      lineups: lineups ?? this.lineups,
    );
  }
}

/// Details of one match. Each tab loads its data the first time it is
/// opened, so opening a match costs one request and every extra tab one more.
class MatchDetailsCubit extends Cubit<MatchDetailsState> {
  MatchDetailsCubit(this.match,
      {GoalApiService service = const GoalApiService()})
      : _service = service,
        super(const MatchDetailsState()) {
    if (!match.isScheduled) {
      loadGoals();
      // While the match is on, refresh its events every minute.
      if (match.isLive) {
        _timer = Timer.periodic(
          const Duration(minutes: 1),
          (_) => loadGoals(silent: true),
        );
      }
    }
  }

  final MatchModel match;
  final GoalApiService _service;
  Timer? _timer;

  Future<void> loadGoals({bool silent = false}) async {
    if (!silent) emit(state.copyWith(goals: state.goals.toLoading()));
    try {
      final goals = await _service.goals(match.id);
      if (isClosed) return;
      emit(state.copyWith(goals: state.goals.toLoaded(goals)));
    } catch (e) {
      if (isClosed || silent) return;
      emit(state.copyWith(
          goals: state.goals.toError(ApiException.messageOf(e))));
    }
  }

  /// Statistics exist only once the match has started.
  Future<void> loadStats({bool force = false}) async {
    if (match.isScheduled) return;
    final current = state.stats;
    if (current.isLoading || (!force && current.isLoaded)) return;

    emit(state.copyWith(stats: current.toLoading()));
    try {
      final stats = await _service.statistics(match.id);
      if (isClosed) return;
      emit(state.copyWith(stats: current.toLoaded(stats)));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(stats: current.toError(ApiException.messageOf(e))));
    }
  }

  /// Lineups are often published before kick-off, so no "not started" check.
  Future<void> loadLineups({bool force = false}) async {
    final current = state.lineups;
    if (current.isLoading || (!force && current.isLoaded)) return;

    emit(state.copyWith(lineups: current.toLoading()));
    try {
      final lineups = await _service.lineups(match.id);
      if (isClosed) return;
      emit(state.copyWith(lineups: current.toLoaded(lineups)));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(lineups: current.toError(ApiException.messageOf(e))));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
