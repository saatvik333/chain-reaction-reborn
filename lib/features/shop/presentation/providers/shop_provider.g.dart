// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether every theme can be selected without owning it: true in debug
/// builds, so themes can be tried out. Purchases still go through the store.

@ProviderFor(debugUnlockAllThemes)
final debugUnlockAllThemesProvider = DebugUnlockAllThemesProvider._();

/// Whether every theme can be selected without owning it: true in debug
/// builds, so themes can be tried out. Purchases still go through the store.

final class DebugUnlockAllThemesProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether every theme can be selected without owning it: true in debug
  /// builds, so themes can be tried out. Purchases still go through the store.
  DebugUnlockAllThemesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debugUnlockAllThemesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debugUnlockAllThemesHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return debugUnlockAllThemes(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$debugUnlockAllThemesHash() =>
    r'b38a26f36265444b0496ab0100b08d5f5418e0cf';

/// The app-wide [IAPService]. `main()` creates it at startup so no store
/// update is missed.

@ProviderFor(iapService)
final iapServiceProvider = IapServiceProvider._();

/// The app-wide [IAPService]. `main()` creates it at startup so no store
/// update is missed.

final class IapServiceProvider
    extends $FunctionalProvider<IAPService, IAPService, IAPService>
    with $Provider<IAPService> {
  /// The app-wide [IAPService]. `main()` creates it at startup so no store
  /// update is missed.
  IapServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'iapServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$iapServiceHash();

  @$internal
  @override
  $ProviderElement<IAPService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IAPService create(Ref ref) {
    return iapService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IAPService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IAPService>(value),
    );
  }
}

String _$iapServiceHash() => r'1751d6494d0a6c5ab251acc70bf62ced637dbfe7';

/// Theme pack product IDs the user owns, read from the on-device ledger.
///
/// Never waits on the store or the network; reloads whenever the store
/// grants a purchase.

@ProviderFor(ownedThemes)
final ownedThemesProvider = OwnedThemesProvider._();

/// Theme pack product IDs the user owns, read from the on-device ledger.
///
/// Never waits on the store or the network; reloads whenever the store
/// grants a purchase.

final class OwnedThemesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// Theme pack product IDs the user owns, read from the on-device ledger.
  ///
  /// Never waits on the store or the network; reloads whenever the store
  /// grants a purchase.
  OwnedThemesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'ownedThemesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$ownedThemesHash();

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    return ownedThemes(ref);
  }
}

String _$ownedThemesHash() => r'd0241ffa01b012f63bc02e5cf365044ffc694899';

/// Reverts an active premium theme the user doesn't own to
/// [AppThemes.defaultTheme], once the startup purchase sync has settled what
/// is owned. Off while [debugUnlockAllThemesProvider] unlocks every theme.

@ProviderFor(themeOwnershipGuard)
final themeOwnershipGuardProvider = ThemeOwnershipGuardProvider._();

/// Reverts an active premium theme the user doesn't own to
/// [AppThemes.defaultTheme], once the startup purchase sync has settled what
/// is owned. Off while [debugUnlockAllThemesProvider] unlocks every theme.

final class ThemeOwnershipGuardProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Reverts an active premium theme the user doesn't own to
  /// [AppThemes.defaultTheme], once the startup purchase sync has settled what
  /// is owned. Off while [debugUnlockAllThemesProvider] unlocks every theme.
  ThemeOwnershipGuardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeOwnershipGuardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeOwnershipGuardHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return themeOwnershipGuard(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$themeOwnershipGuardHash() =>
    r'2435117360c42e72fc98854e6f4830bd19f03475';

/// Store products for the shop UI. Only a failed product load is an error;
/// purchase and restore outcomes arrive as [ShopEvent]s on
/// [IAPService.events].

@ProviderFor(ShopNotifier)
final shopProvider = ShopNotifierProvider._();

/// Store products for the shop UI. Only a failed product load is an error;
/// purchase and restore outcomes arrive as [ShopEvent]s on
/// [IAPService.events].
final class ShopNotifierProvider
    extends $AsyncNotifierProvider<ShopNotifier, ShopState> {
  /// Store products for the shop UI. Only a failed product load is an error;
  /// purchase and restore outcomes arrive as [ShopEvent]s on
  /// [IAPService.events].
  ShopNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'shopProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shopNotifierHash();

  @$internal
  @override
  ShopNotifier create() => ShopNotifier();
}

String _$shopNotifierHash() => r'84103da0ba0c21cf759041a79d9a962dd2877553';

/// Store products for the shop UI. Only a failed product load is an error;
/// purchase and restore outcomes arrive as [ShopEvent]s on
/// [IAPService.events].

abstract class _$ShopNotifier extends $AsyncNotifier<ShopState> {
  FutureOr<ShopState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ShopState>, ShopState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ShopState>, ShopState>,
              AsyncValue<ShopState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
