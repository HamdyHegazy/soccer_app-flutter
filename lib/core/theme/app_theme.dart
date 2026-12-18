import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:final_whistle_app/core/theme/app_palette.dart';

/// The whole look of the app lives here: colours, text styles and the
/// default style of buttons, inputs, dividers and progress indicators.
class AppTheme {
  AppTheme._();

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        palette: AppPalette.dark,
        background: const Color(0xFF0B101B),
        surface: const Color(0xFF131B2A),
        accent: const Color(0xFF22C55E),
        onAccent: const Color(0xFF052E16),
        text: Colors.white,
      );

  static ThemeData get light => _build(
        brightness: Brightness.light,
        palette: AppPalette.light,
        background: const Color(0xFFF8FAFC),
        surface: const Color(0xFFFFFFFF),
        accent: const Color(0xFF16A34A),
        onAccent: Colors.white,
        text: const Color(0xFF0F172A),
      );

  static ThemeData _build({
    required Brightness brightness,
    required AppPalette palette,
    required Color background,
    required Color surface,
    required Color accent,
    required Color onAccent,
    required Color text,
  }) {
    final base = ThemeData(brightness: brightness);
    final textTheme = GoogleFonts.interTextTheme(base.textTheme)
        .apply(bodyColor: text, displayColor: text);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: onAccent,
      secondary: accent,
      onSecondary: onAccent,
      error: palette.red,
      onError: Colors.white,
      surface: surface,
      onSurface: text,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      extensions: [palette],
      dividerTheme: DividerThemeData(color: palette.border, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: accent),
      iconTheme: IconThemeData(color: text),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          minimumSize: const Size(0, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        hintStyle: TextStyle(color: palette.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: _inputBorder(palette.border),
        enabledBorder: _inputBorder(palette.border),
        focusedBorder: _inputBorder(accent),
        errorBorder: _inputBorder(palette.red),
        focusedErrorBorder: _inputBorder(palette.red),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
}
