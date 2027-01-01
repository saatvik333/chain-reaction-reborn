import 'dart:ui' show CheckedState;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/game_selector.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/presentation/widgets/segmented_pill.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/home/presentation/providers/home_provider.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
  await tester.pumpAndSettle();
}

/// Closes the page on top of Home, the way the system back button does.
Future<void> back(WidgetTester tester) async {
  expect(await tester.binding.handlePopRoute(), isTrue);
  await tester.pumpAndSettle();
}

Finder selector(String label) =>
    find.byWidgetPredicate((w) => w is GameSelector && w.label == label);

Finder pill(String text) => find.widgetWithText(PillButton, text);

Finder glyph(String label) =>
    find.byWidgetPredicate((w) => w is GlyphButton && w.label == label);

Finder modePill() => find.byType(SegmentedPill<GameMode>);

/// Whether the chevron named [label] can be pressed.
bool enabled(WidgetTester tester, String label) =>
    tester.widget<GlyphButton>(glyph(label)).onTap != null;

PillButtonType typeOf(WidgetTester tester, String text) =>
    tester.widget<PillButton>(pill(text)).type;

GameState savedLocalGame() => createTestState(rows: 10, cols: 6);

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

/// The name of the control that has keyboard focus.
String? focusedName() => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<Pressable>()
    ?.label;

/// Presses Tab until the order wraps, returning the name of each stop. Every
/// stop must be something the user can see: on screen and not empty.
Future<List<String?>> tabStops(WidgetTester tester) async {
  final screen =
      Offset.zero & (tester.view.physicalSize / tester.view.devicePixelRatio);
  final stops = <String?>[];
  for (var i = 0; i < 30; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final name = focusedName();
    if (stops.contains(name)) break;
    stops.add(name);

    final rect = FocusManager.instance.primaryFocus!.rect;
    expect(rect.isEmpty, isFalse, reason: '$name has no size');

    expect(
      screen.contains(rect.topLeft) && screen.contains(rect.bottomRight),
      isTrue,
      reason: '$name is off screen',
    );
  }
  return stops;
}

/// Where everything that must hold still is.
Map<String, Rect> layout(WidgetTester tester) => {
  'orb': tester.getRect(find.byType(HomeOrb)),
  'mode': tester.getRect(modePill()),
  'players or difficulty': tester.getRect(find.byType(GameSelector).first),
  'grid': tester.getRect(selector('Grid size')),
  'start': tester.getRect(pill('Start game')),
  'settings': tester.getRect(glyph('Settings')),
  'info': tester.getRect(glyph('Info')),
};

