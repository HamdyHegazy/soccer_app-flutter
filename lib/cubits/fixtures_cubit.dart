import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:final_whistle_app/core/network/api_exception.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/services/goal_api_service.dart';

class FixturesState {
  const FixturesState({
    required this.date,
    this.status = LoadStatus.loading,
    this.matches = const [],
    this.error,
  });

  final DateTime date;
  final LoadStatus status;
  final List<MatchModel> matches;
  final String? error;

  bool get isLoading => status == LoadStatus.loading;
  bool get hasError => status == LoadStatus.error;
  bool get isEmpty => status == LoadStatus.loaded && matches.isEmpty;

  FixturesState copyWith({
    DateTime? date,
    LoadStatus? status,
    List<MatchModel>? matches,
    String? error,
  }) {
    return FixturesState(
      date: date ?? this.date,
      status: status ?? this.status,
      matches: matches ?? this.matches,
      error: error,
    );
  }
}

class _DayResult {
  const _DayResult(this.matches, this.complete);

  final List<MatchModel> matches;
  final bool complete;
}

/// Matches of the selected day. Loaded days are cached in memory, and while
/// today is on screen the live scores are refreshed every 2 minutes with a
/// single request.
class FixturesCubit extends Cubit<FixturesState> {
  FixturesCubit({GoalApiService service = const GoalApiService()})
      : _service = service,
        super(FixturesState(date: DateTime.now())) {
    _timer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (_isToday(state.date)) refreshLive();
    });
    loadDay();
  }

  final GoalApiService _service;
  Timer? _timer;
  final Map<String, List<MatchModel>> _dayCache = {};

  static String _dayKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _isToday(DateTime d) => _sameDay(d, DateTime.now());

  // ---- Changing the day ----
  void setDay(DateTime day) {
    if (_sameDay(day, state.date)) return;
    emit(state
        .copyWith(date: day, status: LoadStatus.loading, matches: const []));
    loadDay();
  }

  void nextDay() => setDay(state.date.add(const Duration(days: 1)));

  void previousDay() => setDay(state.date.subtract(const Duration(days: 1)));

  // ---- Loading ----

  /// Pull-to-refresh: live scores for today, a full reload for other days.
  Future<void> refresh() =>
      _isToday(state.date) ? refreshLive() : loadDay(force: true);

  /// Loads the selected day. A cached day shows instantly (no requests).
  Future<void> loadDay({bool silent = false, bool force = false}) async {
    final DateTime day = state.date;
    final String key = _dayKey(day);

    final cached = _dayCache[key];
    if (!force && cached != null) {
      emit(state.copyWith(status: LoadStatus.loaded, matches: cached));
      if (_isToday(day)) refreshLive();
      return;
    }

    if (!silent) {
      emit(state.copyWith(status: LoadStatus.loading, matches: const []));
    }
    try {
      final result = await _fetchDay(key);
      // Only complete days are cached; a partial day is retried next time.
      if (result.complete) _dayCache[key] = result.matches;
      // The screen was closed, or the user moved to another day meanwhile.
      if (isClosed || !_sameDay(day, state.date)) return;
      emit(state.copyWith(status: LoadStatus.loaded, matches: result.matches));
    } catch (e) {
      if (isClosed || !_sameDay(day, state.date)) return;
      emit(state.copyWith(
        status: LoadStatus.error,
        matches: const [],
        error: ApiException.messageOf(e),
      ));
    }
  }

  /// One small request per league, all in parallel.
  Future<_DayResult> _fetchDay(String key) async {
    int failed = 0;
    Object? lastError;
    final results = await Future.wait(footballLeagues.map((league) async {
      try {
        return await _service.leagueFixtures(key, league);
      } catch (e) {
        failed++;
        lastError = e;
        return <MatchModel>[];
      }
    }));
    if (failed == footballLeagues.length) throw lastError!;

    final seen = <String>{};
    final matches = <MatchModel>[
      for (final list in results)
        for (final m in list)
          if (m.id.isEmpty || seen.add(m.id)) m,
    ]..sort((a, b) => a.sortKey.compareTo(b.sortKey));
    return _DayResult(matches, failed == 0);
  }

  /// Merges /fixtures/live into today's cached list (one request).
  Future<void> refreshLive() async {
    final String todayKey = _dayKey(DateTime.now());
    final cached = _dayCache[todayKey];
    if (cached == null) return;

    try {
      final live = {for (final m in await _service.liveFixtures()) m.id: m};

      bool someFinished = false;
      final updated = <MatchModel>[];
      for (final m in cached) {
        final fresh = live[m.id];
        if (fresh != null) {
          updated.add(fresh);
        } else {
          // Was live, isn't any more -> it finished: reload the day once to
          // get the final score.
          if (m.isLive) someFinished = true;
          updated.add(m);
        }
      }
      if (isClosed) return;
      _dayCache[todayKey] = updated;

      if (someFinished) {
        await loadDay(silent: true, force: true);
      } else if (_isToday(state.date)) {
        emit(state.copyWith(status: LoadStatus.loaded, matches: updated));
      }
    } catch (_) {
      // A failed background refresh keeps showing the last data.
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
