import 'dart:async';

import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/presentation/screens/game_screen.dart';
import 'package:chain_reaction/features/game/presentation/screens/winner_screen.dart';
import 'package:chain_reaction/features/game/presentation/widgets/cell_widget.dart';
import 'package:chain_reaction/features/game/presentation/widgets/pause_menu.dart';
import 'package:chain_reaction/features/game/presentation/widgets/scoped_cell_widget.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

import '../features/game/presentation/game_fakes.dart';
import '../features/settings/fake_settings_repository.dart';
import 'game_test_app.dart';

const twoPlayers = NewGameArgs(playerCount: 2, gridSize: 'x_small');
const vsComputer = NewGameArgs(
  playerCount: 2,
  gridSize: 'x_small',
  aiDifficulty: AIDifficulty.easy,
);
const newGameQuestion = 'Discard this game and start over?';

/// Player 1 to move on x_small, one corner explosion away from winning.
GameState nearWin() {
  final game = const GameRules().initializeGame([
    human(1),
    human(2),
  ], gridSize: 'x_small');
  final grid = [
    for (final row in game.grid) [...row],
  ];
  grid[0][0] = grid[0][0].copyWith(ownerId: 'player_1', atomCount: 1);
  grid[0][1] = grid[0][1].copyWith(ownerId: 'player_2', atomCount: 1);
  return game.copyWith(grid: grid, turnCount: 2, totalMoves: 2);
}

/// Plays the fastest win for player 1 on a fresh x_small board.
Future<void> playQuickWin(WidgetTester tester) async {
  await tapCell(tester, 0, 0);
  await tapCell(tester, 1, 0);
  await tapCell(tester, 0, 0);
}

Future<void> openMenu(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Pause game'));
  await tester.pumpAndSettle();
}

Future<void> chooseNewGame(WidgetTester tester, {required bool confirm}) async {
  await openMenu(tester);
  await tester.tap(find.text('New game'));
  await tester.pump();
  expect(find.text(newGameQuestion), findsOneWidget);
  await tester.tap(find.text(confirm ? 'Start over' : 'Cancel'));
  await tester.pumpAndSettle();
}

/// The pill labelled [text].
Finder pill(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(HairlinePill));

/// Whether the control showing [text] has keyboard focus.
bool hasFocus(WidgetTester tester, String text) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused is! Element) return false;
  final target = tester.element(pill(text));
  if (identical(focused, target)) return true;
  var found = false;
  focused.visitAncestorElements((ancestor) {
    if (identical(ancestor, target)) {
      found = true;
      return false;
    }
    return true;
  });
  if (found) return true;
  target.visitAncestorElements((ancestor) {
    if (identical(ancestor, focused)) {
      found = true;
      return false;
    }
    return true;
  });
  return found;
}

/// The winner screen scrolls on the small test surface.
Future<void> tapPlayAgain(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Play again'));
  await tester.tap(find.text('Play again'));
  await tester.pumpAndSettle();
}

int orbsOnBoard(WidgetTester tester) =>
    gameOf(tester)!.grid
        .expand((row) => row)
        .fold(0, (sum, cell) => sum + cell.atomCount);

