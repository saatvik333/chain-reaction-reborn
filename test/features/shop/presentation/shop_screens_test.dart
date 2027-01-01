import 'dart:async';

import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/features/shop/presentation/screens/purchase_screen.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../../core/presentation/test_app.dart';
import '../../settings/fake_settings_repository.dart';
import '../shop_fakes.dart';

/// Lets providers resolve and rebuilt widgets lay out, a few frames apart.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _rows = [
  'Earthy theme pack',
  'Pastel theme pack',
  'Amoled theme pack',
  'Buy me a coffee',
  'Restore purchases',
];

void main() {
  late FakeInAppPurchase iap;
  late FakeSecureStorage storage;
  late FakeSettingsRepository settings;

  setUp(() {
    iap = FakeInAppPurchase(
      products: [
        product('theme_earthy'),
        product('theme_pastel'),
        product('support_coffee', price: r'$2.99'),
      ],
    );
    storage = FakeSecureStorage();
    settings = FakeSettingsRepository();
  });

  /// The Shop as a page of its own; returns once its first frame is up.
  Future<ProviderContainer> pumpShop(
    WidgetTester tester, {
    TargetPlatform platform = TargetPlatform.android,
    double textScale = 1,
    Size size = const Size(400, 900),
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const PurchaseScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await pumpTestApp(
      tester,
      router: router,
      textScale: textScale,
      size: size,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        debugUnlockAllThemesProvider.overrideWithValue(false),
        iapServiceProvider.overrideWith((ref) {
          final service = createService(
            iap: iap,
            storage: storage,
            platform: platform,
          );
          ref.onDispose(service.dispose);
          unawaited(service.start());
          return service;
        }),
      ],
    );
    return ProviderScope.containerOf(
      tester.element(find.byType(PurchaseScreen)),
    );
  }

  Finder row(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byType(SettingRow),
  );

  Finder inRow(String label, Finder finder) =>
      find.descendant(of: row(label), matching: finder);

  /// The pill a row shows now (the slot also holds invisible stand-ins that
  /// reserve its size).
  Finder pill(String label, String text) =>
      inRow(label, find.text(text)).hitTestable();

  Map<String, Rect> rowRects(WidgetTester tester) => {
    for (final label in _rows) label: tester.getRect(row(label)),
  };

  group('while the store answers', () {
    testWidgets('every row is there from the first frame, saying Loading…', (
      tester,
    ) async {
      iap.queryGate = Completer<void>();
      await pumpShop(tester);

      for (final label in _rows) {
        expect(row(label), findsOneWidget, reason: label);
      }
      for (final pack in _rows.take(3)) {
        expect(inRow(pack, find.text('Loading…')), findsOneWidget);
      }
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      iap.queryGate!.complete();
      await settle(tester);
    });

    testWidgets('rows keep their rects when the products arrive', (
      tester,
    ) async {
      iap.queryGate = Completer<void>();
      await pumpShop(tester);
      final loading = rowRects(tester);

      iap.queryGate!.complete();
      await settle(tester);

      expect(inRow('Earthy theme pack', find.text('Locked')), findsOneWidget);
      expect(inRow('Earthy theme pack', find.text(r'$0.99')), findsOneWidget);
      expect(inRow('Amoled theme pack', find.text('Unavailable')), findsOne);
      expect(inRow('Buy me a coffee', find.text(r'$2.99')), findsOneWidget);
      expect(rowRects(tester), loading);
    });

    testWidgets('a load failure says so in place; Retry loads the shop', (
      tester,
    ) async {
      iap.available = false;
      await pumpShop(tester);
      final first = rowRects(tester);
      await settle(tester);

      for (final pack in _rows.take(3)) {
        expect(inRow(pack, find.text("Couldn't load")), findsOneWidget);
      }
      expect(
        inRow(
          'Restore purchases',
          find.text(
            "Couldn't load the shop. Check your connection and try again.",
          ),
        ),
        findsOneWidget,
      );
      // The tip can still be given on the support page.
      expect(pill('Buy me a coffee', 'Open'), findsOneWidget);
      expect(pill('Restore purchases', 'Restore'), findsNothing);
      for (final label in _rows.take(4)) {
        expect(tester.getRect(row(label)), first[label], reason: label);
      }

      iap.available = true;
      await tester.tap(pill('Restore purchases', 'Retry'));
      await settle(tester);

      expect(inRow('Earthy theme pack', find.text(r'$0.99')), findsOneWidget);
      expect(pill('Restore purchases', 'Retry'), findsNothing);
      expect(pill('Restore purchases', 'Restore'), findsOneWidget);
    });
  });

  group('outcomes appear on their own row', () {
    testWidgets('a purchase: Purchasing…, then unlocked with Use', (
      tester,
    ) async {
      final container = await pumpShop(tester);
      await settle(tester);
      final rects = rowRects(tester);

      await tester.tap(inRow('Earthy theme pack', find.text(r'$0.99')));
      await tester.pump();
      expect(
        inRow('Earthy theme pack', find.text('Purchasing…')),
        findsOneWidget,
      );

      iap.deliver([purchase('theme_earthy')]);
      await settle(tester);

      final line = inRow(
        'Earthy theme pack',
        find.text('Earthy theme pack unlocked'),
      );
      expect(line, findsOneWidget);
      expect(
        tester.widget<Text>(line).style!.color,
        tester.element(line).palette.accentText,
      );
      expect(find.byType(SnackBar), findsNothing);
      // The other rows did not move.
      for (final label in _rows.skip(1)) {
        expect(tester.getRect(row(label)).height, rects[label]!.height);
      }

      await tester.tap(pill('Earthy theme pack', 'Use'));
      await tester.pump();

      expect(container.read(themeProvider).currentTheme, AppThemes.earthy);
      expect(inRow('Earthy theme pack', find.text('In use')), findsOneWidget);
      expect(
        inRow('Earthy theme pack', find.byType(PillButton).hitTestable()),
        findsNothing,
      );
    });

    testWidgets('a cancel the store reports without a product lands on the '
        'row that was bought', (tester) async {
      await pumpShop(tester);
      await settle(tester);

      await tester.tap(inRow('Pastel theme pack', find.text(r'$0.99')));
      await tester.pump();
      iap.deliver([playFlowResult(PurchaseStatus.canceled)]);
      await settle(tester);

      expect(
        inRow('Pastel theme pack', find.text('Purchase cancelled')),
        findsOneWidget,
      );
      expect(find.text('Purchase cancelled'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a coffee tip thanks on the coffee row', (tester) async {
      await pumpShop(tester);
      await settle(tester);

      await tester.tap(inRow('Buy me a coffee', find.text(r'$2.99')));
      await tester.pump();
      iap.deliver([purchase('support_coffee')]);
      await settle(tester);

      expect(
        inRow('Buy me a coffee', find.text('Thanks for the coffee!')),
        findsOneWidget,
      );
    });

    testWidgets('a restore reports its count on the restore row', (
      tester,
    ) async {
      await pumpShop(tester);
      await settle(tester);
      iap.owned = [
        purchase('theme_earthy', status: PurchaseStatus.restored),
        purchase('theme_pastel', status: PurchaseStatus.restored),
      ];

      await tester.tap(pill('Restore purchases', 'Restore'));
      await settle(tester);

      expect(
        inRow('Restore purchases', find.text('Restored 2 theme packs')),
        findsOneWidget,
      );
      expect(inRow('Earthy theme pack', find.text('Owned')), findsOneWidget);
      expect(pill('Pastel theme pack', 'Use'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('an empty restore says there was nothing to restore', (
      tester,
    ) async {
      await pumpShop(tester);
      await settle(tester);

      await tester.tap(pill('Restore purchases', 'Restore'));
      await settle(tester);

      expect(
        inRow('Restore purchases', find.text('Nothing to restore')),
        findsOneWidget,
      );
    });
  });

  testWidgets('each row is one node; a pack in use is not a button', (
    tester,
  ) async {
    settings.themeName = 'Earthy';
    iap.owned = [purchase('theme_earthy', status: PurchaseStatus.restored)];
    final handle = tester.ensureSemantics();
    await pumpShop(tester);
    await settle(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Earthy theme pack\nIn use')),
      isNot(isSemantics(isButton: true)),
    );
    // The row's text and its pill are announced together.
    expect(
      tester.getSemantics(find.bySemanticsLabel('Pastel theme pack\nLocked')),
      isSemantics(
        label: 'Pastel theme pack\nLocked\n\$0.99',
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('without purchases: a first row says so, nothing is sold', (
    tester,
  ) async {
    await pumpShop(tester, platform: TargetPlatform.windows);
    final first = tester.getRect(
      find.text('Purchases are available in the Android app.'),
    );
    await settle(tester);

    expect(first.top, lessThan(tester.getRect(row(_rows.first)).top));
    expect(find.text('Unavailable'), findsNWidgets(3));
    expect(pill('Buy me a coffee', 'Open'), findsOneWidget);
    expect(find.text('Restore purchases'), findsNothing);
    expect(iap.calls, isEmpty);
  });

  testWidgets('fits 320×640 at 200% text without overflow', (tester) async {
    await pumpShop(tester, textScale: 2, size: const Size(320, 640));
    await settle(tester);

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -4000),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Restore purchases'), findsOneWidget);
  });
}
