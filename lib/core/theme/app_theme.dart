import 'package:chain_reaction/core/design/palette.dart';
import 'package:flutter/material.dart';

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
    this.productId,
  });
  final String name;

  // Mode-specific colors
  final Color bgDark;
  final Color bgLight;
  final Color fgDark;
  final Color fgLight;

  final AccentColors darkAccents;
  final AccentColors lightAccents;

  /// The interface accent; see [palette].
  final AccentRole accentRole;

  /// Store product ID that unlocks this theme; `null` for free themes.
  final String? productId;

  bool get isPremium => productId != null;

  /// Accent colours for the given mode.
  AccentColors accents({required bool isDark}) =>
      isDark ? darkAccents : lightAccents;

  /// The interface colour tokens for one mode: this theme's canvas and text,
  /// [accentRole] as the accent, and dim, line and the accent's text and
  /// stroke variants derived to keep contrast.
  Palette palette({required bool isDark}) {
    final a = accents(isDark: isDark);
    final fgColor = fg(isDark: isDark);
    return Palette.derive(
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

  /// Get player colors list (fg as first player, then accent colors)
  List<Color> playerColors({required bool isDark}) => [
    fg(isDark: isDark),
    ...accents(isDark: isDark).all,
  ];
}

/// All available themes in the application.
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
    productId: 'theme_earthy',
  );

  /// Soft pastels; the light variants are deepened to stay visible on cream.
  static const AppTheme pastel = AppTheme(
    name: 'Pastel',
    bgDark: Color(0xFF262626),
    bgLight: Color(0xFFFFFDF5),
    fgDark: Color(0xFFF5F5F5),
    fgLight: Color(0xFF404040),
    darkAccents: AccentColors(
      red: Color(0xFFFF6961),
      green: Color(0xFF77DD77),
      yellow: Color(0xFFFDFD96),
      blue: Color(0xFF84B6F4),
      purple: Color(0xFFB39EB5),
      aqua: Color(0xFF76D7C4),
      orange: Color(0xFFFFB347),
    ),
    lightAccents: AccentColors(
      red: Color(0xFFFF4A40),
      green: Color(0xFF28A228),
      yellow: Color(0xFF919103),
      blue: Color(0xFF408EEE),
      purple: Color(0xFF9F84A1),
      aqua: Color(0xFF2E9D87),
      orange: Color(0xFFCC7800),
    ),
    accentRole: AccentRole.blue,
    productId: 'theme_pastel',
  );

  /// Pure black and white with saturated arcade primaries.
  static const AppTheme amoled = AppTheme(
    name: 'Amoled',
    bgDark: Color(0xFF000000),
    bgLight: Color(0xFFFFFFFF),
    fgDark: Color(0xFFFFFFFF),
    fgLight: Color(0xFF000000),
    darkAccents: AccentColors(
      red: Color(0xFFFF0000),
      green: Color(0xFF00FF00),
      yellow: Color(0xFFFFFF00),
      blue: Color(0xFF3D3DFF),
      purple: Color(0xFFAB00AB),
      aqua: Color(0xFF00FFFF),
      orange: Color(0xFFFFA500),
    ),
    lightAccents: AccentColors(
      red: Color(0xFFFF0000),
      green: Color(0xFF00A600),
      yellow: Color(0xFF919100),
      blue: Color(0xFF0000FF),
      purple: Color(0xFF800080),
      aqua: Color(0xFF009E9E),
      orange: Color(0xFFC47F00),
    ),
    accentRole: AccentRole.aqua,
    productId: 'theme_amoled',
  );

  /// List of all available themes.
  static const List<AppTheme> all = [defaultTheme, earthy, pastel, amoled];
}
