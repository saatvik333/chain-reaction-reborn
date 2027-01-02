import 'dart:async';

import 'package:chain_reaction/features/game/presentation/screens/game_screen.dart';
import 'package:chain_reaction/features/game/presentation/screens/winner_screen.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

import 'game_test_app.dart';

const result = WinnerRouteArgs(
  winnerPlayerIndex: 2,
  winnerName: 'Computer',
  totalMoves: 17,
  gameDuration: '01:05',
  territoryPercentage: 63,
  playAgain: NewGameArgs(playerCount: 2, gridSize: 'small'),
);

/// Opens the winner page for [result] over the stand-in Home.
Future<void> pumpWinner(
  WidgetTester tester, {
  double textScale = 1,
  Size? size,
}) async {
  final router = await pumpRoutedApp(tester, textScale: textScale, size: size);
  unawaited(router.pushNamed(AppRouteNames.winner, extra: result));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the winner, and each statistic as one row', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpWinner(tester);

    expect(find.bySemanticsLabel('Winner'), findsOneWidget);
    expect(find.text('Computer'), findsOneWidget);
    expect(find.text('—'), findsNothing);
    expect(find.bySemanticsLabel('Total moves, 17'), findsOneWidget);
    expect(find.bySemanticsLabel('Duration, 01:05'), findsOneWidget);
    expect(find.bySemanticsLabel('Territory, 63%'), findsOneWidget);
    semantics.dispose();

    final playAgain = tester.getRect(
      find.widgetWithText(HairlinePill, 'Play again'),
    );
    final mainMenu = tester.getRect(
      find.widgetWithText(HairlinePill, 'Main menu'),
    );
    expect(mainMenu.width, closeTo(playAgain.width, 1));
    expect(mainMenu.height, closeTo(playAgain.height, 1));
    expect(mainMenu.left, closeTo(playAgain.left, 1));
    expect(
      playAgain.width,
      closeTo(
        hairlineColumnWidth(
          tester.view.physicalSize.width / tester.view.devicePixelRatio,
        ),
        1,
      ),
    );
  });

  testWidgets('Play again starts the same setup in place of this page', (
    tester,
  ) async {
    await pumpWinner(tester);

    await tapText(tester, 'Play again');

    expect(find.byType(WinnerScreen, skipOffstage: false), findsNothing);
    expect(gameOf(tester)!.players, hasLength(2));
    expect(gameOf(tester)!.gridSizeKey, 'small');
  });

  testWidgets('Main menu goes home', (tester) async {
    await pumpWinner(tester);

    await tapText(tester, 'Main menu');

    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(WinnerScreen, skipOffstage: false), findsNothing);
  });

  testWidgets('fits a 320×640 phone at 200% text, both answers reachable', (
    tester,
  ) async {
    await pumpWinner(tester, textScale: 2, size: const Size(320, 640));
    expect(tester.takeException(), isNull);

    for (final text in ['Computer', '01:05', 'Play again', 'Main menu']) {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      final rect = tester.getRect(find.text(text));
      expect(rect.left, greaterThanOrEqualTo(0), reason: text);
      expect(rect.right, lessThanOrEqualTo(320), reason: text);
    }

    await tapText(tester, 'Play again');
    expect(find.byType(GameScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
