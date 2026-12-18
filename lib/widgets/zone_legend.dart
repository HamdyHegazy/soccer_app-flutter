import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/core/theme/zone_colors.dart';
import 'package:final_whistle_app/models/league.dart';

/// Rounded card listing one coloured dot per active zone in the table.
class ZoneLegend extends StatelessWidget {
  const ZoneLegend({super.key, required this.zones});

  final List<StandingZone?> zones;

  @override
  Widget build(BuildContext context) {
    final seen = <String>{};
    final items = <StandingZone>[
      for (final z in zones)
        if (z != null && seen.add(z.label)) z,
    ];
    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.palette.border),
      ),
      child: Wrap(
        spacing: 18,
        runSpacing: 8,
        children: [
          for (final z in items)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: zoneColor(context, z.kind),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  z.label,
                  style: context.ts(11.5, color: context.palette.muted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
