import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'chrome.dart';
import 'palette.dart';
import 'rules.dart';
import 'type.dart';

/// Rubik as registered for a host that depends on this package.
const String hairlineFontFamily =
    'packages/${HairlineType.package}/${HairlineType.family}';

/// Material [ThemeData] built from a Hairline palette so leftover framework
/// widgets (text fields, selection handles) inherit the same tokens.
///
/// The flags on [HairlineRules] are the contract: no splash, no elevation,
/// hairline dividers, Rubik, one accent, no paid or locked chrome.
ThemeData hairlineTheme(HairlinePalette palette) {
  assert(HairlineRules.minimalLanguage);
  assert(HairlineRules.modeAgnostic);
  assert(HairlineRules.fullyFree);
  final brightness = palette.dark ? Brightness.dark : Brightness.light;
  return ThemeData(
    brightness: brightness,
    fontFamily: hairlineFontFamily,
    scaffoldBackgroundColor: palette.bg,
    canvasColor: palette.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: palette.fg.withValues(alpha: 0.04),
    focusColor: Colors.transparent,
    dividerColor: palette.line,
    dividerTheme: DividerThemeData(
      color: palette.line,
      thickness: 1,
      space: 1,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.bg,
      foregroundColor: palette.fg,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: hairlineOverlayStyle(palette),
    ),
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: palette.accent,
      onPrimary: palette.onAccentText,
      secondary: palette.dim,
      onSecondary: palette.bg,
      surface: palette.bg,
      onSurface: palette.fg,
      outline: palette.controlBorder,
      outlineVariant: palette.line,
      error: palette.accentText,
      onError: palette.onAccentText,
    ),
    textTheme: TextTheme(
      titleMedium: HairlineType.title.copyWith(color: palette.fg),
      bodyLarge: HairlineType.label.copyWith(color: palette.fg),
      bodyMedium: HairlineType.sub.copyWith(color: palette.dim),
      labelLarge: HairlineType.control.copyWith(color: palette.fg),
      labelSmall: HairlineType.caption.copyWith(color: palette.dim),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: palette.accentStroke,
      selectionColor: palette.accent.withValues(alpha: 0.3),
      selectionHandleColor: palette.accentStroke,
    ),
    dialogTheme: const DialogThemeData(elevation: 0),
    cardTheme: const CardThemeData(elevation: 0, margin: EdgeInsets.zero),
    snackBarTheme: const SnackBarThemeData(elevation: 0),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(days: 1),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: _ReducedMotionTransitionsBuilder(
          PredictiveBackPageTransitionsBuilder(),
        ),
        TargetPlatform.iOS: _ReducedMotionTransitionsBuilder(
          CupertinoPageTransitionsBuilder(),
        ),
        TargetPlatform.macOS: _ReducedMotionTransitionsBuilder(
          CupertinoPageTransitionsBuilder(),
        ),
        TargetPlatform.linux: _HairlineFadeTransitionsBuilder(),
        TargetPlatform.windows: _HairlineFadeTransitionsBuilder(),
        TargetPlatform.fuchsia: _HairlineFadeTransitionsBuilder(),
      },
    ),
  );
}

class _ReducedMotionTransitionsBuilder extends PageTransitionsBuilder {
  const _ReducedMotionTransitionsBuilder(this.delegate);

  final PageTransitionsBuilder delegate;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return delegate.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}

class _HairlineFadeTransitionsBuilder extends PageTransitionsBuilder {
  const _HairlineFadeTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: CurveTween(curve: Curves.easeOut).animate(animation),
      child: child,
    );
  }
}
