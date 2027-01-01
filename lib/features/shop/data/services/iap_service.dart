import 'dart:async';
import 'dart:developer';

import 'package:chain_reaction/features/shop/data/services/purchase_ledger.dart';
import 'package:chain_reaction/features/shop/data/services/purchase_validation_service.dart';
import 'package:chain_reaction/features/shop/domain/entities/shop_event.dart';
import 'package:chain_reaction/features/shop/domain/shop_products.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Thrown when the store can't be reached or rejects the product query.
class StoreUnavailableException implements Exception {
  const StoreUnavailableException([this.message]);

  final String? message;

  @override
  String toString() => 'StoreUnavailableException: ${message ?? 'no store'}';
}

/// Talks to the platform store and records theme pack entitlements.
///
/// One instance lives for the whole app (`iapServiceProvider`). [start] it
/// as early as possible: the store drops updates nobody listens to.
///
/// Purchases are supported on Android and iOS only. Elsewhere (web, desktop)
/// the service never calls the store plugin and reports nothing owned.
///
/// A purchase is completed (acknowledged) exactly when it is granted: a theme
/// pack once it is recorded in the [PurchaseLedger], the coffee tip once it
/// is consumed. A purchase that is not granted stays uncompleted, so Google
/// Play refunds it and the App Store re-delivers it.
class IAPService {
  IAPService({
    required this._ledger,
    InAppPurchase? iap,
    this._validator = const PurchaseValidationService(),
    TargetPlatform? platform,
  }) : _iapOverride = iap,
       _platform = platform ?? (kIsWeb ? null : defaultTargetPlatform);

  final PurchaseLedger _ledger;
  final InAppPurchase? _iapOverride;
  final PurchaseValidationService _validator;

  /// `null` on the web, where the OS reported by the browser is irrelevant.
  final TargetPlatform? _platform;

  /// Resolved on first use, so unsupported platforms never touch the plugin.
  late final InAppPurchase _iap = _iapOverride ?? InAppPurchase.instance;

  final StreamController<ShopEvent> _events =
      StreamController<ShopEvent>.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  Future<void>? _started;

  /// Store updates are handled one batch at a time, in arrival order.
  Future<void> _updates = Future<void>.value();

  /// Owned-purchase queries run one at a time, so each counts only its own
  /// results.
  Future<void> _queries = Future<void>.value();
  _QuerySession? _session;

  /// Product whose store purchase sheet is open; the store allows one.
  String? _activeProductId;
  final Set<String> _pendingProductIds = {};

  /// Whether this platform can make purchases at all.
  bool get isSupported =>
      _platform == TargetPlatform.android || _platform == TargetPlatform.iOS;

  bool get _isAndroid => _platform == TargetPlatform.android;

  /// One-off outcomes for the UI to report.
  Stream<ShopEvent> get events => _events.stream;

  /// Products with a purchase in progress; every other product is idle.
  Map<String, PurchaseFlowStatus> get flowStatuses => {
    for (final id in _pendingProductIds) id: PurchaseFlowStatus.pending,
    ?_activeProductId: PurchaseFlowStatus.purchasing,
  };

  /// Subscribes to store updates, then re-queries owned purchases so ones
  /// that were never granted or acknowledged are delivered again.
  ///
  /// Safe to call repeatedly; completes once the first query finished
  /// (successfully or not).
  Future<void> start() => _started ??= _start();

  Future<void> _start() async {
    if (!isSupported) return;
    _subscription = _iap.purchaseStream.listen(
      _enqueue,
      onError: _onStreamError,
    );
    await syncPurchases();
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    unawaited(_events.close());
  }

  /// Theme pack product IDs recorded as owned. Reads only the on-device
  /// ledger; always empty where purchases are unsupported.
  Future<Set<String>> ownedThemeProductIds() async {
    if (!isSupported) return const <String>{};
    final owned = await _ledger.ownedProductIds();
    return owned.intersection(kThemeProductIds);
  }

  /// Queries the store for everything the shop sells. Products the store
  /// doesn't know are missing from the result.
  ///
  /// Throws [StoreUnavailableException] when the store can't be reached.
  Future<List<ProductDetails>> loadProducts() async {
    if (!isSupported) return const [];
    if (!await _iap.isAvailable()) throw const StoreUnavailableException();

    final response = await _iap.queryProductDetails(kAllProductIds);
    if (response.error case final error?) {
      throw StoreUnavailableException(error.message);
    }
    if (response.notFoundIDs.isNotEmpty) {
      log('Products missing from the store: ${response.notFoundIDs}');
    }
    return response.productDetails;
  }

