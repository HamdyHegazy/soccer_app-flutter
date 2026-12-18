import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';

/// Horizontal pill chips to switch between league tables.
class LeagueTiles extends StatelessWidget {
  const LeagueTiles({
    super.key,
    required this.leagues,
    required this.selected,
    required this.onSelected,
  });

  final List<League> leagues;
  final League selected;
  final ValueChanged<League> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
        itemCount: leagues.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final league = leagues[index];
          return _LeaguePill(
            league: league,
            selected: league.code == selected.code,
            onTap: () => onSelected(league),
          );
        },
      ),
    );
  }
}

class _LeaguePill extends StatelessWidget {
  const _LeaguePill({
    required this.league,
    required this.selected,
    required this.onTap,
  });

  final League league;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.colors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? accent : context.colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? accent : context.palette.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CrestAvatar(
              url: league.logo,
              size: 22,
              padding: 3,
              dark: !selected,
            ),
            const SizedBox(width: 8),
            Text(
              league.shortName,
              style: context.ts(
                12.5,
                weight: FontWeight.w700,
                color:
                    selected ? context.colors.onPrimary : context.palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
