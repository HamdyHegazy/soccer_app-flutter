import 'package:final_whistle_app/models/goal_event.dart';
import 'package:final_whistle_app/models/match_model.dart';

enum TimelineKind { goal, yellowCard, redCard, substitution, halfTime }

/// One row of the Overview timeline. Cards and substitutions will be added
/// here once their endpoints are parsed.
class TimelineEntry {
  const TimelineEntry({
    required this.kind,
    required this.minute,
    required this.title,
    this.subtitle,
    this.isHome = true,
  });

  final TimelineKind kind;
  final String minute;
  final String title;
  final String? subtitle;
  final bool isHome;

  /// Events ordered latest-first (matching the UX Pilot vertical timeline),
  /// with an "HT" divider between halves.
  static List<TimelineEntry> build(MatchModel match, List<GoalEvent> goals) {
    final bool pastHalf = match.isFinished ||
        match.status == MatchStatus.halfTime ||
        goals.any((g) => g.sortKey > 45999);

    final chronological = <TimelineEntry>[];
    int home = 0;
    int away = 0;
    bool dividerAdded = !pastHalf;

    TimelineEntry halfTime() => TimelineEntry(
          kind: TimelineKind.halfTime,
          minute: 'HT',
          title: 'HT $home - $away',
        );

    for (final g in goals) {
      if (!dividerAdded && g.sortKey > 45999) {
        chronological.add(halfTime());
        dividerAdded = true;
      }
      if (g.sortKey <= 45999) g.isHome ? home++ : away++;
      chronological.add(TimelineEntry(
        kind: TimelineKind.goal,
        minute: "${g.minute}'",
        title: g.scorer,
        subtitle: _subtitle(g),
        isHome: g.isHome,
      ));
    }
    if (!dividerAdded) chronological.add(halfTime());
    return chronological.reversed.toList();
  }

  static String? _subtitle(GoalEvent g) {
    if (g.type == GoalType.penalty) return 'Penalty';
    if (g.type == GoalType.ownGoal) return 'Own goal';
    if (g.assist.isNotEmpty) return 'Assist: ${g.assist}';
    return null;
  }
}
