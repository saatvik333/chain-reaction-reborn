import 'dart:async';
import 'dart:ui';

import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/features/settings/domain/repositories/settings_repository.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairline/hairline.dart';

/// Immutable state for theme settings.
@immutable
class ThemeState {
  const ThemeState({
    required this.currentTheme,
    this.themeMode = ThemeMode.system,
    this.isDarkMode = true,
    this.isHapticOn = true,
    this.isAtomRotationOn = true,
    this.isAtomVibrationOn = true,
    this.isAtomBreathingOn = true,
    this.isCellHighlightOn = true,
  });
  final AppTheme currentTheme;

  /// The user's choice: follow the OS, always light, or always dark.
  final ThemeMode themeMode;

  /// [themeMode] resolved against the OS brightness.
  final bool isDarkMode;

  final bool isHapticOn;
  final bool isAtomRotationOn;
  final bool isAtomVibrationOn;
  final bool isAtomBreathingOn;
  final bool isCellHighlightOn;

  /// The Hairline colour tokens for the current theme and mode.
  HairlinePalette get palette => currentTheme.palette(isDark: isDarkMode);

  Color get bg => currentTheme.bg(isDark: isDarkMode);
  Color get fg => currentTheme.fg(isDark: isDarkMode);

  /// Player colours in seat order: game content, never interface chrome.
  List<Color> get playerColors => currentTheme.playerColors(isDark: isDarkMode);

  /// Get a player color by index (1-indexed).
  Color getPlayerColor(int playerIndex) {
    if (playerIndex <= 0 || playerColors.isEmpty) return Colors.transparent;
    return playerColors[(playerIndex - 1) % playerColors.length];
  }

  /// Palettes for every theme in the current mode, for Hairline swatches.
  List<HairlinePalette> get swatchPalettes => [
    for (final theme in AppThemes.all) theme.palette(isDark: isDarkMode),
  ];

  ThemeState copyWith({
    AppTheme? currentTheme,
    ThemeMode? themeMode,
    bool? isDarkMode,
    bool? isHapticOn,
    bool? isAtomRotationOn,
    bool? isAtomVibrationOn,
    bool? isAtomBreathingOn,
    bool? isCellHighlightOn,
  }) {
    return ThemeState(
      currentTheme: currentTheme ?? this.currentTheme,
      themeMode: themeMode ?? this.themeMode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isHapticOn: isHapticOn ?? this.isHapticOn,
      isAtomRotationOn: isAtomRotationOn ?? this.isAtomRotationOn,
      isAtomVibrationOn: isAtomVibrationOn ?? this.isAtomVibrationOn,
      isAtomBreathingOn: isAtomBreathingOn ?? this.isAtomBreathingOn,
      isCellHighlightOn: isCellHighlightOn ?? this.isCellHighlightOn,
    );
  }
}

/// Notifier for managing theme state.
class ThemeNotifier extends Notifier<ThemeState> {
  Brightness _platformBrightness =
      PlatformDispatcher.instance.platformBrightness;

  SettingsRepository get _repository => ref.read(settingsRepositoryProvider);

  @override
  ThemeState build() => _load();

  bool _resolveDark(ThemeMode mode) => switch (mode) {
    ThemeMode.system => _platformBrightness == Brightness.dark,
    ThemeMode.light => false,
    ThemeMode.dark => true,
  };

  /// The saved settings, read synchronously so the first frame already has
  /// the user's theme.
  ThemeState _load() {
    final repository = _repository;
    final themeMode = repository.getThemeMode() ?? ThemeMode.system;
    return ThemeState(
      currentTheme: AppThemes.byName(repository.getThemeName()),
      themeMode: themeMode,
      isDarkMode: _resolveDark(themeMode),
      isHapticOn: repository.getHapticOn() ?? true,
      isAtomRotationOn: repository.getAtomRotationOn() ?? true,
      isAtomVibrationOn: repository.getAtomVibrationOn() ?? true,
      isAtomBreathingOn: repository.getAtomBreathingOn() ?? true,
      isCellHighlightOn: repository.getCellHighlightOn() ?? true,
    );
  }

  /// Records the OS brightness; re-resolves the mode when following the OS.
  void syncPlatformBrightness(Brightness brightness) {
    _platformBrightness = brightness;
    if (state.themeMode != ThemeMode.system) return;
    final isDark = brightness == Brightness.dark;
    if (state.isDarkMode != isDark) {
      state = state.copyWith(isDarkMode: isDark);
    }
  }

  /// Sets the current theme. Every pack is free; there is no ownership check.
  void setTheme(AppTheme theme) {
    if (state.currentTheme.name != theme.name) {
      state = state.copyWith(currentTheme: theme);
      unawaited(_repository.setThemeName(theme.name));
    }
  }

  /// Chooses between following the OS, light, and dark.
  void setThemeMode(ThemeMode mode) {
    if (state.themeMode != mode) {
      state = state.copyWith(themeMode: mode, isDarkMode: _resolveDark(mode));
      unawaited(_repository.setThemeMode(mode));
    }
  }

  /// Sets haptic feedback on/off.
  void setHapticOn({required bool value}) {
    if (state.isHapticOn != value) {
      state = state.copyWith(isHapticOn: value);
      unawaited(_repository.setHapticOn(value: value));
    }
  }

  /// Sets orb rotation on/off.
  void setAtomRotationOn({required bool value}) {
    if (state.isAtomRotationOn != value) {
      state = state.copyWith(isAtomRotationOn: value);
      unawaited(_repository.setAtomRotationOn(value: value));
    }
  }

  /// Sets orb shake on/off.
  void setAtomVibrationOn({required bool value}) {
    if (state.isAtomVibrationOn != value) {
      state = state.copyWith(isAtomVibrationOn: value);
      unawaited(_repository.setAtomVibrationOn(value: value));
    }
  }

  /// Sets orb pulse on/off.
  void setAtomBreathingOn({required bool value}) {
    if (state.isAtomBreathingOn != value) {
      state = state.copyWith(isAtomBreathingOn: value);
      unawaited(_repository.setAtomBreathingOn(value: value));
    }
  }

  /// Sets cell highlight on/off.
  void setCellHighlightOn({required bool value}) {
    if (state.isCellHighlightOn != value) {
      state = state.copyWith(isCellHighlightOn: value);
      unawaited(_repository.setCellHighlightOn(value: value));
    }
  }

  /// Resets all settings to defaults, preserving the current color theme.
  Future<void> resetSettings() async {
    final currentThemeName = state.currentTheme.name;
    final repository = _repository;
    await repository.clearSettings();
    await repository.setThemeName(currentThemeName);
    if (!ref.mounted) return;
    state = _load();
  }
}

/// Main theme provider.
final themeProvider = NotifierProvider<ThemeNotifier, ThemeState>(
  ThemeNotifier.new,
);

/// Dark mode state.
final isDarkModeProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider.select((s) => s.isDarkMode));
});

/// Haptic feedback state.
final isHapticOnProvider = Provider<bool>((ref) {
  return ref.watch(themeProvider.select((s) => s.isHapticOn));
});
