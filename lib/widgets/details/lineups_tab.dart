import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/models/lineup.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';
import 'package:final_whistle_app/widgets/details/pitch.dart';
import 'package:final_whistle_app/widgets/details/player_avatar.dart';
import 'package:final_whistle_app/widgets/section_view.dart';

/// Lineups tab: a pitch and the substitutes for each team.
class LineupsTab extends StatelessWidget {
  const LineupsTab({
    super.key,
    required this.match,
    required this.lineups,
    required this.onRetry,
  });

  final MatchModel match;
  final Section<MatchLineups> lineups;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        SectionView<MatchLineups>(
          section: lineups,
          onRetry: onRetry,
          isEmpty: (data) => !data.available || !data.hasPlayers,
          emptyText: "Lineups aren't available yet",
          builder: (data) => Column(
            children: [
              _TeamLineup(
                lineup: data.home,
                name: match.homeName,
                logo: match.homeLogo,
                color: context.colors.primary,
              ),
              const SizedBox(height: 16),
              _TeamLineup(
                lineup: data.away,
                name: match.awayName,
                logo: match.awayLogo,
                color: context.palette.amber,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TeamLineup extends StatelessWidget {
  const _TeamLineup({
    required this.lineup,
    required this.name,
    required this.logo,
    required this.color,
  });

  final TeamLineup lineup;
  final String name;
  final String? logo;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CrestAvatar(url: logo, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.ts(14, weight: FontWeight.w700),
                ),
              ),
              if (lineup.formation.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: context.palette.chip,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    lineup.formation,
                    style: context.ts(12, weight: FontWeight.w700),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Pitch(rows: lineup.pitchRows, teamColor: color),
          if (lineup.subs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              'SUBSTITUTES',
              style: context.ts(
                11,
                color: context.palette.muted,
                weight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 6),
            for (final player in lineup.subs) _SubstituteRow(player: player),
          ],
        ],
      ),
    );
  }
}

class _SubstituteRow extends StatelessWidget {
  const _SubstituteRow({required this.player});

  final LineupPlayer player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          PlayerAvatar(player: player),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              player.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.ts(13),
            ),
          ),
          Text(
            player.positionShort,
            style: context.ts(11, color: context.palette.muted),
          ),
        ],
      ),
    );
  }
}
