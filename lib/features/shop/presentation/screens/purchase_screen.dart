import 'dart:async';
import 'dart:developer';

import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/shop/domain/entities/shop_event.dart';
import 'package:chain_reaction/features/shop/domain/shop_products.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

const String _supportCoffeeUrl = 'https://buymeacoffee.com/saatvik333';

/// Sells the theme packs and the coffee tip, and restores purchases.
///
/// Every row is there from the first frame and keeps its size: what the
/// store says (loading, prices, ownership, the outcome of a purchase or a
/// restore) appears in the row's second line and in its trailing pill slot.
/// A failed load says so on each product row, and the Restore row offers
/// Retry in place of Restore until the shop loads.
class PurchaseScreen extends ConsumerStatefulWidget {
  const PurchaseScreen({super.key});

  @override
  ConsumerState<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends ConsumerState<PurchaseScreen> {
  late final StreamSubscription<ShopEvent> _subscription;

  /// The latest store outcome per product, until that row is used again.
  final Map<String, ShopEvent> _outcomes = {};

  /// The latest restore outcome, until Restore is pressed again.
  ShopEvent? _restoreOutcome;

  /// The product last sent to the store: outcomes the store reports without
  /// a product belong to it.
  String? _lastBought;

  /// Opening the support page failed and its address was copied instead.
  bool _linkCopied = false;

  @override
  void initState() {
    super.initState();
    _subscription = ref.read(iapServiceProvider).events.listen(_onEvent);
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }

  void _onEvent(ShopEvent event) {
    if (!mounted) return;
    setState(() {
      switch (event) {
        case PurchaseCompleted(:final productId) ||
            PurchasePending(:final productId):
          _outcomes[productId] = event;
        case PurchaseCancelled(:final productId) ||
            PurchaseFailed(:final productId):
          if (productId ?? _lastBought case final id?) _outcomes[id] = event;
        // The row turns Owned; a restore reports once, as a count.
        case PurchaseRestored():
          break;
        case RestoreCompleted() || RestoreFailed():
          _restoreOutcome = event;
      }
    });
  }

  void _buy(ProductDetails product) {
    setState(() {
      _outcomes.remove(product.id);
      _lastBought = product.id;
      if (product.id == kCoffeeProductId) _linkCopied = false;
    });
    unawaited(ref.read(shopProvider.notifier).buy(product));
  }

  void _use(AppTheme pack) {
    setState(() => _outcomes.remove(pack.productId));
    ref.read(themeProvider.notifier).setTheme(pack);
  }

  void _restore() {
    setState(() => _restoreOutcome = null);
    unawaited(ref.read(shopProvider.notifier).restorePurchases());
  }

  void _retry() => ref
    ..invalidate(shopProvider)
    ..invalidate(ownedThemesProvider);

  Future<void> _openSupportLink() async {
    setState(() => _linkCopied = false);
    final uri = Uri.parse(_supportCoffeeUrl);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object catch (error, stackTrace) {
      log('Could not open $uri', error: error, stackTrace: stackTrace);
    }
    if (opened) return;

    await Clipboard.setData(const ClipboardData(text: _supportCoffeeUrl));
    if (mounted) setState(() => _linkCopied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeState = ref.watch(themeProvider);
    final shopAsync = ref.watch(shopProvider);
    final ownedAsync = ref.watch(ownedThemesProvider);
    final view = _ShopView(
      supported: ref.watch(iapServiceProvider).isSupported,
      shop: shopAsync.value,
      owned: ownedAsync.value,
      failed:
          (shopAsync.hasError && !shopAsync.isLoading) ||
          (ownedAsync.hasError && !ownedAsync.isLoading),
      retrying: shopAsync.hasError || ownedAsync.hasError,
    );

    return AppPage(
      title: l10n.shopTitle,
      rows: [
        if (!view.supported) SettingRow(label: l10n.purchasesUnsupported),
        for (final pack in AppThemes.all.where((t) => t.isPremium))
          _packRow(pack, view, themeState, l10n),
        _coffeeRow(view, l10n),
        if (view.supported) _restoreRow(view, l10n),
      ],
    );
  }

  Widget _packRow(
    AppTheme pack,
    _ShopView view,
    ThemeState themeState,
    AppLocalizations l10n,
  ) {
    final id = pack.productId!;
    final shop = view.shop;
    final product = shop?.products[id];
    final status = shop?.statusOf(id) ?? PurchaseFlowStatus.idle;
    final owned = view.owned?.contains(id);
    final inUse = themeState.currentTheme.name == pack.name;
    final outcome = _outcomeMessage(_outcomes[id], l10n);

    final (sub, alert) = switch (owned) {
      _ when status == PurchaseFlowStatus.purchasing => (
        l10n.purchasingLabel,
        false,
      ),
      _ when outcome != null => (outcome, true),
      true => (inUse ? l10n.themeInUse : l10n.ownedLabel, false),
      _ when !view.supported => (l10n.productUnavailableLabel, false),
      _ when view.failed => (l10n.shopItemLoadFailed, true),
      null => (l10n.shopLoading, false),
      _ when shop == null => (l10n.shopLoading, false),
      _ when status == PurchaseFlowStatus.pending => (
        l10n.purchasePendingLabel,
        false,
      ),
      _ when product == null => (l10n.productUnavailableLabel, false),
      false => (l10n.themePackLocked, false),
    };

    final PillButton? action;
    if (owned ?? false) {
      action = inUse
          ? null
          : PillButton(
              text: l10n.useTheme,
              compact: true,
              onTap: () => _use(pack),
            );
    } else if (product != null && status != PurchaseFlowStatus.pending) {
      action = PillButton(
        text: product.price,
        compact: true,
        onTap: shop!.isPurchasing ? null : () => _buy(product),
      );
    } else {
      action = null;
    }

    final isDark = themeState.isDarkMode;
    return _ShopRow(
      label: l10n.themePackTitle(pack.name),
      sub: sub,
      alert: alert,
      leading: ExcludeSemantics(
        child: ThemeSwatch(
          bg: pack.bg(isDark: isDark),
          orbs: pack.playerColors(isDark: isDark).take(3).toList(),
          ink: pack.fg(isDark: isDark),
          selected: false,
          label: l10n.themeLabel(pack.name),
          onTap: null,
        ),
      ),
      // No pill can ever appear where purchases are unsupported, so the name
      // gets the whole width there.
      reserve: view.supported ? [l10n.useTheme] : const [],
      action: action,
    );
  }

  /// The tip, bought in the store when it sells it, otherwise on the
  /// support page in the browser.
  Widget _coffeeRow(_ShopView view, AppLocalizations l10n) {
    final shop = view.shop;
    final product = shop?.products[kCoffeeProductId];
    final status = shop?.statusOf(kCoffeeProductId) ?? PurchaseFlowStatus.idle;
    final outcome = _outcomeMessage(_outcomes[kCoffeeProductId], l10n);

    final (sub, alert) = switch (status) {
      PurchaseFlowStatus.purchasing => (l10n.purchasingLabel, false),
      _ when _linkCopied => (l10n.linkCopiedToClipboard, true),
      _ when outcome != null => (outcome, true),
      PurchaseFlowStatus.pending => (l10n.purchasePendingLabel, false),
      PurchaseFlowStatus.idle => (l10n.supportDeveloper, false),
    };

    final loading = view.supported && shop == null && !view.failed;
    final PillButton? action;
    if (loading) {
      action = null;
    } else if (product != null) {
      action = PillButton(
        text: product.price,
        compact: true,
        onTap: status != PurchaseFlowStatus.idle || shop!.isPurchasing
            ? null
            : () => _buy(product),
      );
    } else {
      action = PillButton(
        text: l10n.openLabel,
        compact: true,
        onTap: () => unawaited(_openSupportLink()),
      );
    }

    return _ShopRow(
      label: l10n.buyCoffee,
      sub: sub,
      alert: alert,
      reserve: [l10n.openLabel],
      action: action,
    );
  }

  Widget _restoreRow(_ShopView view, AppLocalizations l10n) {
    if (view.retrying) {
      return _ShopRow(
        label: l10n.restorePurchasesButton,
        sub: view.failed ? l10n.shopLoadFailed : l10n.shopLoading,
        alert: view.failed,
        reserve: [l10n.restoreButton, l10n.shopRetry],
        action: PillButton(
          text: l10n.shopRetry,
          compact: true,
          onTap: view.failed ? _retry : null,
        ),
      );
    }

    final shop = view.shop;
    final restoring = shop?.isRestoring ?? false;
    final outcome = _outcomeMessage(_restoreOutcome, l10n);
    return _ShopRow(
      label: l10n.restorePurchasesButton,
      sub: restoring
          ? l10n.restoringPurchases
          : outcome ?? l10n.restorePurchasesText,
      alert: !restoring && outcome != null,
      reserve: [l10n.restoreButton, l10n.shopRetry],
      action: PillButton(
        text: l10n.restoreButton,
        compact: true,
        // A restore's progress is tracked once the shop has loaded.
        onTap: shop == null || restoring ? null : _restore,
      ),
    );
  }
}

/// What the store and the ledger have said so far.
class _ShopView {
  const _ShopView({
    required this.supported,
    required this.shop,
    required this.owned,
    required this.failed,
    required this.retrying,
  });

  /// Whether this platform can make purchases at all.
  final bool supported;

  /// Null until the products have loaded.
  final ShopState? shop;

  /// Owned theme pack IDs; null until the ledger has been read.
  final Set<String>? owned;

  /// Loading the products or the ledger failed.
  final bool failed;

  /// A load failed: either still failed, or loading again after Retry.
  final bool retrying;
}

/// One shop row: one accessibility node. Its pill slot is always as large as
/// a compact pill holding any of the [reserve] labels, whatever the slot
/// holds now, so the row keeps its size; a longer label (an unusual price)
/// is scaled down to fit rather than widening the slot.
class _ShopRow extends StatelessWidget {
  const _ShopRow({
    required this.label,
    required this.sub,
    required this.reserve,
    this.alert = false,
    this.leading,
    this.action,
  });

  final String label;
  final String sub;
  final bool alert;
  final Widget? leading;

  /// Labels the slot keeps room for.
  final List<String> reserve;
  final PillButton? action;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return MergeSemantics(
      child: SettingRow(
        label: label,
        sub: sub,
        subIsAlert: alert,
        leading: leading,
        trailing: Stack(
          alignment: AlignmentDirectional.centerEnd,
          children: [
            for (final text in reserve)
              Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: PillButton(text: text, compact: true),
              ),
            if (action != null)
              Positioned.fill(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: action,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The line a store outcome shows in its row, or null for none.
String? _outcomeMessage(ShopEvent? event, AppLocalizations l10n) =>
    switch (event) {
      null || PurchaseRestored() => null,
      PurchaseCompleted(:final productId) => switch (themeForProductId(
        productId,
      )) {
        final theme? => l10n.themeUnlocked(theme.name),
        null => l10n.coffeeThanks,
      },
      PurchasePending() => l10n.purchasePending,
      PurchaseCancelled() => l10n.purchaseCancelled,
      PurchaseFailed(:final reason) => switch (reason) {
        ShopFailure.alreadyOwned => l10n.purchaseFailedAlreadyOwned,
        ShopFailure.network => l10n.purchaseFailedNetwork,
        ShopFailure.storeUnavailable => l10n.purchaseFailedStoreUnavailable,
        ShopFailure.productUnavailable => l10n.purchaseFailedProductUnavailable,
        ShopFailure.verification => l10n.purchaseFailedVerification,
        ShopFailure.notSaved => l10n.purchaseFailedNotSaved,
        ShopFailure.notStarted => l10n.purchaseFailedNotStarted,
        ShopFailure.unknown => l10n.purchaseFailedUnknown,
      },
      RestoreCompleted(:final restoredCount) => l10n.restoreCompleted(
        restoredCount,
      ),
      RestoreFailed() => l10n.restoreFailed,
    };
