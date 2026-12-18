import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_whistle_app/core/network/api_exception.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/standing_row.dart';
import 'package:final_whistle_app/services/goal_api_service.dart';
import 'package:final_whistle_app/services/local_storage.dart';

class StandingsState {
  const StandingsState({
    required this.selected,
    this.tables = const {},
  });

  /// The league shown now.
  final League selected;

  /// One table per league (loaded on demand and kept in memory).
  final Map<String, Section<List<StandingRow>>> tables;

  Section<List<StandingRow>> get current =>
      tables[selected.code] ?? const Section();

  StandingsState copyWith({
    League? selected,
    Map<String, Section<List<StandingRow>>>? tables,
  }) {
    return StandingsState(
      selected: selected ?? this.selected,
      tables: tables ?? this.tables,
    );
  }
}

/// League tables, one per league. The last league the user looked at is
/// saved and restored next time.
class StandingsCubit extends Cubit<StandingsState> {
  StandingsCubit({
    required LocalStorage storage,
    GoalApiService service = const GoalApiService(),
  })  : _storage = storage,
        _service = service,
        super(StandingsState(selected: _initialLeague(storage))) {
    load();
  }

  final LocalStorage _storage;
  final GoalApiService _service;

  static League _initialLeague(LocalStorage storage) {
    final saved = storage.standingsLeague;
    for (final l in standingsLeagues) {
      if (l.code == saved) return l;
    }
    return standingsLeagues.first;
  }

  void select(League league) {
    if (league.code == state.selected.code) return;
    emit(state.copyWith(selected: league));
    _storage.saveStandingsLeague(league.code);
    load();
  }

  /// Loads the selected table. The cache is used unless [force] is true
  /// (pull-to-refresh / retry), to save daily API requests.
  Future<void> load({bool force = false}) async {
    final League league = state.selected;
    final Section<List<StandingRow>> current = state.current;

    if (current.isLoading) return;
    if (!force && current.isLoaded) return;

    _put(league.code, current.toLoading());
    try {
      final rows = await _service.standings(league);
      if (isClosed) return;
      _put(league.code, current.toLoaded(rows));
    } catch (e) {
      if (isClosed) return;
      _put(league.code, current.toError(ApiException.messageOf(e)));
    }
  }

  void _put(String code, Section<List<StandingRow>> section) {
    emit(state.copyWith(tables: {...state.tables, code: section}));
  }
}
