import 'dart:async';
import 'dart:developer';

import 'package:chain_reaction/core/presentation/widgets/desktop_integration_wrapper.dart';
import 'package:chain_reaction/core/services/platform_support.dart';
import 'package:chain_reaction/core/theme/app_palette_scope.dart';
import 'package:chain_reaction/core/theme/material_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/data/repositories/game_repository_impl.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/app_router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_displaymode/flutter_displaymode.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

/// Shortest side (in logical pixels) from which a screen counts as a tablet.
const double _tabletShortestSide = 600;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (isDesktopPlatform) await _showDesktopWindow();

  final prefs = await _loadPreferences();

  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      gameRepositoryProvider.overrideWithValue(GameRepositoryImpl(prefs)),
    ],
  );

  // Purchases can complete while no shop screen is open, and an unowned
  // premium theme must be reverted at startup: both providers have to exist
  // before the first frame.
  try {
    container
      ..read(iapServiceProvider)
      ..read(themeOwnershipGuardProvider);
  } on Object catch (error, stackTrace) {
    log(
      'In-app purchases unavailable',
      name: 'main',
      error: error,
      stackTrace: stackTrace,
    );
  }

  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
}

Future<void> _showDesktopWindow() async {
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(1024, 768),
    minimumSize: Size(800, 600),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    // Native fallback; the localized title comes from `onGenerateTitle`.
    title: 'Chain Reaction Reborn',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });
}

/// Opens the preferences store; falls back to an in-memory one when the
/// stored data cannot be read (corrupt file, blocked web storage), so the app
/// still starts, with defaults that are not persisted.
Future<SharedPreferences> _loadPreferences() async {
  try {
    return await SharedPreferences.getInstance();
  } on Object catch (error, stackTrace) {
    log(
      'Preferences unavailable; settings and saved games will not persist',
      name: 'main',
      error: error,
      stackTrace: stackTrace,
    );
    // The only way to get an in-memory SharedPreferences.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    return SharedPreferences.getInstance();
  }
}

class MainApp extends ConsumerStatefulWidget {
  const MainApp({super.key});

  @override
  ConsumerState<MainApp> createState() => _MainAppState();
}

class _MainAppState extends ConsumerState<MainApp> with WidgetsBindingObserver {
  bool? _lockedToPortrait;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_setHighRefreshRate());
    // The view has a real size only once the first frame is laid out.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _applyOrientationLock(),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    ref
        .read(themeProvider.notifier)
        .syncPlatformBrightness(
          WidgetsBinding.instance.platformDispatcher.platformBrightness,
        );
  }

  /// Re-evaluated on every metrics change so unfolding a foldable frees the
  /// orientation.
  @override
  void didChangeMetrics() => _applyOrientationLock();

  /// Phones stay in portrait; tablets and foldables may rotate. Desktop and
  /// web windows resize freely.
  void _applyOrientationLock() {
    if (!isMobilePlatform || !mounted) return;
    final view = View.of(context);
    if (view.physicalSize.isEmpty) return;

    final shortestSide = view.physicalSize.shortestSide / view.devicePixelRatio;
    final lockToPortrait = shortestSide < _tabletShortestSide;
    if (lockToPortrait == _lockedToPortrait) return;
    _lockedToPortrait = lockToPortrait;

    unawaited(
      SystemChrome.setPreferredOrientations(
        lockToPortrait
            ? const [
                DeviceOrientation.portraitUp,
                DeviceOrientation.portraitDown,
              ]
            : const [],
      ),
    );
  }

  Future<void> _setHighRefreshRate() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await FlutterDisplayMode.setHighRefreshRate();
    } on Object catch (error) {
      // Not every device exposes display modes.
      log('High refresh rate unavailable', name: 'main', error: error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (:currentTheme, :themeMode, :isDarkMode) = ref.watch(
      themeProvider.select(
        (s) => (
          currentTheme: s.currentTheme,
          themeMode: s.themeMode,
          isDarkMode: s.isDarkMode,
        ),
      ),
    );
    final router = ref.watch(goRouterProvider);

    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
      ],
      themeMode: themeMode,
      theme: buildMaterialTheme(currentTheme, isDark: false),
      darkTheme: buildMaterialTheme(currentTheme, isDark: true),
      builder: (context, child) {
        return AppPaletteScope(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: systemOverlayStyleFor(isDark: isDarkMode),
            child: DesktopIntegrationWrapper(
              navigatorKey: router.routerDelegate.navigatorKey,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
