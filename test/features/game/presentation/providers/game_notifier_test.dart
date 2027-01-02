import 'dart:async';
import 'dart:math';

import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../settings/fake_settings_repository.dart';
import '../game_fakes.dart';

/// A game on [gridSize] where [orbs] maps (x, y) to (owner, count).
GameState gameWith(
  List<Player> players, {
  String gridSize = 'x_small',
  Map<(int, int), (String, int)> orbs = const {},
  int turnCount = 0,
  int currentPlayerIndex = 0,
}) {
  final game = const GameRules().initializeGame(
    players,
    gridSize: gridSize,
    startTime: DateTime(2025),
  );
  final grid = [
    for (final row in game.grid)
      [
        for (final cell in row)
          switch (orbs[(cell.x, cell.y)]) {
            (final owner, final count) => cell.copyWith(
              ownerId: owner,
              atomCount: count,
            ),
            null => cell,
          },
      ],
  ];
  return game.copyWith(
    grid: grid,
    turnCount: turnCount,
    totalMoves: turnCount,
    currentPlayerIndex: currentPlayerIndex,
  );
}

int orbCount(GameState game) =>
    game.grid.expand((row) => row).fold(0, (sum, cell) => sum + cell.atomCount);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeGameRepository repository;
  late FakeAIService ai;
  late FakeHapticService haptics;
  late RecordingPlaceAtomUseCase placeAtom;
  late FakeSettingsRepository settings;
  late ProviderContainer container;
  late ProviderSubscription<GameState?> subscription;

  GameState? game() => container.read(gameProvider);
  GameNotifier notifier() => container.read(gameProvider.notifier);

  setUp(() {
    repository = FakeGameRepository();
    ai = FakeAIService();
    haptics = FakeHapticService();
    placeAtom = RecordingPlaceAtomUseCase();
    settings = FakeSettingsRepository();
    container = ProviderContainer(
      overrides: gameOverrides(
        repository: repository,
        ai: ai,
        haptics: haptics,
        placeAtom: placeAtom,
        settings: settings,
      ),
    );
    subscription = container.listen(gameProvider, (_, _) {});
    notifier().reduceMotion = true;
  });

  tearDown(() {
    subscription.close();
    container.dispose();
  });

  group('starting and resuming', () {
    test('the initial state is null', () {
      expect(game(), isNull);
    });

    test('initGame starts on the requested board without writing a 0-move '
        'save, and saves after the first move', () async {
      container.listen(savedGameProvider, (_, _) {});
      expect(container.read(savedGameProvider), isNull);

      notifier().initGame([human(1), human(2)], gridSize: 'small');
      await settle();

      expect(game()!.rows, 8);
      expect(game()!.cols, 5);
      expect(game()!.currentPlayer.id, 'player_1');
      expect(repository.savedState, isNull);
      expect(container.read(savedGameProvider), isNull);

      notifier().placeAtom(0, 0);
      await settle();
      expect(repository.savedState, game());
      expect(container.read(savedGameProvider), game());
    });

    test('invalidate(gameProvider) does not crash with LateInitializationError',
        () async {
      notifier().initGame([human(1), human(2)], gridSize: 'small');
      await settle();
      container.invalidate(gameProvider);
      expect(container.read(gameProvider), isNull);
      notifier().initGame([human(1), human(2)], gridSize: 'small');
      await settle();
      expect(game()!.rows, 8);
    });

    test('loadSavedGame returns false when nothing is saved', () {
      expect(notifier().loadSavedGame(), isFalse);
      expect(game(), isNull);
    });

    test('loadSavedGame refuses a finished game', () {
      repository.savedState = gameWith([
        human(1),
        human(2),
      ]).copyWith(isGameOver: true, winner: human(1));

      expect(notifier().loadSavedGame(), isFalse);
      expect(game(), isNull);
    });

    test('loadSavedGame restores the saved game', () {
      final saved = gameWith(
        [human(1), human(2)],
        gridSize: 'small',
        orbs: {(0, 0): ('player_1', 1)},
        turnCount: 1,
        currentPlayerIndex: 1,
      );
      repository.savedState = saved;

      expect(notifier().loadSavedGame(), isTrue);
      expect(game(), saved);
    });

    test('loadSavedGame lets the computer play when the save is on its '
        'turn', () async {
      repository.savedState = gameWith(
        [human(1), computer(2)],
        orbs: {(0, 0): ('player_1', 1)},
        turnCount: 1,
        currentPlayerIndex: 1,
      );

      notifier().loadSavedGame();
      await settle();

      expect(ai.calls, 1);
      expect(game()!.grid[5][3].ownerId, 'player_2');
      expect(game()!.currentPlayer.id, 'player_1');
      expect(game()!.isProcessing, isFalse);
    });

    test('restart starts over with the same players and board', () async {
      notifier()
        ..initGame([human(1), human(2)], gridSize: 'large')
        ..placeAtom(0, 0);
      await settle();

      notifier().restart();

      expect(orbCount(game()!), 0);
      expect(game()!.rows, 12);
      expect(game()!.players.map((p) => p.id), ['player_1', 'player_2']);
      expect(game()!.currentPlayer.id, 'player_1');
      expect(notifier().canUndo, isFalse);
    });
  });

  group('moves', () {
    test('placeAtom places an orb and passes the turn', () async {
      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      await settle();

      expect(game()!.grid[0][0].atomCount, 1);
      expect(game()!.grid[0][0].ownerId, 'player_1');
      expect(game()!.currentPlayer.id, 'player_2');
      expect(repository.savedState, game());
    });

    test('placeAtom blocks input at once, so a second tap in the same frame '
        'is ignored', () async {
      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      expect(game()!.isProcessing, isTrue);

      notifier().placeAtom(1, 0);
      await settle();

      expect(game()!.grid[0][0].ownerId, 'player_1');
      expect(game()!.grid[0][1].atomCount, 0);
      expect(game()!.currentPlayer.id, 'player_2');

      notifier().undo();
      expect(orbCount(game()!), 0);
      expect(notifier().canUndo, isFalse);
    });

    test('placeAtom ignores a cell owned by another player', () async {
      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      await settle();

      notifier().placeAtom(0, 0);
      await settle();

      expect(game()!.grid[0][0].atomCount, 1);
      expect(game()!.currentPlayer.id, 'player_2');
    });

    test('turns cycle through three players', () async {
      notifier().initGame([human(1), human(2), human(3)]);
      final turns = <String>[];
      for (var x = 0; x < 3; x++) {
        notifier().placeAtom(x, 0);
        await settle();
        turns.add(game()!.currentPlayer.id);
      }
      expect(turns, ['player_2', 'player_3', 'player_1']);
    });

    test('a winning move ends the game and deletes the save', () async {
      repository.savedState = gameWith(
        [human(1), human(2)],
        orbs: {(0, 0): ('player_1', 1), (1, 0): ('player_2', 1)},
        turnCount: 2,
      );
      container.listen(savedGameProvider, (_, _) {});
      notifier().loadSavedGame();
      expect(container.read(savedGameProvider), isNotNull);

      // The corner explodes into (1, 0), taking player 2's only cell.
      notifier().placeAtom(0, 0);
      await settle();

      expect(game()!.isGameOver, isTrue);
      expect(game()!.winner!.id, 'player_1');
      expect(repository.savedState, isNull);
      expect(container.read(savedGameProvider), isNull);
    });

    test('a failing human move gives the turn back', () async {
      placeAtom.failWhen = (before) => true;
      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      await settle();

      expect(game()!.currentPlayer.id, 'player_1');
      expect(game()!.isProcessing, isFalse);
      expect(orbCount(game()!), 0);
      expect(notifier().canUndo, isFalse);
    });

    test('flight time is zero when motion is reduced', () async {
      final orbs = {(0, 0): ('player_1', 1)};
      repository.savedState = gameWith(
        [human(1), human(2)],
        orbs: orbs,
        turnCount: 1,
      );
      notifier().loadSavedGame();

      notifier()
        ..reduceMotion = false
        ..placeAtom(1, 1);
      await settle();
      notifier()
        ..reduceMotion = true
        ..placeAtom(3, 5);
      await settle();

      expect(placeAtom.flightDurations, [
        const Duration(milliseconds: 250),
        Duration.zero,
      ]);
    });
  });

  group('the computer', () {
    test('plays right after the human', () async {
      notifier()
        ..initGame([human(1), computer(2)], gridSize: 'x_small')
        ..placeAtom(0, 0);
      await settle();

      expect(game()!.grid[0][0].ownerId, 'player_1');
      expect(game()!.grid[5][3].ownerId, 'player_2');
      expect(game()!.currentPlayer.id, 'player_1');
    });

    test('that fails skips its turn', () async {
      ai.chooseMove = failAIMove;
      notifier()
        ..initGame([human(1), computer(2)])
        ..placeAtom(0, 0);
      await settle();

      expect(game()!.currentPlayer.id, 'player_1');
      expect(game()!.isProcessing, isFalse);
      expect(orbCount(game()!), 1);
    });

    test(
      'whose move fails mid-chain skips its turn instead of stalling',
      () async {
        placeAtom.failWhen = (before) => before.currentPlayer.isAI;
        notifier()
          ..initGame([human(1), computer(2)])
          ..placeAtom(0, 0);
        await settle();

        expect(game()!.currentPlayer.id, 'player_1');
        expect(game()!.isProcessing, isFalse);
      },
    );

    test('move that arrives after initGame is dropped', () async {
      ai.gate = Completer<void>();
      notifier()
        ..initGame([human(1), computer(2)])
        ..placeAtom(0, 0);
      await settle();
      expect(ai.calls, 1);

      notifier().initGame([human(1), computer(2)]);
      ai.gate!.complete();
      await settle();

      expect(orbCount(game()!), 0);
      expect(game()!.currentPlayer.id, 'player_1');
      expect(game()!.isProcessing, isFalse);
    });

    test('move that arrives after dispose is dropped', () async {
      final own = ProviderContainer(
        overrides: gameOverrides(repository: repository, ai: ai),
      );
      final ownSubscription = own.listen(gameProvider, (_, _) {});
      ai.gate = Completer<void>();
      own.read(gameProvider.notifier)
        ..initGame([human(1), computer(2)])
        ..placeAtom(0, 0);
      await settle();
      expect(ai.calls, 1);
      final saves = repository.saveCount;

      ownSubscription.close();
      own.dispose();
      ai.gate!.complete();
      await settle();

      expect(repository.saveCount, saves);
    });

    test('move is held while paused and played on resume', () async {
      ai.gate = Completer<void>();
      notifier()
        ..initGame([human(1), computer(2)], gridSize: 'x_small')
        ..placeAtom(0, 0);
      await settle();

      notifier().pause();
      ai.gate!.complete();
      await settle();

      expect(game()!.currentPlayer.id, 'player_2');
      expect(orbCount(game()!), 1);

      notifier().resume();
      await settle();

      expect(game()!.grid[5][3].ownerId, 'player_2');
      expect(game()!.currentPlayer.id, 'player_1');
    });
  });

  test('pause stops a chain reaction until resume', () async {
    repository.savedState = gameWith(
      [human(1), human(2)],
      orbs: {(0, 0): ('player_1', 1), (3, 5): ('player_2', 1)},
      turnCount: 2,
    );
    notifier().loadSavedGame();

    notifier()
      ..placeAtom(0, 0)
      ..pause();
    await settle();

    expect(game()!.grid[0][0].atomCount, 1);
    expect(game()!.isProcessing, isTrue);

    notifier().resume();
    await settle();

    expect(game()!.grid[0][0].atomCount, 0);
    expect(game()!.grid[0][1].ownerId, 'player_1');
    expect(game()!.grid[1][0].ownerId, 'player_1');
    expect(game()!.currentPlayer.id, 'player_2');
  });

  group('undo', () {
    test('restores the previous turn in a two-human game', () async {
      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      await settle();

      notifier().undo();

      expect(game()!.currentPlayer.id, 'player_1');
      expect(orbCount(game()!), 0);
      expect(repository.savedState, isNull);
    });

    test('against the computer takes back both moves', () async {
      notifier()
        ..initGame([human(1), computer(2)])
        ..placeAtom(0, 0);
      await settle();

      notifier().undo();

      expect(game()!.currentPlayer.id, 'player_1');
      expect(orbCount(game()!), 0);
      expect(notifier().canUndo, isFalse);
    });

    test('never strands the game on the computer turn', () async {
      // One skipped computer turn, then enough moves to overflow the undo
      // history: undoing everything must still land on a human turn.
      ai.chooseMove = (state) =>
          ai.calls == 10 ? failAIMove(state) : lastEmptyCell(state);
      notifier().initGame([human(1), computer(2)], gridSize: 'x_large');
      for (var move = 0; move < 30; move++) {
        final cell = firstEmptyCell(game()!);
        notifier().placeAtom(cell.x, cell.y);
        await settle();
      }

      while (notifier().canUndo) {
        notifier().undo();
      }

      expect(game()!.currentPlayer.isAI, isFalse);
      expect(game()!.isProcessing, isFalse);
    });
  });

  group('haptics', () {
    test('play for human moves only', () async {
      repository.savedState = gameWith(
        [human(1), computer(2)],
        orbs: {(0, 0): ('player_1', 1), (3, 5): ('player_2', 1)},
        turnCount: 2,
      );
      // The computer's corner explodes too.
      ai.chooseMove = (_) => const Point(3, 5);
      notifier().loadSavedGame();

      notifier().placeAtom(1, 1);
      await settle();

      expect(haptics.calls, ['light']);
    });

    test('stay off when disabled in settings', () async {
      settings.hapticOn = false;
      // Load the settings before the move.
      container.read(isHapticOnProvider);
      await settle();

      notifier()
        ..initGame([human(1), human(2)])
        ..placeAtom(0, 0);
      await settle();

      expect(haptics.calls, isEmpty);
    });
  });
}
