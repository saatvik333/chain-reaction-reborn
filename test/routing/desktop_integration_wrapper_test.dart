import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

const _windowChannel = MethodChannel('window_manager');

void main() {
  late List<String> windowCalls;

  setUp(() => windowCalls = []);

  /// Records every call the app makes to the desktop window plugin, which only
  /// exists on Windows, Linux and macOS.
  void recordWindowCalls(WidgetTester tester) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _windowChannel,
      (call) async {
        windowCalls.add(call.method);
        return call.method == 'isFullScreen' ? false : null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _windowChannel,
        null,
      ),
    );
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.bySemanticsLabel('Settings'));
    await finishTransition(tester);
    expect(find.byType(SettingsScreen), findsOneWidget);
  }

  Future<void> pressBackOnMouse(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      const Offset(5, 5),
      kind: PointerDeviceKind.mouse,
      buttons: kBackMouseButton,
    );
    await gesture.up();
    await finishTransition(tester);
  }

  group('on a phone', () {
    testWidgets('Esc goes back from a sub-page', (tester) async {
      await pumpMainApp(tester);
      await openSettings(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await finishTransition(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Esc while naming a player cancels the name, not the page', (
      tester,
    ) async {
      await pumpMainApp(tester);
      await openSettings(tester);
      await tester.ensureVisible(find.text('Player 1'));
      await tester.pump();
      await tester.tap(find.text('Player 1'));
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await finishTransition(tester);

      expect(find.byType(TextField), findsNothing);
      expect(find.byType(SettingsScreen), findsOneWidget);
    });

    testWidgets('window shortcuts never reach the window plugin', (
      tester,
    ) async {
      recordWindowCalls(tester);
      await pumpMainApp(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await tester.pump();

      expect(windowCalls, isEmpty);
    });

    testWidgets('the mouse back button is left to the system', (tester) async {
      await pumpMainApp(tester);
      await openSettings(tester);

      await pressBackOnMouse(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });

  group('on desktop', () {
    final linux = TargetPlatformVariant.only(TargetPlatform.linux);

    testWidgets('Ctrl+Q closes the window', (tester) async {
      recordWindowCalls(tester);
      await pumpMainApp(tester);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(windowCalls, ['close']);
    }, variant: linux);

    testWidgets('F11 toggles fullscreen', (tester) async {
      recordWindowCalls(tester);
      await pumpMainApp(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await tester.pump();

      expect(windowCalls, ['isFullScreen', 'setFullScreen']);
    }, variant: linux);

    testWidgets('the mouse back button goes back', (tester) async {
      recordWindowCalls(tester);
      await pumpMainApp(tester);
      await openSettings(tester);

      await pressBackOnMouse(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    }, variant: linux);

    testWidgets('Esc and mouse back do nothing on Home', (tester) async {
      recordWindowCalls(tester);
      await pumpMainApp(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pressBackOnMouse(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      // Neither minimizes nor closes the window.
      expect(windowCalls, isEmpty);
    }, variant: linux);
  });
}
