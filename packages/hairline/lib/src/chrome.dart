import 'dart:ui';

import 'package:flutter/services.dart';

import 'palette.dart';

/// System-bar style for a palette (`Chrome.theme`): dark icons on light themes.
SystemUiOverlayStyle hairlineOverlayStyle(HairlinePalette palette) {
  final lightIcons = palette.dark;
  return SystemUiOverlayStyle(
    statusBarColor: const Color(0x00000000),
    statusBarIconBrightness: lightIcons ? Brightness.light : Brightness.dark,
    statusBarBrightness: palette.dark ? Brightness.dark : Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarColor: const Color(0x00000000),
    systemNavigationBarIconBrightness: lightIcons
        ? Brightness.light
        : Brightness.dark,
    systemNavigationBarContrastEnforced: false,
  );
}