void main() {
  testWidgets('starts a new game with default player names', (tester) async {
    await pumpGameApp(tester, args: twoPlayers);

    expect(find.byType(ScopedCellWidget), findsNWidgets(24));
    expect(find.text('Player 1'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    final pause = tester.getRect(find.bySemanticsLabel('Pause game'));
    final undo = tester.getRect(find.bySemanticsLabel('Undo move'));
    expect(find.byType(HairlineTopBar), findsOneWidget);
    expect(find.byType(HairlinePauseIcon), findsOneWidget);
    expect(find.byType(HairlineUndoIcon), findsOneWidget);
    expect(
      tester.getSize(find.byType(HairlineUndoIcon)),
      tester.getSize(find.byType(HairlinePauseIcon)),
    );
    expect(tester.getSize(find.byType(HairlineUndoIcon)), const Size(24, 24));
    expect(pause.height, greaterThanOrEqualTo(HairlineTokens.touch));
    expect(undo.height, greaterThanOrEqualTo(HairlineTokens.touch));
    expect(undo.center.dy, closeTo(pause.center.dy, 1));
    expect(
      pause.center.dy,
      closeTo(tester.getRect(find.text('Player 1')).center.dy, 2),
    );
  });

  testWidgets('tapping a cell places an orb for the current player', (
    tester,
  ) async {
    await pumpGameApp(tester, args: twoPlayers);

    await tapCell(tester, 2, 3);

    final cell = gameOf(tester)!.grid[3][2];
    expect(cell.ownerId, 'player_1');
    expect(cell.atomCount, 1);
    expect(find.text('Player 2 · 1'), findsNothing);
    expect(find.text('Player 2'), findsOneWidget);
  });

  testWidgets('arrows and Enter place on the selected cell; Ctrl+Z undoes', (
    tester,
  ) async {
    await pumpGameApp(tester, args: twoPlayers);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    final selected = tester.widget<CellWidget>(find.byType(CellWidget).at(1));
    expect(selected.isKeyboardSelected, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(gameOf(tester)!.grid[0][1].ownerId, 'player_1');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(orbsOnBoard(tester), 0);
    expect(gameOf(tester)!.currentPlayer.id, 'player_1');
  });

  testWidgets('the selection ring is hidden after a touch', (tester) async {
    await pumpGameApp(tester, args: twoPlayers);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();

    await tapCell(tester, 3, 5);

    final cells = tester.widgetList<CellWidget>(find.byType(CellWidget));
    expect(cells.where((c) => c.isKeyboardSelected), isEmpty);
  });

  testWidgets('the board is a single Tab stop', (tester) async {
    await pumpGameApp(tester, args: twoPlayers);

    final visited = <FocusNode?>{};
    for (var i = 0; i < 10; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      visited.add(FocusManager.instance.primaryFocus);
    }

    // The pause button and the board; the undo button is disabled.
    expect(visited, hasLength(2));
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('cells tell screen readers whether they can be played', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpGameApp(tester, args: twoPlayers);

    await tapCell(tester, 0, 0);

    expect(
      tester.getSemantics(find.byType(ScopedCellWidget).at(0)),
      isSemantics(
        label: 'Row 1, column 1, Player 1, 1 orb',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    expect(
      tester.getSemantics(find.byType(ScopedCellWidget).at(1)),
      isSemantics(
        label: 'Row 1, column 2, empty',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('the turn title announces whose turn it is', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGameApp(tester, args: twoPlayers);

    await tapCell(tester, 0, 0);

    expect(find.bySemanticsLabel("Player 2's turn"), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel("Player 2's turn")),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('the top line keeps its layout when the computer takes its '
      'turn, and undo waits without a spinner', (tester) async {
    final semantics = tester.ensureSemantics();
    final ai = FakeAIService()..gate = Completer<void>();
    await pumpGameApp(tester, args: vsComputer, ai: ai);
    final pause = find.bySemanticsLabel('Pause game');
    final undo = find.bySemanticsLabel('Undo move');
    final humanTurn = (
      tester.getRect(pause),
      tester.getRect(find.bySemanticsLabel("Player 1's turn")),
      tester.getRect(undo),
    );

    await tester.tap(find.byType(ScopedCellWidget).first);
    await tester.pump(const Duration(milliseconds: 100));

    expect((
      tester.getRect(pause),
      tester.getRect(find.bySemanticsLabel('Computer is thinking…')),
      tester.getRect(undo),
    ), humanTurn);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(
      tester.getSemantics(undo),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );

    ai.gate!.complete();
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(undo),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets('fits a 320×640 phone at 200% text, pause page included', (
    tester,
  ) async {
    final ai = FakeAIService()..gate = Completer<void>();
    await pumpGameApp(
      tester,
      args: vsComputer,
      ai: ai,
      textScale: 2,
      size: const Size(320, 640),
    );
    await tester.tap(find.byType(ScopedCellWidget).first);
    await tester.pump(const Duration(milliseconds: 100));
    // The longest turn line, ellipsized on this phone.
    expect(find.text('Computer is thinking…'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await openMenu(tester);
    expect(find.text('—'), findsNothing);
    expect(find.text('Paused'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('New game'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    // The page scrolls once the question and answers outgrow the screen.
    await tester.ensureVisible(find.text('Start over'));
    await tester.pump();
    expect(find.text('Start over').hitTestable(), findsOneWidget);

    await tester.tap(find.text('Start over'));
    ai.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(PauseMenu), findsNothing);
    expect(orbsOnBoard(tester), 0);
  });

  group('motion', () {
    testWidgets('reduced motion resolves explosions without flight time', (
      tester,
    ) async {
      final placeAtom = RecordingPlaceAtomUseCase();
      await pumpGameApp(tester, args: twoPlayers, placeAtom: placeAtom);

      await tapCell(tester, 0, 0);

      expect(placeAtom.flightDurations, [Duration.zero]);
    });

    testWidgets('explosions take the flight time otherwise', (tester) async {
      final placeAtom = RecordingPlaceAtomUseCase();
      await pumpGameApp(
        tester,
        args: twoPlayers,
        placeAtom: placeAtom,
        reduceMotion: false,
      );

      await tapCell(tester, 0, 0, reduceMotion: false);

      expect(placeAtom.flightDurations, [const Duration(milliseconds: 250)]);
    });

    testWidgets('the board stops animating when motion is reduced', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers);
      await tapCell(tester, 0, 0);

      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the board stops animating when every orb effect is off', (
      tester,
    ) async {
      final settings = FakeSettingsRepository()
        ..atomRotationOn = false
        ..atomVibrationOn = false
        ..atomBreathingOn = false;
      await pumpGameApp(
        tester,
        args: twoPlayers,
        settings: settings,
        reduceMotion: false,
      );
      await tapCell(tester, 0, 0, reduceMotion: false);

      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('the board animates while playing and stops while paused', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers, reduceMotion: false);
      await tapCell(tester, 0, 0, reduceMotion: false);
      expect(tester.binding.hasScheduledFrame, isTrue);

      await tester.tap(find.bySemanticsLabel('Pause game'));
      await settleApp(tester, reduceMotion: false);
      expect(tester.binding.hasScheduledFrame, isFalse);

      await tester.tap(find.text('Resume'));
      await settleApp(tester, reduceMotion: false);
      expect(tester.binding.hasScheduledFrame, isTrue);
    });
  });

  group('pause', () {
    testWidgets('holds the computer move until Resume', (tester) async {
      final ai = FakeAIService()..gate = Completer<void>();
      await pumpGameApp(tester, args: vsComputer, ai: ai);
      await tester.tap(find.byType(ScopedCellWidget).first);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Computer is thinking…'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Pause game'));
      await tester.pump(const Duration(milliseconds: 500));
      ai.gate!.complete();
      await tester.pump(const Duration(milliseconds: 500));
      expect(gameOf(tester)!.grid[5][3].ownerId, isNull);

      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(gameOf(tester)!.grid[5][3].ownerId, 'player_2');
      expect(gameOf(tester)!.currentPlayer.id, 'player_1');
    });

    testWidgets('back opens the pause page, and back again resumes', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PauseMenu), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(PauseMenu), findsNothing);
      await tapCell(tester, 0, 0);
      expect(orbsOnBoard(tester), 1);
    });

    testWidgets('Escape opens the pause page on Resume, and closes it '
        'again, resuming', (tester) async {
      await pumpGameApp(tester, args: twoPlayers);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(PauseMenu), findsOneWidget);
      expect(hasFocus(tester, 'Resume'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(PauseMenu), findsNothing);
      await tapCell(tester, 0, 0);
      expect(orbsOnBoard(tester), 1);
    });

    testWidgets('New game asks in place inside the pause sheet', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers);
      await openMenu(tester);
      final sheet = ModalRoute.of(tester.element(find.text('Paused')));

      await tester.tap(find.text('New game'));
      await tester.pump();

      expect(find.text(newGameQuestion), findsOneWidget);
      expect(find.text('Resume'), findsNothing);
      expect(find.text('Settings'), findsNothing);
      expect(find.text('Exit game'), findsNothing);
      expect(find.widgetWithText(HairlinePill, 'Cancel'), findsOneWidget);
      expect(find.widgetWithText(HairlinePill, 'Start over'), findsOneWidget);
      expect(hasFocus(tester, 'Cancel'), isTrue);
      expect(sheet, isA<ModalBottomSheetRoute<dynamic>>());
      expect(ModalRoute.of(tester.element(find.text('Start over'))), sheet);
    });

    testWidgets('pause pills share one width and height', (tester) async {
      await pumpGameApp(tester, args: twoPlayers);
      await openMenu(tester);
      final resume = tester.getRect(pill('Resume'));
      final settings = tester.getRect(pill('Settings'));
      final next = tester.getRect(pill('New game'));
      final exit = tester.getRect(pill('Exit game'));
      expect(tester.widget<HairlinePill>(pill('Exit game')).destructive, isTrue);
      for (final rect in [settings, next, exit]) {
        expect(rect.width, closeTo(resume.width, 1));
        expect(rect.height, closeTo(resume.height, 1));
        expect(rect.left, closeTo(resume.left, 1));
      }
    });

    testWidgets('Cancel brings back all four actions and the game', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers);
      await tapCell(tester, 1, 1);

      await chooseNewGame(tester, confirm: false);

      expect(find.byType(PauseMenu), findsOneWidget);
      expect(find.text(newGameQuestion), findsNothing);
      expect(find.text('Start over'), findsNothing);
      for (final action in ['Resume', 'Settings', 'New game', 'Exit game']) {
        expect(find.text(action), findsOneWidget);
      }
      expect(hasFocus(tester, 'Resume'), isTrue);

      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();
      expect(orbsOnBoard(tester), 1);
    });

    testWidgets('Start over restarts in place, every time', (tester) async {
      await pumpGameApp(tester, args: twoPlayers);

      for (var round = 0; round < 2; round++) {
        await tapCell(tester, 1, 1);
        expect(orbsOnBoard(tester), 1);
        await chooseNewGame(tester, confirm: true);

        expect(find.byType(PauseMenu), findsNothing);
        expect(find.byType(GameScreen), findsOneWidget);
        expect(orbsOnBoard(tester), 0);
        expect(gameOf(tester)!.currentPlayer.id, 'player_1');
      }
    });

    testWidgets('Exit goes home and keeps the save', (tester) async {
      final repository = FakeGameRepository();
      await pumpGameApp(tester, args: twoPlayers, repository: repository);
      await tapCell(tester, 1, 1);

      await openMenu(tester);
      await tester.tap(find.text('Exit game'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(repository.savedState!.grid[1][1].ownerId, 'player_1');
    });
  });

  group('resume', () {
    testWidgets('restores the saved game', (tester) async {
      await pumpGameApp(
        tester,
        args: const ResumeGameArgs(),
        repository: FakeGameRepository(nearWin()),
      );

      expect(gameOf(tester)!.grid[0][1].ownerId, 'player_2');
      expect(find.text('P1 · 1'), findsOneWidget);
    });

    testWidgets('without a save, returns home', (tester) async {
      await pumpGameApp(tester, args: const ResumeGameArgs());

      expect(find.text('Home'), findsOneWidget);
      expect(find.byType(GameScreen, skipOffstage: false), findsNothing);
    });
  });

  group('game over', () {
    testWidgets('shows the winner once per game, across Play again', (
      tester,
    ) async {
      await pumpGameApp(tester, args: twoPlayers);

      await playQuickWin(tester);
      expect(find.byType(WinnerScreen), findsOneWidget);
      expect(find.byType(GameScreen, skipOffstage: false), findsNothing);

      await tapPlayAgain(tester);
      expect(find.byType(GameScreen), findsOneWidget);
      expect(find.byType(WinnerScreen, skipOffstage: false), findsNothing);

      await playQuickWin(tester);
      expect(find.byType(WinnerScreen, skipOffstage: false), findsOneWidget);
      expect(find.byType(GameScreen, skipOffstage: false), findsNothing);
    });

    testWidgets('Play again after a resumed game keeps its setup', (
      tester,
    ) async {
      final repository = FakeGameRepository(nearWin());
      await pumpGameApp(
        tester,
        args: const ResumeGameArgs(),
        repository: repository,
      );

      await tapCell(tester, 0, 0);
      expect(find.text('P1'), findsOneWidget);
      expect(repository.savedState, isNull);

      await tapPlayAgain(tester);

      expect(gameOf(tester)!.gridSizeKey, 'x_small');
      expect(gameOf(tester)!.players, hasLength(2));
      expect(orbsOnBoard(tester), 0);
    });

    testWidgets('back from the winner screen returns home', (tester) async {
      await pumpGameApp(tester, args: twoPlayers);
      await playQuickWin(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
    });
  });
}
