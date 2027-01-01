import 'dart:async';

import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/shop/data/services/iap_service.dart';
import 'package:chain_reaction/features/shop/data/services/purchase_ledger.dart';
import 'package:chain_reaction/features/shop/domain/entities/shop_event.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shop_provider.freezed.dart';
part 'shop_provider.g.dart';

/// Whether every theme can be selected without owning it: true in debug
/// builds, so themes can be tried out. Purchases still go through the store.
@Riverpod(keepAlive: true)
bool debugUnlockAllThemes(Ref ref) => kDebugMode;

/// The app-wide [IAPService]. `main()` creates it at startup so no store
/// update is missed.
@Riverpod(keepAlive: true)
IAPService iapService(Ref ref) {
  final service = IAPService(ledger: PurchaseLedger());
  ref.onDispose(service.dispose);
  unawaited(service.start());
  if (service.isSupported) {
    // Pending payments and Play Store promo codes complete while the app is
    // in the background; pick them up on return.
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(service.syncPurchases()),
    );
    ref.onDispose(lifecycle.dispose);
  }
  return service;
}

/// Theme pack product IDs the user owns, read from the on-device ledger.
///
/// Never waits on the store or the network; reloads whenever the store
/// grants a purchase.
@Riverpod(keepAlive: true)
Future<Set<String>> ownedThemes(Ref ref) {
  final service = ref.watch(iapServiceProvider);
  final subscription = service.events.listen((event) {
    if (event is PurchaseCompleted || event is PurchaseRestored) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(subscription.cancel);
  return service.ownedThemeProductIds();
}

/// Reverts an active premium theme the user doesn't own to
/// [AppThemes.defaultTheme], once the startup purchase sync has settled what
/// is owned. Off while [debugUnlockAllThemesProvider] unlocks every theme.
@Riverpod(keepAlive: true)
void themeOwnershipGuard(Ref ref) {
  if (ref.watch(debugUnlockAllThemesProvider)) return;
  final service = ref.watch(iapServiceProvider);
  var settled = false;

  void enforce() {
    // Skip while ownership is loading or reloading (Riverpod keeps a
    // reloading provider as AsyncData with isLoading): a stale value could
    // revert a theme the sync just restored.
    final owned = switch (ref.read(ownedThemesProvider)) {
      AsyncData(:final value, isLoading: false) => value,
      _ => null,
    };
    if (!settled || owned == null) return;
    final theme = ref.read(themeProvider).currentTheme;
    if (theme.isPremium && !owned.contains(theme.productId)) {
      ref.read(themeProvider.notifier).setTheme(AppThemes.defaultTheme);
    }
  }

  ref
    ..listen(ownedThemesProvider, (_, _) => enforce())
    ..listen(
      themeProvider.select((state) => state.currentTheme),
      (_, _) => enforce(),
    );
  unawaited(
    service.start().then((_) {
      if (!ref.mounted) return;
      settled = true;
      enforce();
    }),
  );
}

/// Shop data plus the progress of purchases and restores.
@freezed
abstract class ShopState with _$ShopState {
  const factory ShopState({
    /// Whether this platform can make purchases at all.
    @Default(true) bool isSupported,

    /// Store products by ID; an ID missing here is not for sale right now.
    @Default(<String, ProductDetails>{}) Map<String, ProductDetails> products,

    /// Products with a purchase in progress; every other product is idle.
    @Default(<String, PurchaseFlowStatus>{})
    Map<String, PurchaseFlowStatus> flowStatuses,

    /// Whether a restore the user asked for is running.
    @Default(false) bool isRestoring,
  }) = _ShopState;
  const ShopState._();

  PurchaseFlowStatus statusOf(String productId) =>
      flowStatuses[productId] ?? PurchaseFlowStatus.idle;

  /// Whether a store purchase sheet is open; the store allows one at a time.
  bool get isPurchasing =>
      flowStatuses.containsValue(PurchaseFlowStatus.purchasing);
}

/// A load failure shows an error with Retry instead of retrying silently
/// behind a spinner.
Duration? _noRetry(int retryCount, Object error) => null;

/// Store products for the shop UI. Only a failed product load is an error;
/// purchase and restore outcomes arrive as [ShopEvent]s on
/// [IAPService.events].
@Riverpod(retry: _noRetry)
class ShopNotifier extends _$ShopNotifier {
  IAPService get _service => ref.read(iapServiceProvider);

  @override
  Future<ShopState> build() async {
    final service = ref.watch(iapServiceProvider);
    final subscription = service.events.listen((_) => _syncFlowStatuses());
    ref.onDispose(subscription.cancel);

    if (!service.isSupported) return const ShopState(isSupported: false);
    final products = await service.loadProducts();
    return ShopState(
      products: {for (final product in products) product.id: product},
      flowStatuses: service.flowStatuses,
    );
  }

  /// Opens the store's purchase sheet for [product].
  Future<void> buy(ProductDetails product) async {
    final launch = _service.buy(product);
    _syncFlowStatuses();
    await launch;
    _syncFlowStatuses();
  }

  Future<void> restorePurchases() async {
    final restore = _service.restorePurchases();
    _update((state) => state.copyWith(isRestoring: true));
    await restore;
    _update((state) => state.copyWith(isRestoring: false));
  }

  void _syncFlowStatuses() =>
      _update((state) => state.copyWith(flowStatuses: _service.flowStatuses));

  /// Applies [change] to loaded data. Ignored while loading, after a load
  /// failure (the next build takes a fresh snapshot) and once disposed.
  void _update(ShopState Function(ShopState state) change) {
    if (!ref.mounted) return;
    if (state case AsyncData(:final value)) state = AsyncData(change(value));
  }
}
