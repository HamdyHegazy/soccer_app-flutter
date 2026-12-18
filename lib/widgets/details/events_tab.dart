import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/goal_event.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/models/timeline_entry.dart';
import 'package:final_whistle_app/widgets/section_view.dart';
import 'package:final_whistle_app/widgets/state_message.dart';

/// Overview tab: "MATCH EVENTS" section header + centered vertical timeline card.
class EventsTab extends StatelessWidget {
  const EventsTab({
    super.key,
    required this.match,
    required this.goals,
    required this.onRetry,
  });

  final MatchModel match;
  final Section<List<GoalEvent>> goals;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      children: [
        if (match.isScheduled)
          const StateMessage(text: "Match hasn't started yet")
        else
          SectionView<List<GoalEvent>>(
            section: goals,
            onRetry: onRetry,
            isEmpty: (list) => list.isEmpty,
            emptyText: match.totalGoals == 0
                ? 'No events yet'
                : 'Event details are not available for this match',
            builder: (list) {
              final entries = TimelineEntry.build(match, list);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 2, bottom: 10),
                    child: Text(
                      'MATCH EVENTS',
                      style: context.ts(
                        11.5,
                        color: context.palette.muted,
                        weight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: context.palette.border),
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < entries.length; i++)
                          entries[i].kind == TimelineKind.halfTime
                              ? _HalfTimeNode(
                                  text: entries[i].title,
                                  isFirst: i == 0,
                                  isLast: i == entries.length - 1,
                                )
                              : _TimelineNode(
                                  entry: entries[i],
                                  isFirst: i == 0,
                                  isLast: i == entries.length - 1,
                                ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _HalfTimeNode extends StatelessWidget {
  const _HalfTimeNode({
    required this.text,
    required this.isFirst,
    required this.isLast,
  });

  final String text;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final border = context.palette.border;
    return Column(
      children: [
        if (!isFirst) Container(width: 1.5, height: 12, color: border),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: context.palette.chip,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Text(
            text,
            style: context.ts(
              11,
              color: context.palette.muted,
              weight: FontWeight.w700,
            ),
          ),
        ),
        if (!isLast) Container(width: 1.5, height: 12, color: border),
      ],
    );
  }
}

class _TimelineNode extends StatelessWidget {
  const _TimelineNode({
    required this.entry,
    required this.isFirst,
    required this.isLast,
  });

  final TimelineEntry entry;
  final bool isFirst;
  final bool isLast;

  Color _ringColor(BuildContext context) {
    switch (entry.kind) {
      case TimelineKind.goal:
        return context.colors.primary;
      case TimelineKind.substitution:
        return context.palette.blue;
      case TimelineKind.yellowCard:
      case TimelineKind.redCard:
      case TimelineKind.halfTime:
        return context.palette.border;
    }
  }

  Widget _icon(BuildContext context) {
    switch (entry.kind) {
      case TimelineKind.goal:
        return Icon(
          Icons.sports_soccer,
          size: 16,
          color: context.colors.primary,
        );
      case TimelineKind.substitution:
        return Icon(
          Icons.swap_horiz_rounded,
          size: 16,
          color: context.palette.blue,
        );
      case TimelineKind.yellowCard:
        return _card(context.palette.amber);
      case TimelineKind.redCard:
        return _card(context.palette.red);
      case TimelineKind.halfTime:
        return const SizedBox.shrink();
    }
  }

  Widget _card(Color color) => Container(
        width: 10,
        height: 13,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final border = context.palette.border;
    final ring = _ringColor(context);

    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          entry.isHome ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          textAlign: entry.isHome ? TextAlign.right : TextAlign.left,
          style: context.ts(13.5, weight: FontWeight.w700),
        ),
        if (entry.subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            entry.subtitle!,
            textAlign: entry.isHome ? TextAlign.right : TextAlign.left,
            style: context.ts(11.5, color: context.palette.muted),
          ),
        ],
      ],
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: entry.isHome
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: details,
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(width: 12),
          Column(
            children: [
              Expanded(
                child: Container(
                  width: 1.5,
                  color: isFirst ? Colors.transparent : border,
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ring == border
                      ? context.palette.chip
                      : ring.withAlpha(24),
                  border: Border.all(color: ring, width: 1.3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _icon(context),
                    const SizedBox(height: 2),
                    Text(
                      entry.minute,
                      style: context.ts(
                        9.5,
                        weight: FontWeight.w700,
                        color: context.palette.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: 1.5,
                  color: isLast ? Colors.transparent : border,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: !entry.isHome
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: details,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
