import 'dart:async';

import 'package:chain_reaction/core/theme/app_palette_scope.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/usecases/place_atom.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_state_provider.dart';
import 'package:chain_reaction/features/game/presentation/screens/game_screen.dart';
import 'package:chain_reaction/features/game/presentation/screens/winner_screen.dart';
import 'package:chain_reaction/features/game/presentation/widgets/scoped_cell_widget.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../features/game/presentation/game_fakes.dart';
import '../features/settings/fake_settings_repository.dart';

/// Pumps an app with the real routing shape (`[home, game]`) and opens the
/// game page with [args]. Returns the router.
Future<GoRouter> pumpGameApp(
  WidgetTester tester, {
  required GameRouteArgs args,
  FakeGameRepository? repository,
  FakeAIService? ai,
  FakeHapticService? haptics,
  PlaceAtomUseCase? placeAtom,
  FakeSettingsRepository? settings,
  bool reduceMotion = true,
  double textScale = 1,
  Size? size,
}) async {
  final router = await pumpRoutedApp(
    tester,
    repository: repository,
    ai: ai,
    haptics: haptics,
    placeAtom: placeAtom,
    settings: settings,
    reduceMotion: reduceMotion,
    textScale: textScale,
    size: size,
  );
  unawaited(router.pushNamed(AppRouteNames.game, extra: args));
  await settleApp(tester, reduceMotion: reduceMotion);
  return router;
}

/// Pumps an app on a stand-in Home with the real routing shape: the game and
/// winner pages are children of Home. Returns the router.
///
/// [textScale] and [size] simulate the system font size and a window or
/// phone of that logical size.
Future<GoRouter> pumpRoutedApp(
  WidgetTester tester, {
  FakeGameRepository? repository,
  FakeAIService? ai,
  FakeHapticService? haptics,
  PlaceAtomUseCase? placeAtom,
  FakeSettingsRepository? settings,
  bool reduceMotion = true,
  double textScale = 1,
  Size? size,
}) async {
  if (size != null) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  final router = GoRouter(
    routes: [
      GoRoute(
        path: AppRoutes.home,
        name: AppRouteNames.home,
        builder: (context, state) => const Scaffold(body: Text('Home')),
        routes: [
          GoRoute(
            path: AppRoutes.game,
            name: AppRouteNames.game,
            builder: (context, state) =>
                GameScreen(args: state.extra! as GameRouteArgs),
          ),
          GoRoute(
            path: AppRoutes.winner,
            name: AppRouteNames.winner,
            builder: (context, state) =>
                WinnerScreen(args: state.extra! as WinnerRouteArgs),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: gameOverrides(
        repository: repository ?? FakeGameRepository(),
        ai: ai,
        haptics: haptics,
        placeAtom: placeAtom,
        settings: settings,
      ),
      child: MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: AppPaletteScope(child: child!),
        ),
      ),
    ),
  );
  return router;
}

/// Pumps until idle. With motion on the board animates forever, so pump a
/// fixed time instead.
Future<void> settleApp(WidgetTester tester, {bool reduceMotion = true}) async {
  if (reduceMotion) {
    await tester.pumpAndSettle();
  } else {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

/// The game state of the app under test.
GameState? gameOf(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(GameScreen)),
).read(gameProvider);

/// Taps the cell at ([x], [y]) on a board [cols] wide.
Future<void> tapCell(
  WidgetTester tester,
  int x,
  int y, {
  int cols = 4,
  bool reduceMotion = true,
}) async {
  await tester.tap(find.byType(ScopedCellWidget).at(y * cols + x));
  await settleApp(tester, reduceMotion: reduceMotion);
}
