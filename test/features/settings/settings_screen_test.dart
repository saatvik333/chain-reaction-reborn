import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

import '../../core/presentation/test_app.dart';
import 'fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;

  setUp(() => repository = FakeSettingsRepository());

  Future<ProviderContainer> pumpSettings(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(400, 900),
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const SettingsScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpTestApp(
      tester,
      router: router,
      textScale: textScale,
      size: size,
      overrides: [
        settingsRepositoryProvider.overrideWithValue(repository),
      ],
    );
    await tester.pump();
    return ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
  }

  testWidgets('every theme swatch is free and selectable', (tester) async {
    final container = await pumpSettings(tester);
    expect(find.byType(HairlineSwatch), findsNWidgets(AppThemes.all.length));
    expect(find.textContaining('locked'), findsNothing);
    expect(find.text('Shop'), findsNothing);

    final earthy = find.bySemanticsLabel('Earthy theme');
    await tester.ensureVisible(earthy);
    await tester.tap(earthy);
    await tester.pump();
    expect(container.read(themeProvider).currentTheme, AppThemes.earthy);
    expect(repository.themeName, 'Earthy');
  });

  testWidgets('choosing Dark applies and saves it', (tester) async {
    final container = await pumpSettings(tester);
    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(container.read(themeProvider).themeMode, ThemeMode.dark);
    expect(repository.themeMode, ThemeMode.dark);
  });

  testWidgets('editing a player name saves it', (tester) async {
    final container = await pumpSettings(tester);
    await tester.ensureVisible(find.text('Player 2'));
    await tester.tap(find.text('Player 2'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(container.read(playerNamesProvider).names[2], 'Ada');
  });

  testWidgets('reset asks in place and keeps the colour theme', (tester) async {
    final container = await pumpSettings(tester);
    container.read(themeProvider.notifier).setTheme(AppThemes.pastel);
    await tester.pump();
    final reset = find.widgetWithText(HairlinePill, 'Reset');
    await tester.ensureVisible(reset);
    final resetText = tester.getRect(
      find.ancestor(
        of: find.text('Reset settings'),
        matching: find.byType(HairlineRowText),
      ),
    );
    final resetBefore = tester.getRect(reset);
    final themeLabelBefore = tester.getRect(find.text('Theme'));
    expect(
      resetBefore.top - resetText.bottom,
      lessThanOrEqualTo(HairlineTokens.labelControlGap + 4),
    );
    expect(
      themeLabelBefore.top - resetBefore.bottom,
      greaterThan(HairlineTokens.pad),
    );
    final playerBefore = tester.getRect(find.text('Player 8'));
    await tester.tap(reset);
    await tester.pump();
    expect(find.byType(Dialog), findsNothing);
    expect(
      find.text(
        'Reset appearance, haptic feedback, orb animations, cell highlight '
        'and player names? Your color theme is kept.',
      ),
      findsOneWidget,
    );
    expect(find.widgetWithText(HairlinePill, 'Keep'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(HairlinePill, 'Reset')),
      resetBefore.size,
    );
    expect(tester.getRect(find.text('Player 8')), playerBefore);
    await tester.tap(find.widgetWithText(HairlinePill, 'Keep'));
    await tester.pump();
    expect(
      tester.getRect(find.widgetWithText(HairlinePill, 'Reset')),
      resetBefore,
    );
    expect(tester.getRect(find.text('Theme')), themeLabelBefore);
    await tester.tap(find.widgetWithText(HairlinePill, 'Reset'));
    await tester.pump();
    await tester.tap(find.widgetWithText(HairlinePill, 'Reset'));
    await tester.pumpAndSettle();
    expect(container.read(themeProvider).currentTheme, AppThemes.pastel);
    expect(find.text('Settings reset'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(HairlinePill, 'Reset')),
      resetBefore.size,
    );
  });

  testWidgets('editing a player name keeps neighbouring rows in place', (
    tester,
  ) async {
    await pumpSettings(tester);
    await tester.ensureVisible(find.text('Player 2'));
    final player1 = tester.getRect(find.text('Player 1'));
    final player3 = tester.getRect(find.text('Player 3'));
    await tester.tap(find.text('Player 2'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(tester.getRect(find.text('Player 1')), player1);
    expect(tester.getRect(find.text('Player 3')), player3);
  });

  testWidgets('section titles sit with their content, and sections separate', (
    tester,
  ) async {
    await pumpSettings(tester);
    expect(find.textContaining('System, light'), findsOneWidget);
    expect(find.text('Haptics and how orbs'), findsOneWidget);
    expect(find.textContaining('Tap a name'), findsOneWidget);
    final appearance = tester.getRect(find.text('Appearance'));
    final tabs = tester.getRect(find.byType(HairlineTabs));
    final highlight = tester.getRect(find.text('Cell highlight'));
    final names = tester.getRect(find.text('Player names'));
    final player1 = tester.getRect(find.text('Player 1'));
    await tester.ensureVisible(find.text('Theme'));
    expect(
      find.textContaining('Colours for the board'),
      findsOneWidget,
    );
    expect(find.textContaining('Appearance, feel'), findsOneWidget);
    final reset = tester.getRect(find.text('Reset settings'));
    final theme = tester.getRect(find.text('Theme'));
    final swatch = tester.getRect(find.byType(HairlineSwatch).first);

    expect(
      tabs.top - appearance.bottom,
      lessThanOrEqualTo(
        HairlineTokens.labelControlGap + HairlineTokens.touch,
      ),
    );
    expect(
      player1.top - names.bottom,
      lessThanOrEqualTo(
        HairlineTokens.labelControlGap + HairlineTokens.touch * 2,
      ),
    );
    expect(
      names.top - highlight.bottom,
      greaterThan(player1.top - names.bottom),
    );
    expect(find.text('Feel'), findsOneWidget);
    expect(theme.top - reset.bottom, greaterThan(HairlineTokens.pad));
    expect(
      swatch.top - theme.bottom,
      greaterThanOrEqualTo(HairlineTokens.swatchAbove - 1),
    );
    expect(
      find.ancestor(
        of: find.text('Player names'),
        matching: find.byType(HairlinePressable),
      ),
      findsNothing,
    );
    expect(
      find.ancestor(
        of: find.text('Appearance'),
        matching: find.byType(HairlinePressable),
      ),
      findsNothing,
    );
  });

  testWidgets('320×640 with 200% text does not overflow', (tester) async {
    await pumpSettings(tester, textScale: 2, size: const Size(320, 640));
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -4000),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final reset = find.widgetWithText(HairlinePill, 'Reset');
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pump();
    expect(find.widgetWithText(HairlinePill, 'Keep'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
