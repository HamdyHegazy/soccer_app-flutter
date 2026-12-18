import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/lineup.dart';

/// Player photo in a circle; falls back to the shirt number when there is no
/// image or it fails to load.
class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.player,
    this.size = 32,
    this.borderColor,
    this.borderWidth = 1,
  });

  final LineupPlayer player;
  final double size;
  final Color? borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final String url = (player.image ?? '').trim();
    final Widget fallback = Center(
      child:
          Text(player.number, style: context.ts(11, weight: FontWeight.w600)),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.palette.chip,
        border: Border.all(
          color: borderColor ?? context.palette.border,
          width: borderWidth,
        ),
      ),
      child: url.startsWith('http')
          ? CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              placeholder: (context, url) => fallback,
              errorWidget: (context, url, error) => fallback,
            )
          : fallback,
    );
  }
}
