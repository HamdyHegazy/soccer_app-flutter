import 'package:flutter/material.dart';

/// Colours that don't fit in Material's [ColorScheme]. Registered in
/// [ThemeData.extensions] so widgets read them with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.nav,
    required this.border,
    required this.chip,
    required this.crest,
    required this.liveTint,
    required this.muted,
    required this.blue,
    required this.red,
    required this.amber,
    required this.violet,
    required this.awayBar,
  });

  final Color nav;
  final Color border;
  final Color chip;
  final Color crest;
  final Color liveTint;
  final Color muted;
  final Color blue;
  final Color red;
  final Color amber;
  final Color violet;
  final Color awayBar;

  static const AppPalette dark = AppPalette(
    nav: Color(0xFF0B101B),
    border: Color(0xFF1E293B),
    chip: Color(0xFF1A2333),
    crest: Color(0xFF1E293B),
    liveTint: Color(0xFF0F2922),
    muted: Color(0xFF8B98AF),
    blue: Color(0xFF38BDF8),
    red: Color(0xFFEF4444),
    amber: Color(0xFFF59E0B),
    violet: Color(0xFFA78BFA),
    awayBar: Color(0xFF64748B),
  );

  static const AppPalette light = AppPalette(
    nav: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0),
    chip: Color(0xFFF1F5F9),
    crest: Color(0xFFF1F5F9),
    liveTint: Color(0xFFECFDF5),
    muted: Color(0xFF64748B),
    blue: Color(0xFF0284C7),
    red: Color(0xFFDC2626),
    amber: Color(0xFFD97706),
    violet: Color(0xFF7C3AED),
    awayBar: Color(0xFF94A3B8),
  );

  @override
  AppPalette copyWith({
    Color? nav,
    Color? border,
    Color? chip,
    Color? crest,
    Color? liveTint,
    Color? muted,
    Color? blue,
    Color? red,
    Color? amber,
    Color? violet,
    Color? awayBar,
  }) {
    return AppPalette(
      nav: nav ?? this.nav,
      border: border ?? this.border,
      chip: chip ?? this.chip,
      crest: crest ?? this.crest,
      liveTint: liveTint ?? this.liveTint,
      muted: muted ?? this.muted,
      blue: blue ?? this.blue,
      red: red ?? this.red,
      amber: amber ?? this.amber,
      violet: violet ?? this.violet,
      awayBar: awayBar ?? this.awayBar,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other;
  }
}
