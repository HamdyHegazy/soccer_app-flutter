import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/models/league.dart';

/// Theme colour for a table zone (Champions League, relegation...).
Color zoneColor(BuildContext context, ZoneKind kind) {
  switch (kind) {
    case ZoneKind.champions:
      return context.colors.primary;
    case ZoneKind.europa:
      return context.palette.amber;
    case ZoneKind.conference:
      return context.palette.violet;
    case ZoneKind.playoff:
      return context.palette.blue;
    case ZoneKind.relegation:
      return context.palette.red;
  }
}
