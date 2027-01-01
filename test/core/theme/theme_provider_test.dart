import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/settings/fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;
  late ProviderContainer container;

  ThemeNotifier notifier() => container.read(themeProvider.notifier);
  ThemeState state() => container.read(themeProvider);

  /// Creates the container and waits for the async settings load.
  Future<void> start() async {
    container = ProviderContainer(
      overrides: [settingsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    container.listen(themeProvider, (_, _) {});
    await pumpEventQueue();
  }

  setUp(() => repository = FakeSettingsRepository());

  group('theme mode', () {
    test('defaults to following the system', () async {
      await start();
      expect(state().themeMode, ThemeMode.system);
    });

    test('restores the saved mode and colour theme', () async {
      repository
        ..themeMode = ThemeMode.light
        ..themeName = AppThemes.amoled.name;
      await start();

      expect(state().themeMode, ThemeMode.light);
      expect(state().isDarkMode, isFalse);
      expect(state().currentTheme, AppThemes.amoled);
    });

    test('setThemeMode resolves and persists the choice', () async {
      await start();

      notifier().setThemeMode(ThemeMode.dark);
      expect(state().isDarkMode, isTrue);
      expect(repository.themeMode, ThemeMode.dark);

      notifier().setThemeMode(ThemeMode.light);
      expect(state().isDarkMode, isFalse);
      expect(repository.themeMode, ThemeMode.light);
    });

    test('follows the OS brightness while on system', () async {
      await start();

      notifier().syncPlatformBrightness(Brightness.dark);
      expect(state().isDarkMode, isTrue);

      notifier().syncPlatformBrightness(Brightness.light);
      expect(state().isDarkMode, isFalse);
    });

    test('ignores the OS brightness once the user picked a mode', () async {
      await start();

      notifier()
        ..setThemeMode(ThemeMode.light)
        ..syncPlatformBrightness(Brightness.dark);
      expect(state().isDarkMode, isFalse);

      // Going back to the system picks up the brightness seen meanwhile.
      notifier().setThemeMode(ThemeMode.system);
      expect(state().isDarkMode, isTrue);
    });
  });

  group('palette', () {
    test('tracks the resolved mode', () async {
      await start();

      notifier().setThemeMode(ThemeMode.dark);
      expect(state().palette, AppThemes.defaultTheme.palette(isDark: true));
      notifier().setThemeMode(ThemeMode.light);
      expect(state().palette, AppThemes.defaultTheme.palette(isDark: false));
    });
  });

  group('rebuilds', () {
    test('invalidating the provider builds again without throwing', () async {
      await start();
      notifier().setThemeMode(ThemeMode.dark);

      container.invalidate(themeProvider);
      await pumpEventQueue();

      // Reloaded from the repository, which still has the saved choice.
      expect(state().themeMode, ThemeMode.dark);
    });
  });

  group('resetSettings', () {
    test('restores defaults but keeps the colour theme', () async {
      await start();
      notifier()
        ..setTheme(AppThemes.pastel)
        ..setThemeMode(ThemeMode.dark)
        ..setHapticOn(value: false)
        ..setAtomRotationOn(value: false)
        ..setAtomVibrationOn(value: false)
        ..setAtomBreathingOn(value: false)
        ..setCellHighlightOn(value: false);

      await notifier().resetSettings();

      expect(state().currentTheme, AppThemes.pastel);
      expect(state().themeMode, ThemeMode.system);
      expect(state().isHapticOn, isTrue);
      expect(state().isAtomRotationOn, isTrue);
      expect(state().isAtomVibrationOn, isTrue);
      expect(state().isAtomBreathingOn, isTrue);
      expect(state().isCellHighlightOn, isTrue);
      expect(repository.themeName, AppThemes.pastel.name);
      expect(repository.themeMode, isNull);
    });
  });
}
