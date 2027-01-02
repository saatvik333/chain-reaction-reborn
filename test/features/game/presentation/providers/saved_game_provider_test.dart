import 'package:chain_reaction/features/game/data/repositories/game_repository_impl.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game_fakes.dart';

void main() {
  late SharedPreferences prefs;
  late GameState saved;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    saved = const GameRules()
        .initializeGame(
          [human(1), human(2)],
          gridSize: 'small',
          startTime: DateTime(2025),
        )
        .copyWith(totalMoves: 1);
  });

  /// A container reading the save through the real repository.
  ProviderContainer containerOnPrefs() {
    final container = ProviderContainer(
      overrides: [
        gameRepositoryProvider.overrideWithValue(GameRepositoryImpl(prefs)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('the saved game is there on the first read, so the first frame can '
      'offer it', () async {
    await GameRepositoryImpl(prefs).saveGame(saved);

    // No await between creating the container and reading it.
    expect(containerOnPrefs().read(savedGameProvider), saved);
  });

  test('a 0-move untouched board is not offered', () async {
    await GameRepositoryImpl(prefs).saveGame(saved.copyWith(totalMoves: 0));

    expect(containerOnPrefs().read(savedGameProvider), isNull);
  });

  test('a finished game is not offered', () async {
    await GameRepositoryImpl(
      prefs,
    ).saveGame(saved.copyWith(isGameOver: true, winner: human(1)));

    expect(containerOnPrefs().read(savedGameProvider), isNull);
  });
}