  /// Opens the store's purchase sheet for [product]; the outcome arrives on
  /// [events]. Does nothing while another purchase sheet is open.
  Future<void> buy(ProductDetails product) async {
    if (!isSupported || _activeProductId != null) return;
    _activeProductId = product.id;

    final param = PurchaseParam(productDetails: product);
    var launched = false;
    try {
      launched = product.id == kCoffeeProductId
          // Android consumes explicitly once granted (see _grantCoffee), so
          // restored and redelivered tips are consumed too; StoreKit requires
          // auto-consume.
          ? await _iap.buyConsumable(
              purchaseParam: param,
              autoConsume: !_isAndroid,
            )
          : await _iap.buyNonConsumable(purchaseParam: param);
    } on Object catch (e, st) {
      log(
        'Could not open the purchase of ${product.id}',
        error: e,
        stackTrace: st,
      );
    }

    // The store may already have reported (and cleared) this purchase.
    if (!launched && _activeProductId == product.id) {
      _activeProductId = null;
      _emit(ShopEvent.purchaseFailed(product.id, ShopFailure.notStarted));
    }
  }

  /// Asks the store for everything the user owns and records it, then
  /// reports [RestoreCompleted] or [RestoreFailed].
  Future<void> restorePurchases() async {
    if (!isSupported) return;
    try {
      final restored = await _queryOwnedPurchases();
      _emit(ShopEvent.restoreCompleted(restored));
    } on Object catch (e, st) {
      log('Restoring purchases failed', error: e, stackTrace: st);
      _emit(const ShopEvent.restoreFailed());
    }
  }

  /// Re-queries owned purchases without reporting a result. The store
  /// re-delivers purchases still waiting to be granted or acknowledged, which
  /// retries anything that failed earlier.
  Future<void> syncPurchases() async {
    if (!isSupported) return;
    try {
      await _queryOwnedPurchases();
    } on Object catch (e, st) {
      log('Syncing purchases failed', error: e, stackTrace: st);
    }
  }

