import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/goal_event.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';
import 'package:final_whistle_app/widgets/match_card.dart';

/// Match Details header matching UX Pilot: top bar with league + round/stadium,
/// crests, prominent score + LIVE pill, and scorers aligned under each team.
class MatchHeader extends StatelessWidget {
  const MatchHeader({
    super.key,
    required this.match,
    required this.goals,
    required this.isFavorite,
    required this.onBack,
    required this.onToggleFavorite,
  });

  final MatchModel match;
  final List<GoalEvent> goals;
  final bool isFavorite;
  final VoidCallback onBack;
  final VoidCallback onToggleFavorite;

  String _scorers({required bool home}) =>
      goals.where((g) => g.isHome == home).map((g) => g.scorerLabel).join('\n');

  String get _metaSubtitle {
    final parts = <String>[
      if (match.round.trim().isNotEmpty) match.round.trim(),
      if (match.stadium.trim().isNotEmpty) match.stadium.trim(),
    ];
    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final homeScorers = _scorers(home: true);
    final awayScorers = _scorers(home: false);
    final sub = _metaSubtitle;

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 16),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded, size: 22),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          match.league?.name ?? match.leagueName,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.ts(15, weight: FontWeight.w700),
                        ),
                        if (sub.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            sub,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.ts(11, color: palette.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (match.league != null)
                    IconButton(
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 22,
                        color: isFavorite ? palette.amber : palette.muted,
                      ),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Team(
                        name: match.homeName,
                        logo: match.homeLogo,
                      ),
                    ),
                    SizedBox(width: 118, child: _Score(match: match)),
                    Expanded(
                      child: _Team(
                        name: match.awayName,
                        logo: match.awayLogo,
                      ),
                    ),
                  ],
                ),
              ),
              if (homeScorers.isNotEmpty || awayScorers.isNotEmpty) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _Scorers(
                          text: homeScorers,
                          align: TextAlign.left,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: _Scorers(
                          text: awayScorers,
                          align: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Team extends StatelessWidget {
  const _Team({required this.name, required this.logo});

  final String name;
  final String? logo;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CrestAvatar(url: logo, size: 56, padding: 8),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.ts(13.5, weight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    String pillText;
    Color pillColor;
    if (match.isLive) {
      pillText = match.liveBadge;
      pillColor = context.colors.primary;
    } else if (match.isFinished) {
      pillText = 'FT';
      pillColor = palette.muted;
    } else {
      pillText = match.isScheduled ? match.dateText : 'POSTPONED';
      pillColor = match.isPostponed ? palette.amber : palette.muted;
    }

    return Column(
      children: [
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            match.hasScore ? match.scoreText : match.timeText,
            style: context.ts(
              match.hasScore ? 34 : 26,
              weight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 8),
        StatusPill(
          text: pillText,
          color: pillColor,
          dot: match.status == MatchStatus.live,
        ),
      ],
    );
  }
}

class _Scorers extends StatelessWidget {
  const _Scorers({required this.text, required this.align});

  final String text;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      maxLines: 5,
      overflow: TextOverflow.ellipsis,
      style: context.ts(11.5, color: context.palette.muted, height: 1.5),
    );
  }
}
