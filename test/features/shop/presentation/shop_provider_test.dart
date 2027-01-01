import 'dart:async';

import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/features/shop/domain/entities/shop_event.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shop_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeInAppPurchase iap;
  late FakeSecureStorage storage;

  setUp(() {
    iap = FakeInAppPurchase();
    storage = FakeSecureStorage();
  });

  Future<ProviderContainer> createContainer({
    Map<String, Object> savedSettings = const {},
    TargetPlatform platform = TargetPlatform.android,
    bool debugUnlock = false,
  }) async {
    SharedPreferences.setMockInitialValues(savedSettings);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        debugUnlockAllThemesProvider.overrideWithValue(debugUnlock),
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
    addTearDown(container.dispose);
    return container;
  }

  /// Keeps the auto-dispose shop alive and returns its loaded state.
  Future<ShopState> loadShop(ProviderContainer container) {
    final subscription = container.listen(shopProvider, (_, _) {});
    addTearDown(subscription.close);
    return container.read(shopProvider.future);
  }

  List<ShopEvent> recordEvents(ProviderContainer container) {
    final events = <ShopEvent>[];
    container.read(iapServiceProvider).events.listen(events.add);
    return events;
  }

  group('ShopNotifier', () {
    test(
      'keeps the loaded products when a purchase lands during the load',
      () async {
        iap.queryGate = Completer<void>();
        final container = await createContainer();
        final shopFuture = loadShop(container);

        iap.deliver([purchase('theme_earthy')]);
        await pumpEventQueue();
        iap.queryGate!.complete();
        final shop = await shopFuture;

        expect(shop.products.keys, {'theme_earthy', 'theme_pastel'});
        expect(await container.read(ownedThemesProvider.future), {
          'theme_earthy',
        });
      },
    );

    test(
      'a purchase sheet shows as purchasing, then idle once cancelled',
      () async {
        final container = await createContainer();
        final shop = await loadShop(container);

        await container
            .read(shopProvider.notifier)
            .buy(shop.products['theme_earthy']!);
        expect(
          container.read(shopProvider).value!.statusOf('theme_earthy'),
          PurchaseFlowStatus.purchasing,
        );

        iap.deliver([playFlowResult(PurchaseStatus.canceled)]);
        await pumpEventQueue();

        expect(
          container.read(shopProvider).value!.statusOf('theme_earthy'),
          PurchaseFlowStatus.idle,
        );
      },
    );

    test('a sheet that fails to open leaves the product idle', () async {
      iap.launchResult = false;
      final container = await createContainer();
      final shop = await loadShop(container);
      final events = recordEvents(container);

      await container
          .read(shopProvider.notifier)
          .buy(shop.products['theme_earthy']!);
      await pumpEventQueue();

      expect(container.read(shopProvider).value!.flowStatuses, isEmpty);
      expect(events, [
        const ShopEvent.purchaseFailed('theme_earthy', ShopFailure.notStarted),
      ]);
    });

    test(
      'restoring with nothing owned reports it and returns to idle',
      () async {
        final container = await createContainer();
        await loadShop(container);
        final events = recordEvents(container);

        final restore = container
            .read(shopProvider.notifier)
            .restorePurchases();
        expect(container.read(shopProvider).value!.isRestoring, isTrue);
        await restore;
        await pumpEventQueue();

        expect(container.read(shopProvider).value!.isRestoring, isFalse);
        expect(events, [const ShopEvent.restoreCompleted(0)]);
      },
    );

    test(
      'a store failure while loading is an error, not a retry loop',
      () async {
        iap.available = false;
        final container = await createContainer();
        final subscription = container.listen(shopProvider, (_, _) {});
        addTearDown(subscription.close);

        await expectLater(container.read(shopProvider.future), throwsException);
        await pumpEventQueue();

        expect(container.read(shopProvider), isA<AsyncError<ShopState>>());
      },
    );

    test('where purchases are unsupported, loads without the plugin', () async {
      final container = await createContainer(platform: TargetPlatform.linux);

      final shop = await loadShop(container);

      expect(shop.isSupported, isFalse);
      expect(shop.products, isEmpty);
      expect(await container.read(ownedThemesProvider.future), isEmpty);
      expect(iap.calls, isEmpty);
    });

    test(
      'leaving the shop mid-purchase does not update a disposed notifier',
      () async {
        iap.launchGate = Completer<void>();
        final container = await createContainer();
        final subscription = container.listen(shopProvider, (_, _) {});
        final shop = await container.read(shopProvider.future);
        final errors = <Object>[];

        await runZonedGuarded(() async {
          final buy = container
              .read(shopProvider.notifier)
              .buy(shop.products['theme_earthy']!);
          subscription.close();
          await pumpEventQueue();
          iap.launchGate!.complete();
          await buy;
          iap.deliver([purchase('theme_earthy')]);
          await pumpEventQueue();
        }, (error, _) => errors.add(error));

        expect(errors, isEmpty);
        expect(await container.read(ownedThemesProvider.future), {
          'theme_earthy',
        });
      },
    );
  });

  group('themeOwnershipGuard', () {
    test('reverts an unowned premium theme in release builds', () async {
      final container = await createContainer(
        savedSettings: {'themeName': AppThemes.earthy.name},
      );

      container.read(themeOwnershipGuardProvider);
      await pumpEventQueue();

      expect(
        container.read(themeProvider).currentTheme,
        AppThemes.defaultTheme,
      );
    });

    test('keeps a theme the startup sync restores', () async {
      iap.owned = [purchase('theme_earthy', status: PurchaseStatus.restored)];
      final container = await createContainer(
        savedSettings: {'themeName': AppThemes.earthy.name},
      );

      container.read(themeOwnershipGuardProvider);
      await pumpEventQueue();

      expect(container.read(themeProvider).currentTheme, AppThemes.earthy);
    });

    test('is off while debug builds unlock every theme', () async {
      final container = await createContainer(
        savedSettings: {'themeName': AppThemes.earthy.name},
        debugUnlock: true,
      );

      container
        ..listen(themeProvider, (_, _) {})
        ..read(themeOwnershipGuardProvider);
      await pumpEventQueue();

      expect(container.read(themeProvider).currentTheme, AppThemes.earthy);
    });
  });
}
