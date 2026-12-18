import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/models/match_stat.dart';
import 'package:final_whistle_app/widgets/section_view.dart';
import 'package:final_whistle_app/widgets/state_message.dart';

/// Statistics tab: one row per statistic with a split bar.
class StatsTab extends StatelessWidget {
  const StatsTab({
    super.key,
    required this.match,
    required this.stats,
    required this.onRetry,
  });

  final MatchModel match;
  final Section<List<MatchStat>> stats;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        if (match.isScheduled)
          const StateMessage(text: "Match hasn't started yet")
        else
          SectionView<List<MatchStat>>(
            section: stats,
            onRetry: onRetry,
            isEmpty: (list) => list.isEmpty,
            emptyText: "Statistics aren't available for this match",
            builder: (list) => Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: context.palette.border),
              ),
              child:
                  Column(children: [for (final s in list) _StatRow(stat: s)]),
            ),
          ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stat});

  final MatchStat stat;

  String _format(double v) => stat.isPercent ? '${v.round()}%' : '${v.round()}';

  @override
  Widget build(BuildContext context) {
    final double total = stat.home + stat.away;
    int homeFlex = 1;
    int awayFlex = 1;
    if (total > 0) {
      homeFlex = math.min(999, math.max(1, (stat.home / total * 1000).round()));
      awayFlex = 1000 - homeFlex;
    }
    // Both zero: two equal neutral bars.
    final Color homeColor =
        total > 0 ? context.colors.primary : context.palette.border;
    final Color awayColor =
        total > 0 ? context.palette.awayBar : context.palette.border;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Text(stat.label, style: context.ts(13, color: context.palette.muted)),
          const SizedBox(height: 4),
          Row(
            children: [
              SizedBox(
                width: 46,
                child: Text(
                  _format(stat.home),
                  style: context.ts(15, weight: FontWeight.w700),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      children: [
                        Expanded(
                            flex: homeFlex,
                            child: ColoredBox(color: homeColor)),
                        const SizedBox(width: 3),
                        Expanded(
                            flex: awayFlex,
                            child: ColoredBox(color: awayColor)),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 46,
                child: Text(
                  _format(stat.away),
                  textAlign: TextAlign.right,
                  style: context.ts(15, weight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
