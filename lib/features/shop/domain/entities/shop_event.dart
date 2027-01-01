import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop_event.freezed.dart';

/// Why a purchase did not go through.
enum ShopFailure {
  /// The store says the user already owns the item.
  alreadyOwned,

  /// The device could not reach the store.
  network,

  /// The store is not available on this device (for example, not signed in).
  storeUnavailable,

  /// The store does not sell this item right now.
  productUnavailable,

  /// The purchase failed the on-device checks, so it was not completed.
  verification,

  /// The purchase could not be saved on the device, so it was not completed.
  notSaved,

  /// The store's purchase sheet could not be opened.
  notStarted,

  /// Any other store error.
  unknown,
}

/// Where a product's purchase stands.
enum PurchaseFlowStatus {
  /// Nothing in progress.
  idle,

  /// The store's purchase sheet is open.
  purchasing,

  /// The store accepted the order but the payment has not cleared yet.
  pending,
}

/// One-off outcomes from the store, for the UI to report.
@freezed
sealed class ShopEvent with _$ShopEvent {
  /// A new purchase was verified and granted: a theme pack was recorded, or
  /// the coffee tip was consumed.
  const factory ShopEvent.purchaseCompleted(String productId) =
      PurchaseCompleted;

  /// The store re-delivered an owned theme pack and it was recorded again.
  const factory ShopEvent.purchaseRestored(String productId) = PurchaseRestored;

  /// The store accepted the order; the payment has not cleared yet.
  const factory ShopEvent.purchasePending(String productId) = PurchasePending;

  /// The user closed the purchase sheet. [productId] is null when the store
  /// did not say which purchase it was.
  const factory ShopEvent.purchaseCancelled(String? productId) =
      PurchaseCancelled;

  /// The purchase did not go through. [productId] is null when the store did
  /// not say which purchase it was.
  const factory ShopEvent.purchaseFailed(
    String? productId,
    ShopFailure reason,
  ) = PurchaseFailed;

  /// A restore the user asked for finished; the store confirmed
  /// [restoredCount] theme packs.
  const factory ShopEvent.restoreCompleted(int restoredCount) =
      RestoreCompleted;

  /// A restore the user asked for could not reach the store.
  const factory ShopEvent.restoreFailed() = RestoreFailed;
}
