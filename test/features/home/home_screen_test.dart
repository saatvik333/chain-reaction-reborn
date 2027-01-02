import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

import '../../core/presentation/test_app.dart';
import '../../utils/test_helpers.dart';
import 'home_test_router.dart';

Future<void> pumpHome(
  WidgetTester tester, {
  GameState? savedGame,
  List<Object?>? gameExtras,
  bool disableAnimations = false,
  double textScale = 1,
  Size size = const Size(400, 900),
}) => pumpTestApp(
  tester,
  router: buildHomeRouter(gameExtras: gameExtras),
  overrides: [savedGameProvider.overrideWithValue(savedGame)],
  disableAnimations: disableAnimations,
  textScale: textScale,
  size: size,
);

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> back(WidgetTester tester) async {
  expect(await tester.binding.handlePopRoute(), isTrue);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Finder pill(String text) => find.widgetWithText(HairlinePill, text);

GameState savedLocalGame() =>
    createTestState(rows: 10, cols: 6).copyWith(totalMoves: 1);

GameState savedComputerGame(AIDifficulty difficulty) {
  final state = createTestState(rows: 10, cols: 6);
  return state.copyWith(
    players: [
      state.players.first,
      Player(
        id: 'p2',
        name: 'Computer',
        color: 0xFFFFFFFF,
        type: PlayerType.ai,
        difficulty: difficulty,
      ),
    ],
  );
}

void main() {
  testWidgets('without a save, Continue is not shown', (tester) async {
    await pumpHome(tester);
    expect(find.text('Continue game'), findsNothing);
    expect(find.text('No saved game'), findsNothing);
    expect(tester.widget<HairlinePill>(pill('Start game')).filled, isTrue);
  });

  testWidgets('with a save, Continue is available with its summary', (
    tester,
  ) async {
    await pumpHome(tester, savedGame: savedLocalGame());
    expect(tester.widget<HairlinePill>(pill('Continue game')).onTap, isNotNull);
    expect(tester.widget<HairlinePill>(pill('Continue game')).filled, isTrue);
    expect(tester.widget<HairlinePill>(pill('Start game')).filled, isFalse);
    expect(find.text('2 players · Medium grid'), findsOneWidget);
  });

  testWidgets('the summary says what a game against the computer is', (
    tester,
  ) async {
    await pumpHome(tester, savedGame: savedComputerGame(AIDifficulty.hard));
    expect(find.text('Vs computer · Hard · Medium grid'), findsOneWidget);
  });

  testWidgets('Continue game pushes ResumeGameArgs', (tester) async {
    final extras = <Object?>[];
    await pumpHome(tester, savedGame: savedLocalGame(), gameExtras: extras);
    await tap(tester, pill('Continue game'));
    expect(extras.single, isA<ResumeGameArgs>());
    expect(find.text('game page'), findsOneWidget);
  });

  testWidgets('Start game pushes NewGameArgs with a valid grid key', (
    tester,
  ) async {
    final extras = <Object?>[];
    await pumpHome(tester, gameExtras: extras);
    await tap(tester, find.bySemanticsLabel('Next player count'));
    await tap(tester, find.bySemanticsLabel('Next player count'));
    await tap(tester, find.bySemanticsLabel('Next grid size'));
    await tap(tester, pill('Start game'));
    final args = extras.single! as NewGameArgs;
    expect(args.playerCount, 4);
    expect(args.gridSize, 'large');
    expect(args.aiDifficulty, isNull);
    expect(AppDimensions.gridSizes, contains(args.gridSize));
  });

  testWidgets('Start game asks before discarding an active save', (
    tester,
  ) async {
    final extras = <Object?>[];
    await pumpHome(tester, savedGame: savedLocalGame(), gameExtras: extras);
    await tap(tester, pill('Start game'));
    expect(find.text('Discard this game and start over?'), findsOneWidget);
    expect(extras, isEmpty);
    await tap(tester, pill('Cancel'));
    expect(extras, isEmpty);
    await tap(tester, pill('Start game'));
    await tap(tester, pill('Start over'));
    expect(extras.single, isA<NewGameArgs>());
  });

  testWidgets('against the computer it starts a two-player game', (
    tester,
  ) async {
    final extras = <Object?>[];
    await pumpHome(tester, gameExtras: extras);
    await tap(tester, find.text('Vs computer'));
    await tap(tester, find.bySemanticsLabel('Next difficulty'));
    await tap(tester, pill('Start game'));
    final args = extras.single! as NewGameArgs;
    expect(args.playerCount, 2);
    expect(args.aiDifficulty, AIDifficulty.hard);
  });

  testWidgets('grid size labels shorten the extra sizes', (tester) async {
    await pumpHome(tester);
    expect(find.text('Medium'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Previous grid size'));
    await tap(tester, find.bySemanticsLabel('Previous grid size'));
    expect(find.text('X Small'), findsOneWidget);
    expect(find.text('Extra small'), findsNothing);
    for (var i = 0; i < 4; i++) {
      await tap(tester, find.bySemanticsLabel('Next grid size'));
    }
    expect(find.text('X Large'), findsOneWidget);
    expect(find.text('Extra large'), findsNothing);
  });

  testWidgets('local play offers 2 to 8 players', (tester) async {
    await pumpHome(tester);
    expect(find.text('2'), findsOneWidget);
    for (var i = 0; i < 6; i++) {
      await tap(tester, find.bySemanticsLabel('Next player count'));
    }
    expect(find.text('8'), findsOneWidget);
    expect(
      tester
          .widget<HairlinePressable>(
            find.ancestor(
              of: find.bySemanticsLabel('Next player count'),
              matching: find.byType(HairlinePressable),
            ),
          )
          .onTap,
      isNull,
    );
  });

  testWidgets('difficulty lists every level', (tester) async {
    await pumpHome(tester);
    await tap(tester, find.text('Vs computer'));
    await tap(tester, find.bySemanticsLabel('Previous difficulty'));
    for (final name in ['Easy', 'Medium', 'Hard', 'Extreme', 'God']) {
      expect(
        find.descendant(
          of: find.byType(HairlineStepper).first,
          matching: find.text(name),
        ),
        findsOneWidget,
        reason: name,
      );
      if (name != 'God') {
        await tap(tester, find.bySemanticsLabel('Next difficulty'));
      }
    }
  });

  testWidgets('the bar has settings and info, and no Shop', (tester) async {
    await pumpHome(tester);
    expect(find.bySemanticsLabel('Settings'), findsOneWidget);
    expect(find.bySemanticsLabel('Info'), findsOneWidget);
    expect(find.bySemanticsLabel('Shop'), findsNothing);
  });

  for (final (name, page) in [
    ('Settings', 'settings page'),
    ('Info', 'info page'),
  ]) {
    testWidgets('$name opens above Home and back returns to it', (
      tester,
    ) async {
      await pumpHome(tester);
      await tap(tester, find.bySemanticsLabel(name));
      expect(find.text(page), findsOneWidget);
      await back(tester);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  }

  testWidgets('home shows the top bar, app title, and orb', (tester) async {
    await pumpHome(tester);
    expect(find.byType(HairlineTopBar), findsOneWidget);
    expect(find.byType(HomeOrb), findsOneWidget);
    expect(find.text('Chain Reaction Reborn'), findsOneWidget);
  });

  testWidgets('top bar sits above the orb and setup is docked below', (
    tester,
  ) async {
    await pumpHome(tester);
    final bar = tester.getRect(find.byType(HairlineTopBar));
    final orb = tester.getRect(find.byType(HomeOrb));
    final start = tester.getRect(pill('Start game'));
    final page = tester.getRect(find.byType(HairlineInstrumentPage));
    expect(bar.bottom, lessThanOrEqualTo(orb.top));
    expect(orb.bottom, lessThan(start.top));
    expect(page.bottom - start.bottom, greaterThanOrEqualTo(HairlineTokens.dockGap - 1));
    expect(orb.center.dx, closeTo(page.center.dx, 2));
    expect(start.center.dx, closeTo(page.center.dx, 2));
    final tabs = tester.getRect(find.byType(HairlineTabs));
    final players = tester.getRect(find.byType(HairlineStepper).first);
    final grid = tester.getRect(find.byType(HairlineStepper).last);
    expect(players.left, closeTo(tabs.left, 1));
    expect(grid.right, closeTo(tabs.right, 1));
    expect(players.left, closeTo(start.left, 1));
    expect(grid.right, closeTo(start.right, 1));
    expect(players.width, closeTo(grid.width, 1));
    expect(tabs.height, closeTo(start.height, 1));
    expect(players.height, closeTo(start.height, 1));
    expect(grid.height, closeTo(start.height, 1));
    expect(
      start.width,
      closeTo(
        hairlineColumnWidth(
          tester.view.physicalSize.width / tester.view.devicePixelRatio,
        ),
        1,
      ),
    );
    expect(
      tester.getSize(find.byType(HairlineStepper).first).width,
      greaterThanOrEqualTo(152),
    );
    expect(
      tester.getRect(find.text('Players')).bottom,
      lessThan(tester.getRect(find.byType(HairlineStepper).first).top + 4),
    );
  });

  testWidgets('320 x 640 at text scale 2 does not overflow', (tester) async {
    await pumpHome(
      tester,
      savedGame: savedLocalGame(),
      size: const Size(320, 640),
      textScale: 2,
    );
    await tester.ensureVisible(pill('Start game'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(HomeOrb), findsOneWidget);
  });
}
