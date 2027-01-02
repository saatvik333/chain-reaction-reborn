import 'package:chain_reaction/core/theme/palette_derive.dart';
import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// Which colour a theme uses as its one accent: the colour of what is on,
/// chosen or live in the interface (never a player's colour on the board).
enum AccentRole { fg, yellow, blue, aqua }

/// The seven accent colours of a theme for one brightness.
///
/// Every accent keeps at least 3:1 contrast against the background of the
/// mode it belongs to, so orbs stay visible.
@immutable
class AccentColors {
  const AccentColors({
    required this.red,
    required this.green,
    required this.yellow,
    required this.blue,
    required this.purple,
    required this.aqua,
    required this.orange,
  });

  final Color red;
  final Color green;
  final Color yellow;
  final Color blue;
  final Color purple;
  final Color aqua;
  final Color orange;

  /// Accents in player order (players 2 to 8).
  List<Color> get all => [red, green, yellow, blue, purple, aqua, orange];
}

/// Represents a complete color theme for the application.
///
/// Each theme defines a background and foreground per mode plus seven accent
/// colours per mode. The accents are tuned per mode (same hue, adjusted
/// lightness) so they stay legible on both backgrounds.
class AppTheme {
  const AppTheme({
    required this.name,
    required this.bgDark,
    required this.bgLight,
    required this.fgDark,
    required this.fgLight,
    required this.darkAccents,
    required this.lightAccents,
    this.accentRole = AccentRole.fg,
    this.hairlineDark,
    this.hairlineLight,
  });

  /// A Hairline built-in: the native mode keeps [native]'s tokens exactly.
  /// The other mode is a companion canvas with the same accent, so System,
  /// Light, and Dark still work.
  factory AppTheme.fromHairline(HairlinePalette native) {
    final otherIsDark = !native.dark;
    // Companion canvas: invert the native pair so Light and Dark stay readable.
    final otherBg = native.dark
        ? Color.lerp(native.fg, const Color(0xFFFFFFFF), 0.42)!
        : Color.lerp(native.fg, const Color(0xFF000000), 0.45)!;
    final otherFg = native.bg;
    var accent = native.accent;
    for (var i = 1; i <= 50 && contrast(accent, otherBg) < 3; i++) {
      accent = Color.lerp(native.accent, otherFg, i / 50)!;
    }
    final companion = deriveHairlinePalette(
      name: native.name,
      dark: otherIsDark,
      bg: otherBg,
      fg: otherFg,
      accent: accent,
      onAccent: native.onAccent,
    );
    return AppTheme(
      name: native.name,
      bgDark: native.dark ? native.bg : companion.bg,
      bgLight: native.dark ? companion.bg : native.bg,
      fgDark: native.dark ? native.fg : companion.fg,
      fgLight: native.dark ? companion.fg : native.fg,
      darkAccents: _hairlineBoard(native.name, dark: true),
      lightAccents: _hairlineBoard(native.name, dark: false),
      hairlineDark: native.dark ? native : companion,
      hairlineLight: native.dark ? companion : native,
    );
  }

  final String name;

  /// Exact Hairline tokens for dark mode, when this theme comes from Hairline.
  final HairlinePalette? hairlineDark;

  /// Exact Hairline tokens for light mode, when this theme comes from Hairline.
  final HairlinePalette? hairlineLight;

  // Mode-specific colors
  final Color bgDark;
  final Color bgLight;
  final Color fgDark;
  final Color fgLight;

  final AccentColors darkAccents;
  final AccentColors lightAccents;

  /// The interface accent; see [palette].
  final AccentRole accentRole;

  /// Accent colours for the given mode.
  AccentColors accents({required bool isDark}) =>
      isDark ? darkAccents : lightAccents;

  /// The Hairline colour tokens for one mode: this theme's canvas and text,
  /// [accentRole] as the accent, and dim, line and the accent's text and
  /// stroke variants derived to keep contrast.
  HairlinePalette palette({required bool isDark}) {
    final exact = isDark ? hairlineDark : hairlineLight;
    if (exact != null) return exact;
    final a = accents(isDark: isDark);
    final fgColor = fg(isDark: isDark);
    return deriveHairlinePalette(
      name: name,
      dark: isDark,
      bg: bg(isDark: isDark),
      fg: fgColor,
      accent: switch (accentRole) {
        AccentRole.fg => fgColor,
        AccentRole.yellow => a.yellow,
        AccentRole.blue => a.blue,
        AccentRole.aqua => a.aqua,
      },
    );
  }

