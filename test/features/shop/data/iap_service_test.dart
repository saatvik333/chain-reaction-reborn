import 'dart:convert';

import 'package:chain_reaction/features/shop/data/services/iap_service.dart';
import 'package:chain_reaction/features/shop/domain/entities/shop_event.dart';
import 'package:chain_reaction/features/shop/domain/shop_products.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';

import '../shop_fakes.dart';

void main() {
  late FakeInAppPurchase iap;
  late FakeSecureStorage storage;
  late IAPService service;
  late List<ShopEvent> events;

  setUp(() async {
    iap = FakeInAppPurchase();
    storage = FakeSecureStorage();
    service = createService(iap: iap, storage: storage);
    events = [];
    service.events.listen(events.add);
    await service.start();
    events.clear();
    iap.calls.clear();
  });

  tearDown(() => service.dispose());

  group('start', () {
    test('subscribes, then re-queries owned purchases', () async {
      final fresh = FakeInAppPurchase();
      final freshService = createService(iap: fresh, storage: storage);
      addTearDown(freshService.dispose);

      await freshService.start();

      expect(fresh.calls, ['purchaseStream', 'restorePurchases']);
    });

    test('grants and acknowledges a purchase the store re-delivers', () async {
      final fresh = FakeInAppPurchase()
        ..owned = [
          purchase('theme_earthy', status: PurchaseStatus.restored),
        ];
      final freshService = createService(iap: fresh, storage: storage);
      addTearDown(freshService.dispose);

      await freshService.start();

      expect(storage.ledgerProductIds, {'theme_earthy'});
      expect(fresh.completed.map((p) => p.productID), ['theme_earthy']);
    });
  });

  group('a purchased theme pack', () {
    test('is recorded before it is completed, and completed once', () async {
      Set<String>? recordedAtCompletion;
      iap
        ..onComplete = ((_) => recordedAtCompletion = storage.ledgerProductIds)
        ..deliver([purchase('theme_earthy')]);
      await pumpEventQueue();

      expect(recordedAtCompletion, {'theme_earthy'});
      expect(iap.completed, hasLength(1));
      expect(events, [const ShopEvent.purchaseCompleted('theme_earthy')]);
      expect(await service.ownedThemeProductIds(), {'theme_earthy'});
    });

    test('keys the ledger by the Play purchase token', () async {
      iap.deliver([purchase('theme_earthy', token: 'play-token')]);
      await pumpEventQueue();

      final ledger = jsonDecode(storage.values[ledgerKey]!) as Map;
      expect(ledger, {'play-token': 'theme_earthy'});
    });

    test(
      'that is still granted when the acknowledgement fails (retried on the '
      'next sync)',
      () async {
        iap
          ..acknowledgeResponse = BillingResponse.serviceUnavailable
          ..deliver([purchase('theme_earthy')]);
        await pumpEventQueue();

        expect(storage.ledgerProductIds, {'theme_earthy'});
        expect(events, [const ShopEvent.purchaseCompleted('theme_earthy')]);
      },
    );
  });

  test(
    'a purchase failing validation is not completed and is reported',
    () async {
      iap.deliver([purchase('theme_earthy', localData: '')]);
      await pumpEventQueue();

      expect(iap.completed, isEmpty);
      expect(storage.ledgerProductIds, isEmpty);
      expect(events, [
        const ShopEvent.purchaseFailed(
          'theme_earthy',
          ShopFailure.verification,
        ),
      ]);
    },
  );

  test('a purchase that cannot be saved is not completed', () async {
    storage.failingWrites = 1;

    iap.deliver([purchase('theme_earthy'), purchase('theme_pastel')]);
    await pumpEventQueue();

    // The failure is isolated to its own purchase.
    expect(iap.completed.map((p) => p.productID), ['theme_pastel']);
    expect(storage.ledgerProductIds, {'theme_pastel'});
    expect(events, [
      const ShopEvent.purchaseFailed('theme_earthy', ShopFailure.notSaved),
      const ShopEvent.purchaseCompleted('theme_pastel'),
    ]);
  });

  group('purchase flow', () {
    test('a cancelled sheet returns the product to idle', () async {
      await service.buy(product('theme_earthy'));
      expect(service.flowStatuses, {
        'theme_earthy': PurchaseFlowStatus.purchasing,
      });

      iap.deliver([playFlowResult(PurchaseStatus.canceled)]);
      await pumpEventQueue();

      expect(service.flowStatuses, isEmpty);
      expect(events, [const ShopEvent.purchaseCancelled('theme_earthy')]);
      expect(iap.completed, isEmpty);
    });

    test('a pending payment is pending until it clears', () async {
      await service.buy(product('theme_earthy'));

      iap.deliver([purchase('theme_earthy', status: PurchaseStatus.pending)]);
      await pumpEventQueue();

      expect(service.flowStatuses, {
        'theme_earthy': PurchaseFlowStatus.pending,
      });
      expect(events, [const ShopEvent.purchasePending('theme_earthy')]);
      expect(iap.completed, isEmpty);

      iap.deliver([purchase('theme_earthy')]);
      await pumpEventQueue();

      expect(service.flowStatuses, isEmpty);
      expect(storage.ledgerProductIds, {'theme_earthy'});
    });

    test(
      'a sheet that fails to open is reported and returns to idle',
      () async {
        iap.launchResult = false;

        await service.buy(product('theme_earthy'));
        await pumpEventQueue();

        expect(service.flowStatuses, isEmpty);
        expect(events, [
          const ShopEvent.purchaseFailed(
            'theme_earthy',
            ShopFailure.notStarted,
          ),
        ]);
      },
    );

    test('a store error is mapped and attributed to the open sheet', () async {
      await service.buy(product('theme_earthy'));

      iap.deliver([
        playFlowResult(
          PurchaseStatus.error,
          message: BillingResponse.networkError.toString(),
        ),
      ]);
      await pumpEventQueue();

      expect(service.flowStatuses, isEmpty);
      expect(events, [
        const ShopEvent.purchaseFailed('theme_earthy', ShopFailure.network),
      ]);
    });

    test('"already owned" restores what the user owns', () async {
      iap.owned = [purchase('theme_earthy', status: PurchaseStatus.restored)];
      await service.buy(product('theme_earthy'));

      iap.deliver([
        playFlowResult(
          PurchaseStatus.error,
          message: BillingResponse.itemAlreadyOwned.toString(),
        ),
      ]);
      await pumpEventQueue();

      expect(storage.ledgerProductIds, {'theme_earthy'});
      expect(events, [
        const ShopEvent.purchaseFailed(
          'theme_earthy',
          ShopFailure.alreadyOwned,
        ),
        const ShopEvent.purchaseRestored('theme_earthy'),
        const ShopEvent.restoreCompleted(1),
      ]);
    });
  });

  group('restore', () {
    test('with nothing owned reports zero', () async {
      await service.restorePurchases();
      await pumpEventQueue();

      expect(events, [const ShopEvent.restoreCompleted(0)]);
      expect(service.flowStatuses, isEmpty);
    });

    test('counts the theme packs the store confirmed', () async {
      iap.owned = [
        purchase('theme_earthy', status: PurchaseStatus.restored),
        purchase('theme_pastel', status: PurchaseStatus.restored),
      ];

      await service.restorePurchases();
      await pumpEventQueue();

      expect(events.last, const ShopEvent.restoreCompleted(2));
      expect(storage.ledgerProductIds, {'theme_earthy', 'theme_pastel'});
    });

    test('reports a store failure', () async {
      iap.restoreError = InAppPurchaseException(
        source: 'google_play',
        code: 'restore_transactions_failed',
        message: 'BillingResponse.serviceUnavailable',
      );

      await service.restorePurchases();
      await pumpEventQueue();

      expect(events, [const ShopEvent.restoreFailed()]);
    });

    test(
      'does not grant an order Google Play lists as pending, even though the '
      'plugin marks it restored',
      () async {
        iap.owned = [playPendingRestored('theme_earthy')];

        await service.restorePurchases();
        await pumpEventQueue();

        expect(storage.ledgerProductIds, isEmpty);
        expect(iap.completed, isEmpty);
        expect(service.flowStatuses, {
          'theme_earthy': PurchaseFlowStatus.pending,
        });
        expect(events.last, const ShopEvent.restoreCompleted(0));
      },
    );

    test('clears a pending order the store no longer lists', () async {
      iap.deliver([purchase('theme_earthy', status: PurchaseStatus.pending)]);
      await pumpEventQueue();

      await service.syncPurchases();

      expect(service.flowStatuses, isEmpty);
    });
  });

  group('coffee tip', () {
    test('is bought without auto-consume and consumed explicitly', () async {
      await service.buy(product(kCoffeeProductId));
      iap.deliver([purchase(kCoffeeProductId)]);
      await pumpEventQueue();

      expect(
        iap.calls.first,
        'buyConsumable:$kCoffeeProductId:autoConsume=false',
      );
      expect(iap.androidAddition.consumed.map((p) => p.productID), [
        kCoffeeProductId,
      ]);
      // Consuming is Google Play's completion; acknowledging would fail.
      expect(iap.completed, isEmpty);
      expect(storage.ledgerProductIds, isEmpty);
      expect(events, [const ShopEvent.purchaseCompleted(kCoffeeProductId)]);
    });

    test('redelivered by a restore is consumed silently', () async {
      iap.owned = [purchase(kCoffeeProductId, status: PurchaseStatus.restored)];

      await service.restorePurchases();
      await pumpEventQueue();

      expect(iap.androidAddition.consumed, hasLength(1));
      expect(events, [const ShopEvent.restoreCompleted(0)]);
    });
  });

  test('where purchases are unsupported, never calls the plugin', () async {
    final unsupportedIap = FakeInAppPurchase();
    final unsupported = createService(
      iap: unsupportedIap,
      storage: storage,
      platform: TargetPlatform.linux,
    );
    addTearDown(unsupported.dispose);

    await unsupported.start();
    await unsupported.restorePurchases();
    await unsupported.buy(product('theme_earthy'));

    expect(unsupported.isSupported, isFalse);
    expect(await unsupported.loadProducts(), isEmpty);
    expect(await unsupported.ownedThemeProductIds(), isEmpty);
    expect(unsupportedIap.calls, isEmpty);
  });

  group('loadProducts', () {
    test('returns what the store sells', () async {
      final products = await service.loadProducts();

      expect(products.map((p) => p.id), ['theme_earthy', 'theme_pastel']);
    });

    test('throws when the store is unavailable', () {
      iap.available = false;

      expect(service.loadProducts, throwsA(isA<StoreUnavailableException>()));
    });
  });
}