void main() {
  group('switching the mode moves nothing', () {
    // Scale 1 puts the segments in a stacked list in the test font; half
    // size has them side by side. Both must hold still.
    for (final textScale in [1.0, 0.5]) {
      for (final saved in [null, savedLocalGame()]) {
        testWidgets(
          'text scale $textScale, ${saved == null ? 'no' : 'with a'} save',
          (tester) async {
            await pumpHome(tester, savedGame: saved, textScale: textScale);
            if (textScale < 1) {
              expect(
                find.byType(AnimatedPositionedDirectional),
                findsOneWidget,
                reason: 'the segments sit side by side',
              );
            }
            final before = layout(tester);

            await tap(tester, find.text('Vs computer'));
            expect(selector('Difficulty'), findsOneWidget);
            expect(selector('Players'), findsNothing);
            expect(layout(tester), before);

            await tap(tester, find.text('With friends'));
            expect(selector('Players'), findsOneWidget);
            expect(selector('Difficulty'), findsNothing);
            expect(layout(tester), before);
          },
        );
      }
    }

    testWidgets('nor does stepping through any value', (tester) async {
      await pumpHome(tester, savedGame: savedLocalGame());
      final before = layout(tester);

      for (var i = 0; i < 6; i++) {
        await tap(tester, glyph('Next player count'));
        expect(layout(tester), before);
      }
      for (var i = 0; i < 4; i++) {
        await tap(tester, glyph('Next grid size'));
        expect(layout(tester), before);
      }
      await tap(tester, find.text('Vs computer'));
      for (var i = 0; i < 4; i++) {
        await tap(tester, glyph('Next difficulty'));
        expect(layout(tester), before);
      }
    });

    testWidgets('the first frame already has its final layout', (
      tester,
    ) async {
      await pumpHome(tester, savedGame: savedLocalGame());

      // Only the frame pumpTestApp built: nothing has loaded or settled.
      expect(pill('Continue game'), findsOneWidget);
      final first = layout(tester);
      final continueRect = tester.getRect(pill('Continue game'));

      await tester.pumpAndSettle();

      expect(layout(tester), first);
      expect(tester.getRect(pill('Continue game')), continueRect);
    });

    testWidgets('nothing keeps moving once the page is built', (tester) async {
      await pumpHome(tester, savedGame: savedLocalGame());
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 3));

      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('actions', () {
    testWidgets('without a save, Start game is the only action and primary', (
      tester,
    ) async {
      await pumpHome(tester);

      expect(find.text('Continue game'), findsNothing);
      expect(typeOf(tester, 'Start game'), PillButtonType.primary);
    });

    testWidgets('with a save, Continue is primary with its summary under it', (
      tester,
    ) async {
      await pumpHome(tester, savedGame: savedLocalGame());

      expect(typeOf(tester, 'Continue game'), PillButtonType.primary);
      expect(typeOf(tester, 'Start game'), PillButtonType.secondary);

      final continueRect = tester.getRect(pill('Continue game'));
      final summary = tester.getRect(find.text('2 players · Medium grid'));
      final start = tester.getRect(pill('Start game'));
      expect(summary.top, greaterThanOrEqualTo(continueRect.bottom));
      expect(summary.bottom, lessThanOrEqualTo(start.top));
      expect(summary.center.dx, closeTo(continueRect.center.dx, 1));
    });

    testWidgets('the summary says what a game against the computer is', (
      tester,
    ) async {
      await pumpHome(
        tester,
        savedGame: savedComputerGame(AIDifficulty.hard),
      );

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

      await tap(tester, glyph('Next player count'));
      await tap(tester, glyph('Next player count'));
      await tap(tester, glyph('Next grid size'));
      await tap(tester, pill('Start game'));

      final args = extras.single! as NewGameArgs;
      expect(args.playerCount, 4);
      expect(args.gridSize, 'large');
      expect(args.aiDifficulty, isNull);
      expect(AppDimensions.gridSizes, contains(args.gridSize));
      expect(find.text('game page'), findsOneWidget);
    });

    testWidgets('every grid size is one the game accepts', (tester) async {
      final extras = <Object?>[];
      await pumpHome(tester, gameExtras: extras);

      for (var i = 0; i < 2; i++) {
        await tap(tester, glyph('Previous grid size'));
      }
      for (var i = 0; i < 5; i++) {
        await tap(tester, pill('Start game'));
        await back(tester);
        if (i < 4) await tap(tester, glyph('Next grid size'));
      }

      final keys = [for (final e in extras) (e! as NewGameArgs).gridSize];
      expect(keys, ['x_small', 'small', 'medium', 'large', 'x_large']);
      expect(AppDimensions.gridSizes.keys, containsAll(keys));
    });

    testWidgets('against the computer it starts a two-player game', (
      tester,
    ) async {
      final extras = <Object?>[];
      await pumpHome(tester, gameExtras: extras);

      await tap(tester, glyph('Next player count'));
      await tap(tester, find.text('Vs computer'));
      await tap(tester, glyph('Next difficulty'));
      await tap(tester, pill('Start game'));

      final args = extras.single! as NewGameArgs;
      expect(args.playerCount, 2);
      expect(args.aiDifficulty, AIDifficulty.hard);
      expect(args.gridSize, 'medium');
    });

    testWidgets('leaving the game lands on Home unchanged', (tester) async {
      await pumpHome(tester, savedGame: savedLocalGame());
      await tap(tester, find.text('Vs computer'));
      await tap(tester, glyph('Next difficulty'));
      await tap(tester, glyph('Next grid size'));
      final before = layout(tester);

      await tap(tester, pill('Start game'));
      expect(find.text('game page'), findsOneWidget);
      await back(tester);

      expect(layout(tester), before);
      expect(
        find.descendant(
          of: selector('Difficulty'),
          matching: find.text('Hard'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: selector('Grid size'),
          matching: find.text('Large'),
        ),
        findsOneWidget,
      );
      expect(pill('Continue game'), findsOneWidget);
    });

    for (final (name, page) in [
      ('Settings', 'settings page'),
      ('Shop', 'shop page'),
      ('Info', 'info page'),
    ]) {
      testWidgets('$name opens above Home and back returns to it', (
        tester,
      ) async {
        await pumpHome(tester);
        await tap(tester, glyph('Next player count'));
        final before = layout(tester);

        await tap(tester, glyph(name));
        expect(find.text(page), findsOneWidget);
        await back(tester);

        expect(find.byType(HomeScreen), findsOneWidget);
        expect(layout(tester), before);
        expect(
          find.descendant(of: selector('Players'), matching: find.text('3')),
          findsOneWidget,
        );
      });
    }

    testWidgets('the bar has settings, shop and info, and no Themes', (
      tester,
    ) async {
      await pumpHome(tester);

      for (final name in ['Settings', 'Shop', 'Info']) {
        expect(glyph(name), findsOneWidget, reason: name);
      }
      expect(glyph('Themes'), findsNothing);
    });
  });

  group('selectors stop at their ends', () {
    testWidgets('player count stays within 2 to 8', (tester) async {
      await pumpHome(tester);

      expect(enabled(tester, 'Previous player count'), isFalse);
      for (var i = 0; i < 6; i++) {
        await tap(tester, glyph('Next player count'));
      }

      expect(
        find.descendant(of: selector('Players'), matching: find.text('8')),
        findsOneWidget,
      );
      expect(enabled(tester, 'Next player count'), isFalse);
      expect(enabled(tester, 'Previous player count'), isTrue);
    });

    testWidgets('grid size does not wrap around', (tester) async {
      await pumpHome(tester);

      await tap(tester, glyph('Previous grid size'));
      await tap(tester, glyph('Previous grid size'));
      expect(find.text('Extra small'), findsOneWidget);
      expect(enabled(tester, 'Previous grid size'), isFalse);

      for (var i = 0; i < 4; i++) {
        await tap(tester, glyph('Next grid size'));
      }
      expect(find.text('Extra large'), findsOneWidget);
      expect(enabled(tester, 'Next grid size'), isFalse);
    });

    testWidgets('difficulty lists every level, sentence case', (tester) async {
      await pumpHome(tester);
      await tap(tester, find.text('Vs computer'));

      Finder value(String name) => find.descendant(
        of: selector('Difficulty'),
        matching: find.text(name),
      );

      await tap(tester, glyph('Previous difficulty'));
      for (final name in ['Easy', 'Medium', 'Hard', 'Extreme', 'God']) {
        expect(value(name), findsOneWidget, reason: name);
        if (name != 'God') await tap(tester, glyph('Next difficulty'));
      }
      expect(enabled(tester, 'Next difficulty'), isFalse);
    });
  });

  group('keyboard and semantics', () {
    testWidgets('Tab visits only what is there to see, in reading order', (
      tester,
    ) async {
      await pumpHome(tester);

      expect(await tabStops(tester), [
        'With friends',
        'Vs computer',
        'Next player count',
        'Previous grid size',
        'Next grid size',
        'Start game',
        'Settings',
        'Shop',
        'Info',
      ]);
    });

    testWidgets('Tab reaches Continue before Start with a save', (
      tester,
    ) async {
      await pumpHome(tester, savedGame: savedLocalGame());

      expect(await tabStops(tester), [
        'With friends',
        'Vs computer',
        'Next player count',
        'Previous grid size',
        'Next grid size',
        'Continue game',
        'Start game',
        'Settings',
        'Shop',
        'Info',
      ]);
    });

    testWidgets('Tab follows the selector the mode shows', (tester) async {
      await pumpHome(tester);
      await tap(tester, find.text('Vs computer'));

      expect(await tabStops(tester), [
        'With friends',
        'Vs computer',
        'Previous difficulty',
        'Next difficulty',
        'Previous grid size',
        'Next grid size',
        'Start game',
        'Settings',
        'Shop',
        'Info',
      ]);
    });

    testWidgets('Enter on a focused control activates it', (tester) async {
      final extras = <Object?>[];
      await pumpHome(tester, gameExtras: extras);

      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();
      expect(focusedName(), 'Next player count');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: selector('Players'), matching: find.text('3')),
        findsOneWidget,
      );
    });

    testWidgets('every name is announced exactly once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester, savedGame: savedLocalGame());

      for (final name in [
        'Game mode',
        'With friends',
        'Vs computer',
        'Players',
        'Next player count',
        'Grid size',
        'Previous grid size',
        'Next grid size',
        'Continue game',
        'Start game',
        'Settings',
        'Shop',
        'Info',
      ]) {
        expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
      }
      // The orb and the captions are decoration.
      expect(find.bySemanticsLabel('PLAYERS'), findsNothing);
      handle.dispose();
    });

    testWidgets('the mode is a radio group with the chosen one checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpHome(tester);

      CheckedState checked(String name) => tester
          .getSemantics(find.bySemanticsLabel(name))
          .getSemanticsData()
          .flagsCollection
          .isChecked;

      expect(checked('With friends'), CheckedState.isTrue);
      expect(checked('Vs computer'), CheckedState.isFalse);

      await tap(tester, find.text('Vs computer'));

      expect(checked('With friends'), CheckedState.isFalse);
      expect(checked('Vs computer'), CheckedState.isTrue);
      handle.dispose();
    });
  });

  group('layout', () {
    for (final saved in [null, savedLocalGame()]) {
      testWidgets(
        "content is centred on the screen's centre line "
        '(${saved == null ? 'no' : 'with a'} save)',
        (tester) async {
          await pumpHome(tester, savedGame: saved);

          final top = tester.getRect(find.byType(HomeOrb)).top;
          final bottom = tester.getRect(pill('Start game')).bottom;
          expect((top + bottom) / 2, closeTo(450, 1));
          expect(
            tester.getCenter(find.byType(HomeOrb)).dx,
            closeTo(200, 1),
          );
          // The bar sits below it, evenly spaced.
          final bar = [
            for (final name in ['Settings', 'Shop', 'Info'])
              tester.getCenter(glyph(name)).dx,
          ];
          expect(bar[1] - bar[0], closeTo(bar[2] - bar[1], 1));
          expect(
            tester.getRect(glyph('Settings')).top,
            greaterThan(bottom),
          );
        },
      );
    }

    testWidgets('wide windows put the orb beside the controls', (
      tester,
    ) async {
      await pumpHome(
        tester,
        savedGame: savedLocalGame(),
        size: const Size(1200, 800),
      );

      final orb = tester.getRect(find.byType(HomeOrb));
      final mode = tester.getRect(modePill());
      final start = tester.getRect(pill('Start game'));
      expect(orb.right, lessThan(mode.left));
      // Both are centred on the same line.
      expect(orb.center.dy, closeTo(400, 1));
      expect((mode.top + start.bottom) / 2, closeTo(400, 1));
      // The controls stay a column, however wide the window.
      expect(start.width, lessThanOrEqualTo(400));
    });

    testWidgets("the canvas is the palette's own", (tester) async {
      await pumpHome(tester);

      final palette = tester.element(find.byType(HomeScreen)).palette;
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
        palette.bg,
      );
    });

    for (final saved in [null, savedComputerGame(AIDifficulty.extreme)]) {
      for (final vsComputer in [false, true]) {
        testWidgets(
          '320 x 640 at text scale 2 does not overflow '
          '(${saved == null ? 'no' : 'with a'} save, '
          '${vsComputer ? 'vs computer' : 'local'})',
          (tester) async {
            await pumpHome(
              tester,
              savedGame: saved,
              size: const Size(320, 640),
              textScale: 2,
            );
            if (vsComputer) await tap(tester, find.text('Vs computer'));

            // Everything is reachable by scrolling, and nothing overflows.
            for (final finder in [
              modePill(),
              selector(vsComputer ? 'Difficulty' : 'Players'),
              selector('Grid size'),
              pill('Start game'),
              glyph('Info'),
            ]) {
              await tester.ensureVisible(finder);
              await tester.pump();
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  });
}
