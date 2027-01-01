import 'package:chain_reaction/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/material.dart' show ThemeMode;

/// In-memory [SettingsRepository] for tests; fields hold the stored values.
class FakeSettingsRepository implements SettingsRepository {
  ThemeMode? themeMode;
  bool? hapticOn;
  String? themeName;
  bool? atomRotationOn;
  bool? atomVibrationOn;
  bool? cellHighlightOn;
  bool? atomBreathingOn;
  Map<int, String> playerNames = {};

  @override
  ThemeMode? getThemeMode() => themeMode;

  @override
  Future<void> setThemeMode(ThemeMode value) async => themeMode = value;

  @override
  bool? getHapticOn() => hapticOn;

  @override
  Future<void> setHapticOn({required bool value}) async => hapticOn = value;

  @override
  String? getThemeName() => themeName;

  @override
  Future<void> setThemeName(String value) async => themeName = value;

  @override
  bool? getAtomRotationOn() => atomRotationOn;

  @override
  Future<void> setAtomRotationOn({required bool value}) async =>
      atomRotationOn = value;

  @override
  bool? getAtomVibrationOn() => atomVibrationOn;

  @override
  Future<void> setAtomVibrationOn({required bool value}) async =>
      atomVibrationOn = value;

  @override
  bool? getCellHighlightOn() => cellHighlightOn;

  @override
  Future<void> setCellHighlightOn({required bool value}) async =>
      cellHighlightOn = value;

  @override
  bool? getAtomBreathingOn() => atomBreathingOn;

  @override
  Future<void> setAtomBreathingOn({required bool value}) async =>
      atomBreathingOn = value;

  @override
  Map<int, String> getPlayerNames() => playerNames;

  @override
  Future<void> setPlayerNames(Map<int, String> names) async =>
      playerNames = Map.of(names);

  @override
  Future<void> clearSettings() async {
    themeMode = null;
    hapticOn = null;
    themeName = null;
    atomRotationOn = null;
    atomVibrationOn = null;
    cellHighlightOn = null;
    atomBreathingOn = null;
    playerNames = {};
  }
}
