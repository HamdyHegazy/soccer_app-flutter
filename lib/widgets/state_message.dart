import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';

/// Icon + text (+ Retry button) used for the error and empty states.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.text,
    this.icon = Icons.sports_soccer,
    this.onRetry,
  });

  final String text;
  final IconData icon;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: context.palette.muted),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.ts(14, color: context.palette.muted),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ],
      ),
    );
  }
}
