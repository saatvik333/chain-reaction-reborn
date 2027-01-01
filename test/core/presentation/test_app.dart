import 'package:chain_reaction/core/theme/app_palette_scope.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pumps [home] (or a [router]) in a localized app with a real theme provider
/// backed by mock preferences.
///
/// [disableAnimations] and [textScale] simulate the platform accessibility
/// settings "reduce motion" and font size.
Future<void> pumpTestApp(
  WidgetTester tester, {
  Widget? home,
  GoRouter? router,
  List<Override> overrides = const [],
  bool disableAnimations = false,
  double textScale = 1,
  Size size = const Size(400, 900),
}) async {
  assert((home == null) != (router == null), 'Pass exactly one of home/router');

  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();

  Widget accessibility(BuildContext context, Widget? child) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: disableAnimations,
        textScaler: TextScaler.linear(textScale),
      ),
      child: AppPaletteScope(child: child!),
    );
  }

  const delegates = AppLocalizations.localizationsDelegates;
  const locales = AppLocalizations.supportedLocales;

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        ...overrides,
      ],
      child: router != null
          ? MaterialApp.router(
              routerConfig: router,
              localizationsDelegates: delegates,
              supportedLocales: locales,
              builder: accessibility,
            )
          : MaterialApp(
              localizationsDelegates: delegates,
              supportedLocales: locales,
              builder: accessibility,
              home: Scaffold(body: Center(child: home)),
            ),
    ),
  );
  await tester.pump();
}

/// The provider container behind the widget tree built by [pumpTestApp].
ProviderContainer containerOf(WidgetTester tester) {
  return ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
}
