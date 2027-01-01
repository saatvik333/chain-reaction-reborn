import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairline/hairline.dart';

/// Builds the Material [ThemeData] for [theme] in one mode from Hairline.
ThemeData buildMaterialTheme(AppTheme theme, {required bool isDark}) {
  return hairlineTheme(theme.palette(isDark: isDark));
}

/// Status-bar style for a Hairline palette.
SystemUiOverlayStyle systemOverlayStyleFor(HairlinePalette palette) =>
    hairlineOverlayStyle(palette);
