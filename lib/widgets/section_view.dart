import 'package:flutter/material.dart';
import 'package:final_whistle_app/cubits/load_state.dart';
import 'package:final_whistle_app/widgets/state_message.dart';

/// Shows a [Section] in the right state: spinner while loading, an error
/// with a Retry button, an empty message, or the data itself.
class SectionView<T> extends StatelessWidget {
  const SectionView({
    super.key,
    required this.section,
    required this.builder,
    required this.onRetry,
    required this.emptyText,
    this.isEmpty,
  });

  final Section<T> section;
  final Widget Function(T data) builder;
  final VoidCallback onRetry;
  final String emptyText;
  final bool Function(T data)? isEmpty;

  @override
  Widget build(BuildContext context) {
    final T? data = section.data;
    if (data != null) {
      if (isEmpty?.call(data) ?? false) return StateMessage(text: emptyText);
      return builder(data);
    }
    if (section.hasError) {
      return StateMessage(
        text: section.error ?? 'Something went wrong.',
        icon: Icons.wifi_off_rounded,
        onRetry: onRetry,
      );
    }
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
