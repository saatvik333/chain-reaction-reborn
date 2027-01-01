import 'dart:convert';

import 'package:chain_reaction/features/settings/domain/repositories/settings_repository.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

/// Implementation of [SettingsRepository] using [SharedPreferences].
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._prefs);
  final SharedPreferences _prefs;

  static const String _keyThemeMode = 'themeMode';

  /// Boolean written by versions that only had a dark-mode switch.
  static const String _legacyKeyDarkMode = 'isDarkMode';

  static const String _keyHapticOn = 'isHapticOn';
  static const String _keyThemeName = 'themeName';
  static const String _keyAtomRotationOn = 'isAtomRotationOn';
  static const String _keyAtomVibrationOn = 'isAtomVibrationOn';
  static const String _keyCellHighlightOn = 'isCellHighlightOn';
  static const String _keyAtomBreathingOn = 'isAtomBreathingOn';
  static const String _keyPlayerNames = 'playerNames';

  @override
  ThemeMode? getThemeMode() {
    final stored = _prefs.getString(_keyThemeMode);
    for (final mode in ThemeMode.values) {
      if (mode.name == stored) return mode;
    }
    final legacyDark = _prefs.getBool(_legacyKeyDarkMode);
    if (legacyDark == null) return null;
    return legacyDark ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Future<void> setThemeMode(ThemeMode value) async {
    await _prefs.setString(_keyThemeMode, value.name);
    await _prefs.remove(_legacyKeyDarkMode);
  }

  @override
  bool? getHapticOn() => _prefs.getBool(_keyHapticOn);

  @override
  Future<void> setHapticOn({required bool value}) async {
    await _prefs.setBool(_keyHapticOn, value);
  }

  @override
  String? getThemeName() => _prefs.getString(_keyThemeName);

  @override
  Future<void> setThemeName(String value) async {
    await _prefs.setString(_keyThemeName, value);
  }

  @override
  bool? getAtomRotationOn() => _prefs.getBool(_keyAtomRotationOn);

  @override
  Future<void> setAtomRotationOn({required bool value}) async {
    await _prefs.setBool(_keyAtomRotationOn, value);
  }

  @override
  bool? getAtomVibrationOn() => _prefs.getBool(_keyAtomVibrationOn);

  @override
  Future<void> setAtomVibrationOn({required bool value}) async {
    await _prefs.setBool(_keyAtomVibrationOn, value);
  }

  @override
  bool? getCellHighlightOn() => _prefs.getBool(_keyCellHighlightOn);

  @override
  Future<void> setCellHighlightOn({required bool value}) async {
    await _prefs.setBool(_keyCellHighlightOn, value);
  }

  @override
  bool? getAtomBreathingOn() => _prefs.getBool(_keyAtomBreathingOn);

  @override
  Future<void> setAtomBreathingOn({required bool value}) async {
    await _prefs.setBool(_keyAtomBreathingOn, value);
  }

  @override
  Map<int, String> getPlayerNames() {
    final stored = _prefs.getString(_keyPlayerNames);
    if (stored == null) return const {};
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! Map<String, dynamic>) return const {};
      return {
        for (final MapEntry(:key, :value) in decoded.entries)
          if ((int.tryParse(key), value) case (
            final int index,
            final String name,
          ))
            index: name,
      };
    } on FormatException {
      return const {};
    }
  }

  @override
  Future<void> setPlayerNames(Map<int, String> names) async {
    if (names.isEmpty) {
      await _prefs.remove(_keyPlayerNames);
      return;
    }
    await _prefs.setString(
      _keyPlayerNames,
      jsonEncode({
        for (final MapEntry(:key, :value) in names.entries) '$key': value,
      }),
    );
  }

  @override
  Future<void> clearSettings() async {
    await Future.wait([
      _prefs.remove(_keyThemeMode),
      _prefs.remove(_legacyKeyDarkMode),
      _prefs.remove(_keyHapticOn),
      _prefs.remove(_keyThemeName),
      _prefs.remove(_keyAtomRotationOn),
      _prefs.remove(_keyAtomVibrationOn),
      _prefs.remove(_keyCellHighlightOn),
      _prefs.remove(_keyAtomBreathingOn),
      _prefs.remove(_keyPlayerNames),
    ]);
  }
}
