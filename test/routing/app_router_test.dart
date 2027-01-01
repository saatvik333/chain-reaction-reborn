import 'dart:async';

import 'package:chain_reaction/features/game/presentation/screens/game_screen.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/home/presentation/screens/info_screen.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/features/shop/presentation/screens/purchase_screen.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/app_router.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'test_app.dart';

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Chain Reaction Reborn',
      packageName: 'xyz.saatvik.chain_reaction_reborn',
      version: '1.3.2',
      buildNumber: '5',
      buildSignature: '',
    );
  });

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Settings'));
    await finishTransition(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  testWidgets('Settings opened from Home goes back to Home', (tester) async {
    await pumpMainApp(tester);
    await openSettings(tester);

    await tester.tap(find.bySemanticsLabel('Back'));
    await finishTransition(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  });

  testWidgets('Android back on Settings returns to Home', (tester) async {
    await pumpMainApp(tester);
    await openSettings(tester);

    final handled = await tester.binding.handlePopRoute();
    await finishTransition(tester);

    // true means the app handled it; false would send the app to background.
    expect(handled, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(SettingsScreen), findsNothing);
  });

  testWidgets('the Shop opened from a locked theme goes back to Settings', (
    tester,
  ) async {
    await pumpMainApp(
      tester,
      overrides: [debugUnlockAllThemesProvider.overrideWithValue(false)],
    );
    await openSettings(tester);

    final locked = find.bySemanticsLabel('Earthy, locked theme');
    await tester.ensureVisible(locked);
    await tester.pump();
    await tester.tap(locked);
    await finishTransition(tester);
    expect(find.byType(PurchaseScreen), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await finishTransition(tester);

    expect(handled, isTrue);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.byType(PurchaseScreen), findsNothing);
  });

  testWidgets('a sub-page opened with go still sits on top of Home', (
    tester,
  ) async {
    final container = await pumpMainApp(tester);

    container.read(goRouterProvider).goNamed(AppRouteNames.info);
    await finishTransition(tester);
    expect(find.byType(InfoScreen), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await finishTransition(tester);

    expect(handled, isTrue);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('every page is a child of Home', (tester) async {
    final container = await pumpMainApp(tester);
    final routes = container.read(goRouterProvider).configuration.routes;

    expect(routes, hasLength(1));
    final home = routes.single as GoRoute;
    expect(home.path, AppRoutes.home);
    expect(
      home.routes.cast<GoRoute>().map((route) => route.name),
      unorderedEquals([
        AppRouteNames.game,
        AppRouteNames.winner,
        AppRouteNames.settings,
        AppRouteNames.shop,
        AppRouteNames.info,
      ]),
    );
  });

  testWidgets('the retired Themes page no longer exists', (tester) async {
    final container = await pumpMainApp(tester);

    container.read(goRouterProvider).go('/palette');
    await finishTransition(tester);

    expect(find.byType(RouteErrorScreen), findsOneWidget);
  });

  testWidgets('/game without arguments lands on Home', (tester) async {
    final container = await pumpMainApp(tester);

    container.read(goRouterProvider).go('/${AppRoutes.game}');
    await finishTransition(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('/winner without arguments lands on Home', (tester) async {
    final container = await pumpMainApp(tester);

    container.read(goRouterProvider).go('/${AppRoutes.winner}');
    await finishTransition(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('/game with arguments opens the game on top of Home', (
    tester,
  ) async {
    final container = await pumpMainApp(tester);
    final router = container.read(goRouterProvider);

    unawaited(
      router.pushNamed(
        AppRouteNames.game,
        extra: const NewGameArgs(playerCount: 2, gridSize: 'small'),
      ),
    );
    await finishTransition(tester);

    expect(find.byType(GameScreen), findsOneWidget);
    // Home stays underneath, so leaving the game has somewhere to go.
    expect(router.routerDelegate.currentConfiguration.matches, hasLength(2));
  });

  testWidgets('an unknown page shows a way back to Home', (tester) async {
    final container = await pumpMainApp(tester);

    container.read(goRouterProvider).go('/no-such-page');
    await finishTransition(tester);

    expect(find.byType(RouteErrorScreen), findsOneWidget);
    expect(find.text('Page not found'), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);

    final l10n = AppLocalizations.of(
      tester.element(find.byType(RouteErrorScreen)),
    )!;
    await tester.tap(find.text(l10n.mainMenu));
    await finishTransition(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  group('reduced motion', () {
    testWidgets('pages swap without a transition', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpMainApp(tester);

      await tester.tap(find.bySemanticsLabel('Settings'));
      // One frame builds the page; with a transition Home would stay visible
      // underneath for a while.
      await tester.pump();
      await tester.pump();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });

    testWidgets('pages cross-fade when motion is allowed', (tester) async {
      await pumpMainApp(tester);

      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });
}
