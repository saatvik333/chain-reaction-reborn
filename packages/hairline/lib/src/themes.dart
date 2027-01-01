import 'palette.dart';

import 'rules.dart';

/// Built-in themes plus lookup by name (`Themes` in the Java library).
///
/// Wallpaper (Material You) is Android 12+ only in the Java library. This
/// package exposes the six built-ins; a host can append a wallpaper palette
/// constructed from platform colours.
///
/// Every palette returned here is selectable. There is no owned, locked, or
/// purchase check.
abstract final class HairlineThemes {
  /// Always true: themes are never gated.
  static const bool ungated = HairlineRules.themesUngated;

  static List<HairlinePalette> get builtIn => HairlinePalettes.builtIn;

  /// Index of the theme called [name]; 0 when there is none.
  static int indexOf(List<HairlinePalette> themes, String name) {
    for (var i = 0; i < themes.length; i++) {
      if (themes[i].name == name) return i;
    }
    return 0;
  }

  /// Built-ins, optionally followed by [wallpaper].
  static List<HairlinePalette> all({HairlinePalette? wallpaper}) {
    if (wallpaper == null) return List<HairlinePalette>.of(builtIn);
    return [...builtIn, wallpaper];
  }

  /// High-contrast copies of [themes], same names.
  static List<HairlinePalette> contrasted(List<HairlinePalette> themes) => [
    for (final t in themes) t.contrasted(),
  ];
}
