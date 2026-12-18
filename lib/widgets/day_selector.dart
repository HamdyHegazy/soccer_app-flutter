import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Rounded date card ("Today" / "Sat, 14 Dec 2024") with left/right arrows.
class DateNavigator extends StatelessWidget {
  const DateNavigator({
    super.key,
    required this.date,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  String get _primaryLabel {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff =
        DateTime(date.year, date.month, date.day).difference(today).inDays;
    return switch (diff) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => DateFormat('EEEE').format(date),
    };
  }

  String get _secondaryLabel => DateFormat('EEE, d MMM yyyy').format(date);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.palette.border),
        ),
        child: Row(
          children: [
            _ArrowButton(icon: Icons.chevron_left_rounded, onTap: onPrevious),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _primaryLabel,
                    style: context.ts(14.5, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _secondaryLabel,
                    style: context.ts(11.5, color: context.palette.muted),
                  ),
                ],
              ),
            ),
            _ArrowButton(icon: Icons.chevron_right_rounded, onTap: onNext),
          ],
        ),
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: context.palette.chip,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: context.palette.muted),
      ),
    );
  }
}

/// Kept intact in case any screen references DayChips.
class DayChips extends StatelessWidget {
  const DayChips({super.key, required this.selected, required this.onSelected});

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (int i = -1; i <= 6; i++) today.add(Duration(days: i)),
    ];

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        itemCount: days.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final day = days[i];
          final isSelected = _sameDay(day, selected);
          final accent = context.colors.primary;
          final label = switch (i) {
            0 => 'Yesterday',
            1 => 'Today',
            2 => 'Tomorrow',
            _ => DateFormat('EEE d MMM').format(day),
          };
          return GestureDetector(
            onTap: () => onSelected(day),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected ? accent : context.colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? accent : context.palette.border,
                ),
              ),
              child: Text(
                label,
                style: context.ts(
                  12,
                  weight: FontWeight.w600,
                  color: isSelected
                      ? context.colors.onPrimary
                      : context.palette.muted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