  /// Get background color based on dark mode
  Color bg({required bool isDark}) => isDark ? bgDark : bgLight;

  /// Get foreground/text color based on dark mode
  Color fg({required bool isDark}) => isDark ? fgDark : fgLight;

  /// Get player colors list (fg as first player, then accent colors).
  /// Hairline companions lift any orb that would fall under 3:1 on the canvas.
  List<Color> playerColors({required bool isDark}) {
    final canvas = bg(isDark: isDark);
    Color visible(Color color) {
      if (contrast(color, canvas) >= 3) return color;
      final pole =
          contrast(const Color(0xFFFFFFFF), canvas) >=
              contrast(const Color(0xFF000000), canvas)
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF000000);
      var out = color;
      for (var i = 1; i <= 50 && contrast(out, canvas) < 3; i++) {
        out = Color.lerp(color, pole, i / 50)!;
      }
      return out;
    }

    return [
      visible(fg(isDark: isDark)),
      for (final color in accents(isDark: isDark).all) visible(color),
    ];
  }
}

/// All available themes. Every pack is free to select.
class AppThemes {
  static const AppTheme defaultTheme = AppTheme(
    name: 'Default',
    bgDark: Color(0xFF151515),
    bgLight: Color(0xFFF5F5F5),
    fgDark: Color(0xFFEEEEEE),
    fgLight: Color(0xFF1A1A1A),
    darkAccents: AccentColors(
      red: Color(0xFFD32F2F),
      green: Color(0xFF388E3C),
      yellow: Color(0xFFFBC02D),
      blue: Color(0xFF1976D2),
      purple: Color(0xFFA52FD7),
      aqua: Color(0xFF00ACC1),
      orange: Color(0xFFF57C00),
    ),
    lightAccents: AccentColors(
      red: Color(0xFFD32F2F),
      green: Color(0xFF388E3C),
      yellow: Color(0xFFAF7E03),
      blue: Color(0xFF1976D2),
      purple: Color(0xFF7B1FA2),
      aqua: Color(0xFF0095A7),
      orange: Color(0xFFD46B00),
    ),
  );

  /// Gruvbox-inspired earth tones.
  static const AppTheme earthy = AppTheme(
    name: 'Earthy',
    bgDark: Color(0xFF282828),
    bgLight: Color(0xFFFBF1C7),
    fgDark: Color(0xFFEBDBB2),
    fgLight: Color(0xFF3C3836),
    darkAccents: AccentColors(
      red: Color(0xFFE34039),
      green: Color(0xFF98971A),
      yellow: Color(0xFFD79921),
      blue: Color(0xFF46878A),
      purple: Color(0xFFB26487),
      aqua: Color(0xFF689D6A),
      orange: Color(0xFFD65D0E),
    ),
    lightAccents: AccentColors(
      red: Color(0xFFCC241D),
      green: Color(0xFF898817),
      yellow: Color(0xFFAD7B1B),
      blue: Color(0xFF458588),
      purple: Color(0xFFB16286),
      aqua: Color(0xFF5E9060),
      orange: Color(0xFFD65D0E),
    ),
    accentRole: AccentRole.yellow,
  );

  /// Hairline built-ins, in the order `Palette.BUILT_IN` shows them.
  static final AppTheme aurum = AppTheme.fromHairline(HairlinePalettes.aurum);
  static final AppTheme ambra = AppTheme.fromHairline(HairlinePalettes.ambra);
  static final AppTheme rosa = AppTheme.fromHairline(HairlinePalettes.rosa);
  static final AppTheme celeste = AppTheme.fromHairline(
    HairlinePalettes.celeste,
  );
  static final AppTheme salvia = AppTheme.fromHairline(HairlinePalettes.salvia);
  static final AppTheme notte = AppTheme.fromHairline(HairlinePalettes.notte);

  /// Kept themes: two game packs with distinct boards, then the six original
  /// Hairline palettes. Pastel sat too close to the light Hairline canvases,
  /// and Amoled sat too close to Notte.
  static final List<AppTheme> all = [
    defaultTheme,
    earthy,
    aurum,
    ambra,
    rosa,
    celeste,
    salvia,
    notte,
  ];

  static AppTheme byName(String? name) =>
      all.firstWhere((t) => t.name == name, orElse: () => defaultTheme);
}

