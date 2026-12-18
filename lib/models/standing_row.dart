import 'package:final_whistle_app/models/json_utils.dart';
import 'package:final_whistle_app/models/league.dart';

/// One team's line in a league table.
class StandingRow {
  const StandingRow({
    required this.position,
    required this.team,
    required this.played,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.points,
    required this.goalDiff,
    required this.promotion,
    required this.season,
    this.crest,
  });

  final int position;
  final String team;
  final String? crest;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int points;
  final int goalDiff;

  /// e.g. "Promotion - Champions League (League phase)"; may be empty.
  final String promotion;
  final String season;

  String get goalDiffText => goalDiff > 0 ? '+$goalDiff' : '$goalDiff';

  /// Zone of this row: the API's own text first (if the league allows it),
  /// then the fallback positions defined for the league.
  StandingZone? zoneIn(League league) {
    StandingZone? zone;
    if (league.useApiZones) zone = zoneFromPromotion(promotion);
    return zone ?? league.zoneFor(position);
  }

  factory StandingRow.fromJson(Map<String, dynamic> r) {
    final team =
        r['team'] is Map ? Map<String, dynamic>.from(r['team'] as Map) : {};
    final league =
        r['league'] is Map ? Map<String, dynamic>.from(r['league'] as Map) : {};
    return StandingRow(
      position: asInt(r['overallLeaguePosition']),
      team: hasText(r['teamName'])
          ? asString(r['teamName'])
          : asString(team['name']),
      crest: team['badge'] as String?,
      played: asInt(r['overallLeaguePlayed']),
      wins: asInt(r['overallLeagueW']),
      draws: asInt(r['overallLeagueD']),
      losses: asInt(r['overallLeagueL']),
      points: asInt(r['overallLeaguePTS']),
      goalDiff: asInt(r['overallLeagueGF']) - asInt(r['overallLeagueGA']),
      promotion: asString(r['overallPromotion']),
      season: asString(league['season']),
    );
  }

  /// Overall table from GET /standings/:leagueId, sorted by position.
  static List<StandingRow> tableFromJson(dynamic json) {
    final data = dataOf(json);
    if (data is! List) return [];

    var rows = [
      for (final e in data)
        if (e is Map) Map<String, dynamic>.from(e),
    ];

    // A competition can come back with several stages (the Champions League
    // table is "League Phase", leagues are "Current"): prefer "Current",
    // otherwise use the biggest stage.
    final stages = <String, List<Map<String, dynamic>>>{};
    for (final r in rows) {
      stages.putIfAbsent(asString(r['fkStageKey']), () => []).add(r);
    }
    final current =
        rows.where((r) => asString(r['stageName']) == 'Current').toList();
    if (current.isNotEmpty) {
      rows = current;
    } else if (stages.length > 1) {
      rows = stages.values.reduce((a, b) => a.length >= b.length ? a : b);
    }

    final table = rows.map(StandingRow.fromJson).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    return table;
  }
}
