import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';

/// One match row inside a competition card: Home + Crest | Score/Time | Crest + Away.
class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match, required this.onTap});

  final MatchModel match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Text(
                match.homeName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: context.ts(13.5, weight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 10),
            CrestAvatar(url: match.homeLogo, size: 28, padding: 4),
            SizedBox(width: 78, child: Center(child: _Center(match: match))),
            CrestAvatar(url: match.awayLogo, size: 28, padding: 4),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                match.awayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.ts(13.5, weight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Center extends StatelessWidget {
  const _Center({required this.match});

  final MatchModel match;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = context.colors.primary;
    final scoreStyle = context.ts(15.5, weight: FontWeight.w700);

    if (match.isLive) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            match.hasScore ? match.scoreText : '0 - 0',
            style: scoreStyle,
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (match.status != MatchStatus.halfTime) ...[
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Text(
                match.liveLabel,
                style: context.ts(
                  11,
                  color: accent,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (match.isFinished && match.hasScore) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(match.scoreText, style: scoreStyle),
          const SizedBox(height: 2),
          Text(
            'FT',
            style: context.ts(
              10.5,
              color: palette.muted,
              weight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    if (match.isPostponed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('-', style: scoreStyle.copyWith(color: palette.muted)),
          const SizedBox(height: 2),
          Text(
            'POSTP.',
            style: context.ts(
              10,
              color: palette.amber,
              weight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Text(
      match.timeText,
      style: context.ts(
        13,
        color: palette.muted,
        weight: FontWeight.w600,
      ),
    );
  }
}

/// Small rounded status pill used in MatchHeader and elsewhere.
class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.text,
    required this.color,
    this.dot = false,
  });

  final String text;
  final Color color;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(70)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: context.ts(
              11,
              color: color,
              weight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