  /// Returns how many theme packs the store confirmed.
  Future<int> _queryOwnedPurchases() {
    final result = _queries.then((_) => _runQuery());
    _queries = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<int> _runQuery() async {
    final session = _session = _QuerySession();
    try {
      await _iap.restorePurchases();
      // The store delivers what it found on the purchase stream: let that
      // batch arrive, then wait until it has been handled.
      await Future<void>.delayed(Duration.zero);
      await _updates;
      // Google Play's query lists every pending order, so any other is no
      // longer pending (declined or cancelled outside the app). StoreKit's
      // restore lists finished transactions only.
      if (_isAndroid) _pendingProductIds.retainWhere(session.pending.contains);
      return session.restoredThemes.length;
    } finally {
      _session = null;
    }
  }

  void _emit(ShopEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  void _onStreamError(Object error, StackTrace stackTrace) {
    log('Purchase stream error', error: error, stackTrace: stackTrace);
    final productId = _activeProductId;
    if (productId == null) return;
    _activeProductId = null;
    _emit(ShopEvent.purchaseFailed(productId, ShopFailure.unknown));
  }

  void _enqueue(List<PurchaseDetails> purchases) {
    _updates = _updates.then((_) => _handleAll(purchases));
  }

  Future<void> _handleAll(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      try {
        await _handle(purchase);
      } on Object catch (e, st) {
        log(
          'Failed to handle the purchase of ${purchase.productID}',
          error: e,
          stackTrace: st,
        );
        _emit(
          ShopEvent.purchaseFailed(_productIdOf(purchase), ShopFailure.unknown),
        );
      }
    }
  }

  /// Google Play reports cancellations and launch errors without a product
  /// ID; they belong to the open purchase sheet.
  String? _productIdOf(PurchaseDetails purchase) =>
      purchase.productID.isNotEmpty ? purchase.productID : _activeProductId;

  Future<void> _handle(PurchaseDetails purchase) async {
    final productId = _productIdOf(purchase);
    _pendingProductIds.remove(productId);
    if (_activeProductId == productId) _activeProductId = null;

    switch (_statusOf(purchase)) {
      case PurchaseStatus.pending:
        if (productId == null) return;
        _pendingProductIds.add(productId);
        _session?.pending.add(productId);
        _emit(ShopEvent.purchasePending(productId));
      case PurchaseStatus.canceled:
        await _finishUngranted(purchase);
        _emit(ShopEvent.purchaseCancelled(productId));
      case PurchaseStatus.error:
        await _finishUngranted(purchase);
        final reason = _failureOf(purchase.error);
        _emit(ShopEvent.purchaseFailed(productId, reason));
        // Typically a reinstall: fetch what the user owns.
        if (reason == ShopFailure.alreadyOwned) unawaited(restorePurchases());
      case PurchaseStatus.purchased:
      case PurchaseStatus.restored:
        await _grant(purchase);
    }
  }

  /// Google Play's restore marks every owned purchase `restored`, including
  /// orders whose payment hasn't cleared; trust the Play purchase state.
  PurchaseStatus _statusOf(PurchaseDetails purchase) {
    if (purchase is GooglePlayPurchaseDetails &&
        purchase.billingClientPurchase.purchaseState ==
            PurchaseStateWrapper.pending) {
      return PurchaseStatus.pending;
    }
    return purchase.status;
  }

  Future<void> _grant(PurchaseDetails purchase) async {
    final productId = purchase.productID;
    final isNew = purchase.status == PurchaseStatus.purchased;
    final purchaseKey = _isAndroid
        ? purchase.verificationData.serverVerificationData
        : purchase.purchaseID ?? '';

    if (purchaseKey.isEmpty || !await _validator.validate(purchase)) {
      log('The purchase of $productId failed validation; not completing it');
      _emit(ShopEvent.purchaseFailed(productId, ShopFailure.verification));
      return;
    }

    if (productId == kCoffeeProductId) {
      await _grantCoffee(purchase, isNew: isNew);
      return;
    }
    if (!kThemeProductIds.contains(productId)) {
      log('Not completing the purchase of unknown product $productId');
      return;
    }

    try {
      await _ledger.record(purchaseKey: purchaseKey, productId: productId);
    } on Object catch (e, st) {
      log(
        'Could not record the purchase of $productId; not completing it so '
        'the store delivers it again',
        error: e,
        stackTrace: st,
      );
      _emit(ShopEvent.purchaseFailed(productId, ShopFailure.notSaved));
      return;
    }

    await _complete(purchase);
    if (isNew) {
      _emit(ShopEvent.purchaseCompleted(productId));
    } else {
      _session?.restoredThemes.add(productId);
      _emit(ShopEvent.purchaseRestored(productId));
    }
  }

  /// The tip grants nothing but thanks: on Google Play consuming it is the
  /// completion (and lets the user tip again); StoreKit finishes it.
  Future<void> _grantCoffee(
    PurchaseDetails purchase, {
    required bool isNew,
  }) async {
    if (_isAndroid) {
      final result = await _iap
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>()
          .consumePurchase(purchase);
      if (result.responseCode != BillingResponse.ok) {
        // Play re-delivers the unconsumed tip on the next sync.
        log('Consuming the coffee tip failed: ${result.responseCode}');
      }
    } else {
      await _complete(purchase);
    }
    if (isNew) _emit(const ShopEvent.purchaseCompleted(kCoffeeProductId));
  }

  /// StoreKit keeps failed and cancelled transactions queued until they are
  /// finished; nothing was charged. Google Play has nothing to acknowledge.
  Future<void> _finishUngranted(PurchaseDetails purchase) async {
    if (!_isAndroid) await _complete(purchase);
  }

  /// Completes [purchase] with the store. A failure is only logged: the store
  /// keeps delivering an unacknowledged purchase, so the next sync retries.
  Future<void> _complete(PurchaseDetails purchase) async {
    if (!purchase.pendingCompletePurchase) return;
    try {
      // Typed `Future<void>`, but Google Play returns the acknowledgement's
      // BillingResultWrapper instead of throwing.
      final result = await (_iap.completePurchase(purchase) as Future<Object?>);
      if (result is BillingResultWrapper &&
          result.responseCode != BillingResponse.ok) {
        log(
          'Acknowledging ${purchase.productID} failed: ${result.responseCode}',
        );
      }
    } on Object catch (e, st) {
      log(
        'Completing ${purchase.productID} failed',
        error: e,
        stackTrace: st,
      );
    }
  }

  /// Google Play reports the billing response code as the error message.
  static ShopFailure _failureOf(IAPError? error) {
    final message = error?.message;
    final response = BillingResponse.values
        .where((code) => code.toString() == message)
        .firstOrNull;
    return switch (response) {
      BillingResponse.itemAlreadyOwned => ShopFailure.alreadyOwned,
      BillingResponse.networkError ||
      BillingResponse.serviceDisconnected ||
      BillingResponse.serviceUnavailable ||
      BillingResponse.serviceTimeout => ShopFailure.network,
      BillingResponse.billingUnavailable ||
      BillingResponse.featureNotSupported => ShopFailure.storeUnavailable,
      BillingResponse.itemUnavailable => ShopFailure.productUnavailable,
      _ => ShopFailure.unknown,
    };
  }
}

/// What one owned-purchase query found.
class _QuerySession {
  final Set<String> restoredThemes = {};
  final Set<String> pending = {};
}
