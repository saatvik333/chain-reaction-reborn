import 'dart:async';
import 'dart:convert';

import 'package:chain_reaction/features/shop/data/services/iap_service.dart';
import 'package:chain_reaction/features/shop/data/services/purchase_ledger.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Key the [PurchaseLedger] stores its JSON under.
const ledgerKey = 'theme_entitlements';

/// A store that records every call and is driven by the test.
class FakeInAppPurchase implements InAppPurchase {
  FakeInAppPurchase({List<ProductDetails>? products})
    : products = products ?? [product('theme_earthy'), product('theme_pastel')];

  final StreamController<List<PurchaseDetails>> _updates =
      StreamController<List<PurchaseDetails>>.broadcast();

  /// Every plugin member the code under test touched, in order.
  final List<String> calls = [];

  List<ProductDetails> products;
  bool available = true;
  bool launchResult = true;

  /// When set, product queries and purchase launches wait for it.
  Completer<void>? queryGate;
  Completer<void>? launchGate;

  /// What `restorePurchases` delivers on the purchase stream.
  List<PurchaseDetails> owned = [];
  Exception? restoreError;

  final List<PurchaseDetails> completed = [];

  /// Called with each purchase as it is completed.
  void Function(PurchaseDetails purchase)? onComplete;
  BillingResponse acknowledgeResponse = BillingResponse.ok;

  final FakeAndroidAddition androidAddition = FakeAndroidAddition();

  /// Simulates the store pushing [purchases] on the purchase stream.
  void deliver(List<PurchaseDetails> purchases) => _updates.add(purchases);

  @override
  Stream<List<PurchaseDetails>> get purchaseStream {
    calls.add('purchaseStream');
    return _updates.stream;
  }

  @override
  Future<bool> isAvailable() async {
    calls.add('isAvailable');
    return available;
  }

  @override
  Future<ProductDetailsResponse> queryProductDetails(
    Set<String> identifiers,
  ) async {
    calls.add('queryProductDetails');
    await queryGate?.future;
    final found = products.where((p) => identifiers.contains(p.id)).toList();
    return ProductDetailsResponse(
      productDetails: found,
      notFoundIDs: identifiers
          .difference(found.map((p) => p.id).toSet())
          .toList(),
    );
  }

  @override
  Future<bool> buyNonConsumable({required PurchaseParam purchaseParam}) async {
    calls.add('buyNonConsumable:${purchaseParam.productDetails.id}');
    await launchGate?.future;
    return launchResult;
  }

  @override
  Future<bool> buyConsumable({
    required PurchaseParam purchaseParam,
    bool autoConsume = true,
  }) async {
    calls.add(
      'buyConsumable:${purchaseParam.productDetails.id}:autoConsume=$autoConsume',
    );
    return launchResult;
  }

  /// Returns a BillingResultWrapper, as Google Play does.
  @override
  Future<void> completePurchase(PurchaseDetails purchase) {
    calls.add('completePurchase:${purchase.productID}');
    onComplete?.call(purchase);
    completed.add(purchase);
    return Future<BillingResultWrapper>.value(
      BillingResultWrapper(responseCode: acknowledgeResponse),
    );
  }

  @override
  Future<void> restorePurchases({String? applicationUserName}) async {
    calls.add('restorePurchases');
    if (restoreError case final error?) throw error;
    _updates.add(List.of(owned));
  }

  @override
  Future<String> countryCode() async => 'US';

  /// `getPlatformAddition` returns the fake Google Play addition.
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #getPlatformAddition) {
      calls.add('getPlatformAddition');
      return androidAddition;
    }
    return super.noSuchMethod(invocation);
  }
}

class FakeAndroidAddition implements InAppPurchaseAndroidPlatformAddition {
  final List<PurchaseDetails> consumed = [];
  BillingResponse consumeResponse = BillingResponse.ok;

  @override
  Future<BillingResultWrapper> consumePurchase(PurchaseDetails purchase) async {
    consumed.add(purchase);
    return BillingResultWrapper(responseCode: consumeResponse);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// In-memory secure storage that can be told to fail.
class FakeSecureStorage implements FlutterSecureStorage {
  final Map<String, String> values = {};

  /// Number of upcoming writes that throw.
  int failingWrites = 0;
  bool failReads = false;

  /// The product IDs recorded in the ledger.
  Set<String> get ledgerProductIds => switch (values[ledgerKey]) {
    final String raw =>
      (jsonDecode(raw) as Map<String, dynamic>).values.cast<String>().toSet(),
    null => const {},
  };

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failReads) throw StateError('storage read failed');
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failingWrites > 0) {
      failingWrites--;
      throw StateError('storage write failed');
    }
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

ProductDetails product(String id, {String price = r'$0.99'}) => ProductDetails(
  id: id,
  title: id,
  description: '',
  price: price,
  rawPrice: 0.99,
  currencyCode: 'USD',
);

/// A store purchase as the plugin reports it.
PurchaseDetails purchase(
  String productId, {
  PurchaseStatus status = PurchaseStatus.purchased,
  String? token,
  String localData = '{"orderId":"GPA.1"}',
  bool pendingComplete = true,
  IAPError? error,
}) =>
    PurchaseDetails(
        purchaseID: 'GPA.$productId',
        productID: productId,
        verificationData: PurchaseVerificationData(
          localVerificationData: localData,
          serverVerificationData: token ?? 'token-$productId',
          source: 'google_play',
        ),
        transactionDate: '0',
        status: status,
      )
      ..pendingCompletePurchase = pendingComplete
      ..error = error;

/// What Google Play's restore reports for an order whose payment hasn't
/// cleared: status `restored`, Play state `pending`.
GooglePlayPurchaseDetails playPendingRestored(String productId) =>
    GooglePlayPurchaseDetails(
      productID: productId,
      verificationData: PurchaseVerificationData(
        localVerificationData: '{"orderId":null}',
        serverVerificationData: 'token-$productId',
        source: 'google_play',
      ),
      transactionDate: '0',
      status: PurchaseStatus.restored,
      billingClientPurchase: PurchaseWrapper(
        orderId: '',
        packageName: 'xyz.saatvik.chain_reaction_reborn',
        purchaseTime: 0,
        purchaseToken: 'token-$productId',
        signature: '',
        products: [productId],
        isAutoRenewing: false,
        originalJson: '{"orderId":null}',
        isAcknowledged: false,
        purchaseState: PurchaseStateWrapper.pending,
      ),
    );

/// Google Play's report for a cancelled or failed purchase sheet, which
/// carries no product ID.
PurchaseDetails playFlowResult(PurchaseStatus status, {String? message}) =>
    PurchaseDetails(
        purchaseID: '',
        productID: '',
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'google_play',
        ),
        transactionDate: null,
        status: status,
      )
      ..error = message == null
          ? null
          : IAPError(
              source: 'google_play',
              code: 'purchase_error',
              message: message,
            );

IAPService createService({
  required FakeInAppPurchase iap,
  required FakeSecureStorage storage,
  TargetPlatform platform = TargetPlatform.android,
}) => IAPService(
  ledger: PurchaseLedger(storage: storage),
  iap: iap,
  platform: platform,
);
