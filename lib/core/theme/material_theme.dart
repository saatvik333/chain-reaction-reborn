import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Status bar style for a mode: transparent bar, icons contrasting with the
/// background.
SystemUiOverlayStyle systemOverlayStyleFor({required bool isDark}) {
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: isDark
        ? Brightness.light
        : Brightness.dark,
  );
}

/// Builds the Material [ThemeData] for [theme] in one mode from its interface
/// palette: flat (no ink splash), hairline dividers, accent for selection.
/// The app draws its own controls; this keeps the few Material widgets it
/// still uses (text fields, selection handles) in the same colours.
///
/// Passed to `MaterialApp` as `theme` (light) and `darkTheme` (dark) so the
/// framework switches with the OS when the user chooses "System".
ThemeData buildMaterialTheme(AppTheme theme, {required bool isDark}) {
  final p = theme.palette(isDark: isDark);
  final brightness = isDark ? Brightness.dark : Brightness.light;

  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: p.fg.withValues(alpha: 0.04),
    focusColor: Colors.transparent,
    dividerColor: p.line,
    appBarTheme: AppBarTheme(
      systemOverlayStyle: systemOverlayStyleFor(isDark: isDark),
    ),
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: p.accentStroke,
      onPrimary: p.onAccentText,
      secondary: p.dim,
      onSecondary: p.bg,
      surface: p.bg,
      onSurface: p.fg,
      outline: p.dim,
      outlineVariant: p.line,
      error: p.accentText,
      onError: p.onAccentText,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.accentStroke,
      selectionColor: p.accent.withValues(alpha: 0.3),
      selectionHandleColor: p.accentStroke,
    ),
  );
}
