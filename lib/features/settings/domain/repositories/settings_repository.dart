import 'package:flutter/material.dart' show ThemeMode;

/// Repository for managing app settings.
///
/// Reads are synchronous (the store is loaded before the app starts), so the
/// first frame already shows the user's theme and choices: nothing changes
/// colour or position after launch.
abstract interface class SettingsRepository {
  /// Loads the saved appearance mode (system, light or dark).
  ///
  /// Returns `null` when the user never chose one.
  ThemeMode? getThemeMode();

  /// Saves the appearance mode.
  Future<void> setThemeMode(ThemeMode value);

  /// Loads the saved haptic feedback preference.
  bool? getHapticOn();

  /// Saves the haptic feedback preference.
  Future<void> setHapticOn({required bool value});

  /// Loads the saved theme name.
  String? getThemeName();

  /// Saves the theme name.
  Future<void> setThemeName(String value);

  /// Loads the saved orb rotation preference.
  bool? getAtomRotationOn();

  /// Saves the orb rotation preference.
  Future<void> setAtomRotationOn({required bool value});

  /// Loads the saved orb shake preference.
  bool? getAtomVibrationOn();

  /// Saves the orb shake preference.
  Future<void> setAtomVibrationOn({required bool value});

  /// Loads the saved cell highlight preference.
  bool? getCellHighlightOn();

  /// Saves the cell highlight preference.
  Future<void> setCellHighlightOn({required bool value});

  /// Loads the saved orb pulse preference.
  bool? getAtomBreathingOn();

  /// Saves the orb pulse preference.
  Future<void> setAtomBreathingOn({required bool value});

  /// Loads custom player names, keyed by 1-based player index.
  Map<int, String> getPlayerNames();

  /// Saves custom player names; an empty map removes them.
  Future<void> setPlayerNames(Map<int, String> names);

  /// Clears all saved settings, restoring defaults.
  Future<void> clearSettings();
}
