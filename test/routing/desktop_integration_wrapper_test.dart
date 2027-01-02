import 'package:chain_reaction/core/services/desktop_window.dart';
import 'package:chain_reaction/features/home/presentation/screens/home_screen.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' show TextField;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

class _FakeDesktopWindow implements DesktopWindow {
  final calls = <String>[];
  bool fullScreen = false;

  @override
  Future<void> close() async => calls.add('close');

  @override
  Future<bool> isFullScreen() async {
    calls.add('isFullScreen');
    return fullScreen;
  }

  @override
  Future<void> setFullScreen(bool value) async {
    calls.add('setFullScreen');
    fullScreen = value;
  }
}

void main() {
  late _FakeDesktopWindow window;

  setUp(() => window = _FakeDesktopWindow());

  List<Override> windowOverride() => [
    desktopWindowProvider.overrideWithValue(window),
  ];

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
      await pumpMainApp(tester, overrides: windowOverride());
      await openSettings(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await finishTransition(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('Esc while naming a player cancels the name, not the page', (
      tester,
    ) async {
      await pumpMainApp(tester, overrides: windowOverride());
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
      await pumpMainApp(tester, overrides: windowOverride());

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await tester.pump();

      expect(window.calls, isEmpty);
    });

    testWidgets('the mouse back button is left to the system', (tester) async {
      await pumpMainApp(tester, overrides: windowOverride());
      await openSettings(tester);

      await pressBackOnMouse(tester);

      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });

  group('on desktop', () {
    final linux = TargetPlatformVariant.only(TargetPlatform.linux);

    testWidgets('Ctrl+Q closes the window', (tester) async {
      await pumpMainApp(tester, overrides: windowOverride());

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();

      expect(window.calls, ['close']);
    }, variant: linux);

    testWidgets('F11 toggles fullscreen', (tester) async {
      await pumpMainApp(tester, overrides: windowOverride());

      await tester.sendKeyEvent(LogicalKeyboardKey.f11);
      await tester.pump();

      expect(window.calls, ['isFullScreen', 'setFullScreen']);
      expect(window.fullScreen, isTrue);
    }, variant: linux);

    testWidgets('the mouse back button goes back', (tester) async {
      await pumpMainApp(tester, overrides: windowOverride());
      await openSettings(tester);

      await pressBackOnMouse(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
    }, variant: linux);

    testWidgets('Esc and mouse back do nothing on Home', (tester) async {
      await pumpMainApp(tester, overrides: windowOverride());

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pressBackOnMouse(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      // Neither minimizes nor closes the window.
      expect(window.calls, isEmpty);
    }, variant: linux);
  });
}
