import 'package:final_whistle_app/models/json_utils.dart';

enum GoalType { normal, penalty, ownGoal }

/// A goal from GET /fixtures/:id/events.
class GoalEvent {
  const GoalEvent({
    required this.minute,
    required this.homeScorer,
    required this.awayScorer,
    required this.homeAssist,
    required this.awayAssist,
    required this.type,
  });

  final String minute;
  final String homeScorer;
  final String awayScorer;
  final String homeAssist;
  final String awayAssist;
  final GoalType type;

  bool get isHome => homeScorer.isNotEmpty;
  String get scorer => isHome ? homeScorer : awayScorer;
  String get assist => isHome ? homeAssist : awayAssist;

  /// "Saka 14'", "Odegaard 52' (pen)".
  String get scorerLabel {
    final String suffix = type == GoalType.penalty
        ? ' (pen)'
        : (type == GoalType.ownGoal ? ' (og)' : '');
    return "$scorer $minute'$suffix";
  }

  /// "90+1" -> 90001, so goals sort by minute and then by added time.
  int get sortKey {
    final mt = RegExp(r'(\d+)(?:\s*\+\s*(\d+))?').firstMatch(minute);
    if (mt == null) return 0;
    final extra = mt.group(2) != null ? int.parse(mt.group(2)!) : 0;
    return int.parse(mt.group(1)!) * 1000 + extra;
  }

  factory GoalEvent.fromJson(Map<String, dynamic> e) {
    // `info` is "Penalty" for penalties; own goals are matched loosely
    // because there was no real sample of one.
    final String info = asString(e['info']).trim().toLowerCase();
    final GoalType type = info.contains('own')
        ? GoalType.ownGoal
        : (info.contains('pen') ? GoalType.penalty : GoalType.normal);
    return GoalEvent(
      minute: asString(e['time']),
      homeScorer: asString(e['homeScorer']),
      awayScorer: asString(e['awayScorer']),
      homeAssist: asString(e['homeAssist']),
      awayAssist: asString(e['awayAssist']),
      type: type,
    );
  }

  /// Goals only, sorted by time (oldest first).
  static List<GoalEvent> listFromJson(dynamic json) {
    final data = dataOf(json);
    if (data is! List) return [];
    final goals = <GoalEvent>[
      for (final e in data)
        if (e is Map && asString(e['type']).toUpperCase().contains('GOAL'))
          GoalEvent.fromJson(Map<String, dynamic>.from(e)),
    ];
    goals.sort((a, b) => a.sortKey.compareTo(b.sortKey));
    return goals;
  }
}
