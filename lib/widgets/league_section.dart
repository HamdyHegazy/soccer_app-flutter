import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/league_group.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';
import 'package:final_whistle_app/widgets/match_card.dart';

/// Competition card containing a header (logo, league, country) and match rows.
class LeagueSection extends StatelessWidget {
  const LeagueSection({
    super.key,
    required this.group,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onMatchTap,
  });

  final LeagueGroup group;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final ValueChanged<MatchModel> onMatchTap;

  @override
  Widget build(BuildContext context) {
    final String country = group.league?.country ?? group.first.countryName;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Row(
              children: [
                CrestAvatar(url: group.logo, size: 32, padding: 5, dark: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.ts(14.5, weight: FontWeight.w700),
                      ),
                      if (country.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          country,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.ts(11.5, color: context.palette.muted),
                        ),
                      ],
                    ],
                  ),
                ),
                if (group.code != null)
                  GestureDetector(
                    onTap: onToggleFavorite,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 20,
                        color: isFavorite
                            ? context.palette.amber
                            : context.palette.muted,
                      ),
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: context.palette.muted,
                ),
              ],
            ),
          ),
          for (final m in group.matches) ...[
            Divider(height: 1, color: context.palette.border),
            MatchCard(match: m, onTap: () => onMatchTap(m)),
          ],
        ],
      ),
    );
  }
}
