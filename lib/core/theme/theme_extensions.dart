import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/app_palette.dart';

/// Short helpers so widgets never hard-code a colour or a font.
extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);

  ColorScheme get colors => Theme.of(this).colorScheme;

  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;

  /// Body text style from the theme, with the given overrides.
  TextStyle ts(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double letterSpacing = 0,
  }) {
    return Theme.of(this).textTheme.bodyMedium!.copyWith(
          fontSize: size,
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        );
  }
}