/// Board colours for a Hairline theme. Hues stay far apart so eight seats
/// read as different players; each set is tinted toward that palette.
AccentColors _hairlineBoard(String name, {required bool dark}) {
  return switch ((name, dark)) {
    ('Aurum', true) => const AccentColors(
      red: Color(0xFFE07060),
      green: Color(0xFF8FA35A),
      yellow: Color(0xFFE0C36A),
      blue: Color(0xFF6A93B5),
      purple: Color(0xFFB07A9A),
      aqua: Color(0xFF5AA8A0),
      orange: Color(0xFFD4894A),
    ),
    ('Aurum', false) => const AccentColors(
      red: Color(0xFFB54438),
      green: Color(0xFF5C7228),
      yellow: Color(0xFF8A6A12),
      blue: Color(0xFF2F5F82),
      purple: Color(0xFF7A4468),
      aqua: Color(0xFF1F6E68),
      orange: Color(0xFFA85A18),
    ),
    ('Ambra', true) => const AccentColors(
      red: Color(0xFFFF6B4A),
      green: Color(0xFF7CB342),
      yellow: Color(0xFFFFC14A),
      blue: Color(0xFF4A8FCF),
      purple: Color(0xFFC46BB0),
      aqua: Color(0xFF3CB8B0),
      orange: Color(0xFFFF8A2A),
    ),
    ('Ambra', false) => const AccentColors(
      red: Color(0xFFB71C1C),
      green: Color(0xFF4E7A18),
      yellow: Color(0xFF9A6A00),
      blue: Color(0xFF1E5A96),
      purple: Color(0xFF8A3878),
      aqua: Color(0xFF0E6E68),
      orange: Color(0xFFE65100),
    ),
    ('Rosa', true) => const AccentColors(
      red: Color(0xFFFF7A86),
      green: Color(0xFF7DCEA0),
      yellow: Color(0xFFF0C36A),
      blue: Color(0xFF7AA2D6),
      purple: Color(0xFFD08AB8),
      aqua: Color(0xFF6EC4C0),
      orange: Color(0xFFE89A6A),
    ),
    ('Rosa', false) => const AccentColors(
      red: Color(0xFFC43A4A),
      green: Color(0xFF2F7A52),
      yellow: Color(0xFF8A6410),
      blue: Color(0xFF2F5F96),
      purple: Color(0xFF8A3A72),
      aqua: Color(0xFF1F6E6A),
      orange: Color(0xFFB85A28),
    ),
    ('Celeste', true) => const AccentColors(
      red: Color(0xFFE08080),
      green: Color(0xFF6FBF9A),
      yellow: Color(0xFFD4C06A),
      blue: Color(0xFF6AA8D8),
      purple: Color(0xFF9A8AD0),
      aqua: Color(0xFF5AB8C8),
      orange: Color(0xFFD49868),
    ),
    ('Celeste', false) => const AccentColors(
      red: Color(0xFFB04040),
      green: Color(0xFF2A6E52),
      yellow: Color(0xFF7A6810),
      blue: Color(0xFF2A6494),
      purple: Color(0xFF4A3E8A),
      aqua: Color(0xFF1A6878),
      orange: Color(0xFFA05820),
    ),
    ('Salvia', true) => const AccentColors(
      red: Color(0xFFD88870),
      green: Color(0xFF8FBF6A),
      yellow: Color(0xFFD4C46A),
      blue: Color(0xFF6AA3D8),
      purple: Color(0xFFA888A0),
      aqua: Color(0xFF4EC4B8),
      orange: Color(0xFFC89858),
    ),
    ('Salvia', false) => const AccentColors(
      red: Color(0xFFA04430),
      green: Color(0xFF3E6E28),
      yellow: Color(0xFF6B5A00),
      blue: Color(0xFF1565C0),
      purple: Color(0xFF6A4468),
      aqua: Color(0xFF00838F),
      orange: Color(0xFFC44A00),
    ),
    ('Notte', true) => const AccentColors(
      red: Color(0xFFFF5A5A),
      green: Color(0xFF5AD67A),
      yellow: Color(0xFFFFE066),
      blue: Color(0xFF5A9BFF),
      purple: Color(0xFFC07AFF),
      aqua: Color(0xFF4AD6D6),
      orange: Color(0xFFFFA04A),
    ),
    _ => const AccentColors(
      red: Color(0xFFC62828),
      green: Color(0xFF2E7D32),
      yellow: Color(0xFF8A6D00),
      blue: Color(0xFF1565C0),
      purple: Color(0xFF6A1B9A),
      aqua: Color(0xFF00838F),
      orange: Color(0xFFEF6C00),
    ),
  };
}
