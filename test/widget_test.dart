import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'routing/test_app.dart';

void main() {
  testWidgets('starts on the Home screen with the localized title', (
    tester,
  ) async {
    await pumpMainApp(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(
      tester.widget<Title>(find.byType(Title)).title,
      'Chain Reaction Reborn',
    );
  });

  group('appearance', () {
    /// One frame applies the change; the theme then animates for 200 ms.
    Future<void> settleTheme(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    Brightness shownBrightness(WidgetTester tester) =>
        Theme.of(tester.element(find.byType(HomeScreen))).brightness;

    void setOsBrightness(WidgetTester tester, Brightness brightness) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }

    testWidgets('follows the OS brightness while on system', (tester) async {
      final container = await pumpMainApp(tester);
      expect(shownBrightness(tester), Brightness.light);

      setOsBrightness(tester, Brightness.dark);
      await settleTheme(tester);

      expect(container.read(themeProvider).isDarkMode, isTrue);
      expect(shownBrightness(tester), Brightness.dark);

      setOsBrightness(tester, Brightness.light);
      await settleTheme(tester);

      expect(container.read(themeProvider).isDarkMode, isFalse);
      expect(shownBrightness(tester), Brightness.light);
    });

    testWidgets('an explicit choice ignores the OS brightness', (tester) async {
      final container = await pumpMainApp(tester);
      setOsBrightness(tester, Brightness.dark);
      await settleTheme(tester);
      expect(shownBrightness(tester), Brightness.dark);

      container.read(themeProvider.notifier).setThemeMode(ThemeMode.light);
      await settleTheme(tester);
      expect(shownBrightness(tester), Brightness.light);

      // The OS flips back and forth; the app stays light.
      setOsBrightness(tester, Brightness.light);
      await settleTheme(tester);
      setOsBrightness(tester, Brightness.dark);
      await settleTheme(tester);

      expect(container.read(themeProvider).isDarkMode, isFalse);
      expect(shownBrightness(tester), Brightness.light);
    });

    testWidgets('the colour theme reaches both Material themes', (
      tester,
    ) async {
      final container = await pumpMainApp(tester);
      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

      final state = container.read(themeProvider);
      expect(app.themeMode, state.themeMode);
      expect(
        app.theme!.scaffoldBackgroundColor,
        state.currentTheme.bg(isDark: false),
      );
      expect(
        app.darkTheme!.scaffoldBackgroundColor,
        state.currentTheme.bg(isDark: true),
      );
    });
  });

  group('orientation lock', () {
    late List<List<String>> requests;

    setUp(() => requests = []);

    void recordOrientationRequests(WidgetTester tester) {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            requests.add(List<String>.from(call.arguments as List));
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    testWidgets('phones are locked to portrait', (tester) async {
      recordOrientationRequests(tester);

      await pumpMainApp(tester, viewSize: const Size(400, 800));

      expect(requests, [
        ['DeviceOrientation.portraitUp', 'DeviceOrientation.portraitDown'],
      ]);
    });

    testWidgets('tablets rotate freely', (tester) async {
      recordOrientationRequests(tester);

      await pumpMainApp(tester, viewSize: const Size(900, 1200));

      expect(requests, [<String>[]]);
    });

    testWidgets('unfolding a phone releases the lock', (tester) async {
      recordOrientationRequests(tester);
      await pumpMainApp(tester, viewSize: const Size(400, 800));

      tester.view.physicalSize = const Size(900, 800);
      await tester.pump();

      expect(requests.last, isEmpty);
      expect(requests, hasLength(2));
    });
  });
}
