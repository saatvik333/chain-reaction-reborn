import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/providers/player_names_provider.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/features/settings/presentation/screens/settings_screen.dart';
import 'package:chain_reaction/features/shop/presentation/providers/shop_provider.dart';
import 'package:chain_reaction/features/shop/presentation/screens/purchase_screen.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../core/presentation/test_app.dart';
import '../shop/shop_fakes.dart';
import 'fake_settings_repository.dart';

void main() {
  late FakeSettingsRepository repository;

  setUp(() => repository = FakeSettingsRepository());

  /// Settings at `/`, with the Shop it opens for locked themes on top.
  Future<ProviderContainer> pumpSettings(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(400, 900),
    Set<String> owned = const {},
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (_, _) => const SettingsScreen(),
          routes: [
            GoRoute(
              path: AppRoutes.shop,
              name: AppRouteNames.shop,
              builder: (_, _) => const PurchaseScreen(),
            ),
          ],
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
        debugUnlockAllThemesProvider.overrideWithValue(false),
        ownedThemesProvider.overrideWith((ref) async => owned),
        iapServiceProvider.overrideWith((ref) {
          final service = createService(
            iap: FakeInAppPurchase(),
            storage: FakeSecureStorage(),
            platform: TargetPlatform.linux,
          );
          ref.onDispose(service.dispose);
          return service;
        }),
      ],
    );
    await tester.pump();
    return ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
  }

  String nameOf(ProviderContainer container, WidgetTester tester, int index) {
    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    )!;
    return container.read(playerNamesProvider).displayName(index, l10n);
  }

  testWidgets('rows come in the decided order, the theme last', (
    tester,
  ) async {
    await pumpSettings(tester);

    final labels = [
      'Appearance',
      'Haptic feedback',
      'Orb spin',
      'Orb shake',
      'Orb pulse',
      'Cell highlight',
      for (var i = 1; i <= 8; i++) 'Player $i',
      'Reset settings',
      'Theme',
    ];
    final tops = [for (final l in labels) tester.getTopLeft(find.text(l)).dy];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.textContaining('Atom'), findsNothing);
  });

  group('switch rows', () {
    testWidgets('the whole row switches the setting and saves it', (
      tester,
    ) async {
      final container = await pumpSettings(tester);
      expect(container.read(themeProvider).isAtomRotationOn, isTrue);

      await tester.tap(find.text('Orbs slowly turn inside their cell'));
      await tester.pump();

      expect(container.read(themeProvider).isAtomRotationOn, isFalse);
      expect(repository.atomRotationOn, isFalse);
    });

    testWidgets('each is one switch named by its label and second line', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final row = find.bySemanticsLabel(
        'Orb spin, Orbs slowly turn inside their cell',
      );
      expect(row, findsOneWidget);
      expect(
        tester.getSemantics(row),
        isSemantics(
          hasToggledState: true,
          isToggled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'haptic feedback is not offered where the device cannot vibrate',
      (tester) async {
        await pumpSettings(tester);
        expect(find.text('Haptic feedback'), findsNothing);
        expect(find.text('Orb spin'), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.linux),
    );
  });

  group('appearance', () {
    testWidgets('the group is named once and holds three radios', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester);

      final group = find.bySemanticsLabel('Appearance');
      expect(group, findsOneWidget);
      final radios = <String>[];
      tester.getSemantics(group).visitChildren((node) {
        final data = node.getSemanticsData();
        if (data.flagsCollection.isInMutuallyExclusiveGroup) {
          radios.add(data.label);
        }
        return true;
      });
      expect(radios, ['System', 'Light', 'Dark']);
      handle.dispose();
    });

    testWidgets('choosing a mode applies and saves it', (tester) async {
      final container = await pumpSettings(tester);
      expect(container.read(themeProvider).themeMode, ThemeMode.system);

      await tester.tap(find.text('Dark'));
      await tester.pump();

      expect(container.read(themeProvider).themeMode, ThemeMode.dark);
      expect(container.read(themeProvider).isDarkMode, isTrue);
      expect(repository.themeMode, ThemeMode.dark);
    });
  });

  group('player names', () {
    Future<void> startEditing(WidgetTester tester, String name) async {
      await reveal(tester, find.text(name));
      await tester.tap(find.text(name));
      await tester.pump();
    }

    testWidgets('each player is a button named after them', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester);

      for (var i = 1; i <= 8; i++) {
        expect(
          tester.getSemantics(find.bySemanticsLabel('Player $i')),
          isSemantics(
            label: 'Player $i',
            hint: 'Edit name',
            isButton: true,
            hasTapAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('the name turns into a field in place; nothing moves', (
      tester,
    ) async {
      await pumpSettings(tester);
      await reveal(tester, find.text('Player 2'));
      final rules = find.byType(Divider).evaluate().length;
      final name = tester.getRect(find.text('Player 2'));
      final below = tester.getRect(find.text('Player 3'));

      await tester.tap(find.text('Player 2'));
      await tester.pump();

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(Divider).evaluate(), hasLength(rules));
      expect(tester.getTopLeft(find.byType(TextField)).dx, name.left);
      expect(tester.getRect(find.text('Player 3')), below);
    });

    testWidgets('Enter saves the name and keeps the row count', (
      tester,
    ) async {
      final container = await pumpSettings(tester);
      final rules = find.byType(Divider).evaluate().length;

      await startEditing(tester, 'Player 2');
      await tester.enterText(find.byType(TextField), 'Ada');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      await tester.pump();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('Player 2'), findsNothing);
      expect(find.byType(Divider).evaluate(), hasLength(rules));
      expect(nameOf(container, tester, 2), 'Ada');
      expect(repository.playerNames, {2: 'Ada'});
    });

    testWidgets('Escape cancels, and focus returns to the row', (
      tester,
    ) async {
      final container = await pumpSettings(tester);
      final rules = find.byType(Divider).evaluate().length;

      await startEditing(tester, 'Player 3');
      await tester.enterText(find.byType(TextField), 'Bob');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump();

      expect(find.byType(TextField), findsNothing);
      expect(find.text('Player 3'), findsOneWidget);
      expect(find.text('Bob'), findsNothing);
      expect(find.byType(Divider).evaluate(), hasLength(rules));
      expect(nameOf(container, tester, 3), 'Player 3');
      expect(repository.playerNames, isEmpty);

      // The keyboard user is back on the same row and can edit again.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.byType(TextField), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'Player 3',
      );
    });

    testWidgets('leaving the field saves', (tester) async {
      final container = await pumpSettings(tester);

      await startEditing(tester, 'Player 4');
      await tester.enterText(find.byType(TextField), 'Cy');
      // The page title stays on screen however far the page scrolled.
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(TextField), findsNothing);
      expect(nameOf(container, tester, 4), 'Cy');
    });

    testWidgets('clearing the name restores the default', (tester) async {
      repository.playerNames = {5: 'Eve'};
      final container = await pumpSettings(tester);

      await startEditing(tester, 'Eve');
      await tester.enterText(find.byType(TextField), '');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(find.text('Player 5'), findsOneWidget);
      expect(nameOf(container, tester, 5), 'Player 5');
      expect(repository.playerNames, isEmpty);
    });

    testWidgets('names are limited in the field', (tester) async {
      await pumpSettings(tester);

      await startEditing(tester, 'Player 1');
      await tester.enterText(find.byType(TextField), 'x' * 40);
      await tester.pump();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.maxLength, kMaxPlayerNameLength);
      expect(field.controller!.text, hasLength(kMaxPlayerNameLength));
    });
  });

  group('reset settings', () {
    void changeEverything(ProviderContainer container) {
      container.read(themeProvider.notifier)
        ..setTheme(AppThemes.earthy)
        ..setThemeMode(ThemeMode.dark)
        ..setAtomRotationOn(value: false);
      container.read(playerNamesProvider.notifier).updateName(1, 'Ada');
    }

    Future<void> ask(WidgetTester tester) async {
      await reveal(tester, find.text('Reset'));
      await tester.tap(find.text('Reset'));
      await tester.pump();
    }

    const question =
        'Reset appearance, haptic feedback, orb animations, cell highlight '
        'and player names? Your color theme is kept.';

    testWidgets('asks in place; Keep leaves everything as it was', (
      tester,
    ) async {
      final container = await pumpSettings(tester, owned: {'theme_earthy'});
      changeEverything(container);
      await tester.pump();

      await ask(tester);

      expect(find.byType(Dialog), findsNothing);
      expect(find.text(question), findsOneWidget);
      expect(find.text('Keep'), findsOneWidget);
      expect(container.read(themeProvider).isAtomRotationOn, isFalse);

      await tester.tap(find.text('Keep'));
      await tester.pump();

      expect(find.text(question), findsNothing);
      expect(find.text('Reset'), findsOneWidget);
      expect(container.read(themeProvider).isAtomRotationOn, isFalse);
      expect(container.read(themeProvider).themeMode, ThemeMode.dark);
      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('Settings reset'), findsNothing);
    });

    testWidgets('Reset resets, keeps the colour theme and says so', (
      tester,
    ) async {
      final container = await pumpSettings(tester, owned: {'theme_earthy'});
      changeEverything(container);
      await tester.pump();

      await ask(tester);
      await tester.tap(find.text('Reset'));
      await tester.pump();
      await tester.pump();

      final state = container.read(themeProvider);
      expect(state.isAtomRotationOn, isTrue);
      expect(state.themeMode, ThemeMode.system);
      expect(state.currentTheme, AppThemes.earthy);
      expect(find.text('Player 1'), findsOneWidget);
      expect(find.text('Ada'), findsNothing);
      expect(find.text('Settings reset'), findsOneWidget);
      expect(find.text(question), findsNothing);
    });
  });

  group('theme', () {
    testWidgets('the last row names the theme in use', (tester) async {
      repository.themeName = 'Pastel';
      await pumpSettings(tester, owned: {'theme_pastel'});

      final theme = tester.getTopLeft(find.text('Theme')).dy;
      expect(tester.getTopLeft(find.text('Pastel')).dy, greaterThan(theme));
    });

    testWidgets('swatches are a choice; locked ones say so', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpSettings(tester, owned: {'theme_pastel'});

      expect(
        tester.getSemantics(find.bySemanticsLabel('Default theme')),
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      expect(find.bySemanticsLabel('Pastel theme'), findsOneWidget);
      expect(find.bySemanticsLabel('Earthy, locked theme'), findsOneWidget);
      expect(find.bySemanticsLabel('Amoled, locked theme'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('an owned theme applies on tap', (tester) async {
      final container = await pumpSettings(tester, owned: {'theme_pastel'});

      final pastel = find.bySemanticsLabel('Pastel theme');
      await reveal(tester, pastel);
      await tester.tap(pastel);
      await tester.pump();

      expect(container.read(themeProvider).currentTheme, AppThemes.pastel);
      expect(repository.themeName, 'Pastel');
    });

    testWidgets('a locked theme opens the Shop and stays unapplied', (
      tester,
    ) async {
      final container = await pumpSettings(tester);

      final earthy = find.bySemanticsLabel('Earthy, locked theme');
      await reveal(tester, earthy);
      await tester.tap(earthy);
      await tester.pumpAndSettle();

      expect(find.byType(PurchaseScreen), findsOneWidget);
      expect(
        container.read(themeProvider).currentTheme,
        AppThemes.defaultTheme,
      );
    });
  });

  group('at 320×640 with 200% text', () {
    const small = Size(320, 640);

    Future<void> scrollThrough(WidgetTester tester) async {
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -4000),
      );
      await tester.pump();
    }

    testWidgets('the page fits without overflow', (tester) async {
      await pumpSettings(tester, textScale: 2, size: small);

      await scrollThrough(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Theme'), findsOneWidget);
    });

    testWidgets('editing a name and resetting fit without overflow', (
      tester,
    ) async {
      await pumpSettings(tester, textScale: 2, size: small);

      await reveal(tester, find.text('Player 8'));
      await tester.tap(find.text('Player 8'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'x' * 16);
      await tester.pump();
      expect(tester.takeException(), isNull);

      await reveal(tester, find.text('Reset'));
      await tester.tap(find.text('Reset'));
      await tester.pump();
      await scrollThrough(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Keep'), findsOneWidget);
    });
  });
}
