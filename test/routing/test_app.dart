import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/repositories/game_repository.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/settings/domain/repositories/settings_repository.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/main.dart';
import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/settings/fake_settings_repository.dart';

/// In-memory [GameRepository] holding at most one save.
class FakeGameRepository implements GameRepository {
  GameState? saved;

  @override
  Future<void> saveGame(GameState state) async => saved = state;

  @override
  GameState? loadGame() => saved;

  @override
  Future<void> clearGame() async => saved = null;
}

/// Pumps the real [MainApp] (real router and theme) on in-memory storage.
Future<ProviderContainer> pumpMainApp(
  WidgetTester tester, {
  Size viewSize = const Size(400, 900),
  SettingsRepository? settings,
  List<Override> overrides = const [],
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = viewSize;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        settingsRepositoryProvider.overrideWithValue(
          settings ?? FakeSettingsRepository(),
        ),
        gameRepositoryProvider.overrideWithValue(FakeGameRepository()),
        ...overrides,
      ],
      child: const MainApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return ProviderScope.containerOf(tester.element(find.byType(MainApp)));
}

/// Lets a page transition finish.
Future<void> finishTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}
