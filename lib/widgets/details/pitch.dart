import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/lineup.dart';
import 'package:final_whistle_app/widgets/details/player_avatar.dart';

/// A football pitch with the starting players placed row by row (goalkeeper
/// at the bottom).
class Pitch extends StatelessWidget {
  const Pitch({super.key, required this.rows, required this.teamColor});

  final List<List<LineupPlayer>> rows;
  final Color teamColor;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.95,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0E2B22), Color(0xFF0A1F19)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.palette.border),
        ),
        child: CustomPaint(
          painter: _PitchPainter(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final row in rows.reversed)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final p in row)
                        _PitchPlayer(player: p, color: teamColor),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PitchPlayer extends StatelessWidget {
  const _PitchPlayer({required this.player, required this.color});

  final LineupPlayer player;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 58,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Photo with the shirt number as a small badge on its corner.
          Stack(
            clipBehavior: Clip.none,
            children: [
              PlayerAvatar(
                  player: player, size: 38, borderColor: color, borderWidth: 2),
              Positioned(
                right: -4,
                bottom: -2,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    player.number,
                    style: context.ts(
                      9,
                      weight: FontWeight.w700,
                      color: context.colors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            player.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            // The pitch is always dark green, so the label is always white.
            style:
                context.ts(10.5, weight: FontWeight.w600, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

/// Faint pitch markings: outline, penalty box and goal area at the bottom
/// (own goal) and a half-way arc at the top.
class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withAlpha(28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Rect.fromLTWH(8, 8, w - 16, h - 16), p);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.25, h - 8 - h * 0.17, w * 0.5, h * 0.17), p);
    canvas.drawRect(
        Rect.fromLTWH(w * 0.38, h - 8 - h * 0.07, w * 0.24, h * 0.07), p);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(w / 2, 8), radius: w * 0.14),
      0,
      math.pi,
      false,
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
