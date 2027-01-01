import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(SettingsRepositoryImpl, SharedPreferences)> _create(
  Map<String, Object> stored,
) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  return (SettingsRepositoryImpl(prefs), prefs);
}

void main() {
  group('theme mode', () {
    test('is null until the user chooses one', () async {
      final (repository, _) = await _create({});
      expect(repository.getThemeMode(), isNull);
    });

    test('round-trips every mode', () async {
      final (repository, _) = await _create({});
      for (final mode in ThemeMode.values) {
        await repository.setThemeMode(mode);
        expect(repository.getThemeMode(), mode);
      }
    });

    test('migrates the old dark-mode switch', () async {
      final (dark, _) = await _create({'isDarkMode': true});
      expect(dark.getThemeMode(), ThemeMode.dark);

      final (light, _) = await _create({'isDarkMode': false});
      expect(light.getThemeMode(), ThemeMode.light);
    });

    test(
      'a saved mode wins over the old switch, which is then removed',
      () async {
        final (repository, prefs) = await _create({'isDarkMode': true});

        await repository.setThemeMode(ThemeMode.system);

        expect(repository.getThemeMode(), ThemeMode.system);
        expect(prefs.containsKey('isDarkMode'), isFalse);
      },
    );

    test('an unknown stored value falls back to the old switch', () async {
      final (repository, _) = await _create({
        'themeMode': 'sepia',
        'isDarkMode': false,
      });
      expect(repository.getThemeMode(), ThemeMode.light);
    });
  });

  group('player names', () {
    test('round-trip, and an empty map removes them', () async {
      final (repository, prefs) = await _create({});
      expect(repository.getPlayerNames(), isEmpty);

      await repository.setPlayerNames({1: 'Ada', 3: 'Grace'});
      expect(repository.getPlayerNames(), {1: 'Ada', 3: 'Grace'});

      await repository.setPlayerNames({});
      expect(prefs.containsKey('playerNames'), isFalse);
    });

    test('unreadable data loads as no names', () async {
      for (final stored in ['not json', '[1, 2]', '{"x": "Ada", "2": 7}']) {
        final (repository, _) = await _create({'playerNames': stored});
        expect(repository.getPlayerNames(), isEmpty, reason: stored);
      }
    });

    test('survive a restart and reset clears them', () async {
      final (_, prefs) = await _create({});
      ProviderContainer launch() => ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );

      final first = launch();
      first.read(playerNamesProvider.notifier).updateName(2, '  Lovelace  ');
      await pumpEventQueue();
      first.dispose();

      final second = launch();
      expect(second.read(playerNamesProvider).names, {2: 'Lovelace'});
      second.read(playerNamesProvider.notifier).resetNames();
      await pumpEventQueue();
      second.dispose();

      final third = launch();
      expect(third.read(playerNamesProvider).names, isEmpty);
      third.dispose();
    });
  });

  test('clearSettings removes the mode and the old switch', () async {
    final (repository, prefs) = await _create({
      'themeMode': 'dark',
      'isDarkMode': true,
      'isHapticOn': false,
      'themeName': 'Earthy',
    });

    await repository.clearSettings();

    expect(prefs.getKeys(), isEmpty);
  });
}
