import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';

/// Top bar matching the UX Pilot header ("THE FINAL WHISTLE" / "STANDINGS").
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    this.title = 'THE FINAL WHISTLE',
    this.subtitle,
    this.showLogo = true,
    this.actions = const [],
  });

  final String title;
  final String? subtitle;
  final bool showLogo;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final String? sub = subtitle;
    return Container(
      color: context.theme.scaffoldBackgroundColor,
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          if (showLogo) ...[
            Image.asset(
              'assets/images/applogo.png',
              fit: BoxFit.contain,
              height: 50,
              width: 50,
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.ts(
                    18,
                    weight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
                if (sub != null && sub.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.ts(12, color: context.palette.muted),
                  ),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}
