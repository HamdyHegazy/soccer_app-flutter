import 'package:final_whistle_app/models/json_utils.dart';

/// One statistics row (possession, shots...) for both teams.
class MatchStat {
  const MatchStat({
    required this.label,
    required this.home,
    required this.away,
    required this.isPercent,
  });

  final String label;
  final double home;
  final double away;
  final bool isPercent;

  // Feed name -> label we show, in display order.
  static const List<List<String>> _rows = [
    ['Ball Possession', 'Possession'],
    ['Shots Total', 'Total shots'],
    ['Shots On Goal', 'Shots on target'],
    ['Shots Off Goal', 'Shots off target'],
    ['Shots Blocked', 'Blocked shots'],
    ['Corners', 'Corners'],
    ['Fouls', 'Fouls'],
    ['Offsides', 'Offsides'],
    ['Yellow Cards', 'Yellow cards'],
    ['Red Cards', 'Red cards'],
    ['Saves', 'Saves'],
    ['Passes Total', 'Passes'],
    ['Passes Accurate', 'Accurate passes'],
    ['Attacks', 'Attacks'],
    ['Dangerous Attacks', 'Dangerous attacks'],
  ];

  static double _value(dynamic v) =>
      double.tryParse(asString(v).replaceAll('%', '').trim()) ?? 0;

  /// Reads GET /fixtures/:id/statistics (full time), in display order.
  static List<MatchStat> listFromJson(dynamic json) {
    final data = dataOf(json);
    final match = data is Map ? data['match'] : null;
    final rows = match is Map ? match['fullTime'] : null;
    if (rows is! List) return [];

    // The feed repeats some rows (two "Ball Possession" rows); the last wins.
    final byType = <String, Map>{};
    for (final r in rows) {
      if (r is Map) byType[asString(r['type']).trim()] = r;
    }

    return [
      for (final row in _rows)
        if (byType[row[0]] != null)
          MatchStat(
            label: row[1],
            home: _value(byType[row[0]]!['home']),
            away: _value(byType[row[0]]!['away']),
            isPercent: asString(byType[row[0]]!['home']).contains('%'),
          ),
    ];
  }
}
