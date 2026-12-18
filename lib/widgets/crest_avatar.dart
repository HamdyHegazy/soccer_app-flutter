import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';

/// Round logo/crest container styled to blend cleanly on dark cards.
class CrestAvatar extends StatelessWidget {
  const CrestAvatar({
    super.key,
    required this.url,
    this.size = 26,
    this.padding = 4,
    this.dark = false,
  });

  final String? url;
  final double size;
  final double padding;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset('assets/images/applogo.png');
    final String? u = url;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: dark ? context.palette.chip : context.palette.crest,
        border: Border.all(color: context.palette.border, width: 0.8),
      ),
      child: (u == null || u.isEmpty)
          ? fallback
          : CachedNetworkImage(
              imageUrl: u,
              fit: BoxFit.contain,
              placeholder: (context, url) => const SizedBox.shrink(),
              errorWidget: (context, url, error) => fallback,
            ),
    );
  }
}
