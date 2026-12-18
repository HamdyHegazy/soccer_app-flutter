import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';

/// Segmented pill tab bar (Overview / Statistics / Lineups) matching UX Pilot.
class DetailsTabs extends StatelessWidget {
  const DetailsTabs({super.key, required this.index, required this.onChanged});

  static const List<String> labels = ['Overview', 'Statistics', 'Lineups'];

  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.palette.border),
        ),
        child: Row(
          children: [
            for (int i = 0; i < labels.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Container(
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index == i ? accent : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      labels[i],
                      style: context.ts(
                        13,
                        weight: FontWeight.w700,
                        color: index == i
                            ? context.colors.onPrimary
                            : context.palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
