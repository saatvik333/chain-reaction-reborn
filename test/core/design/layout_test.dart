import 'dart:ui' show CheckedState, Tristate;

import 'package:chain_reaction/core/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../presentation/test_app.dart';

void main() {
  group('SwitchRow', () {
    testWidgets('the whole row is one switch named by its words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var value = false;
      await pumpTestApp(
        tester,
        home: StatefulBuilder(
          builder: (context, setState) => SwitchRow(
            label: 'Orb spin',
            sub: 'Orbs slowly turn',
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );

      final node = find.bySemanticsLabel('Orb spin, Orbs slowly turn');
      expect(node, findsOneWidget);
      expect(
        tester.getSemantics(node).getSemanticsData().flagsCollection.isToggled,
        Tristate.isFalse,
      );

      await tester.tap(find.text('Orbs slowly turn'));
      await tester.pump();
      expect(value, isTrue);
      expect(
        tester.getSemantics(node).getSemanticsData().flagsCollection.isToggled,
        Tristate.isTrue,
      );
      handle.dispose();
    });

    testWidgets('toggling does not change the row height', (tester) async {
      var value = false;
      await pumpTestApp(
        tester,
        home: StatefulBuilder(
          builder: (context, setState) => SwitchRow(
            label: 'Cell highlight',
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      );
      final before = tester.getRect(find.byType(SwitchRow));
      await tester.tap(find.byType(SwitchRow));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(SwitchRow)), before);
    });
  });

  group('ConfirmRow', () {
    Future<List<int>> pump(WidgetTester tester) async {
      final confirmed = <int>[];
      await pumpTestApp(
        tester,
        home: ConfirmRow(
          label: 'Reset settings',
          sub: 'Everything but your theme',
          actionLabel: 'Reset',
          question: 'Reset every setting?',
          keepLabel: 'Keep',
          confirmLabel: 'Reset all',
          doneMessage: 'Settings reset',
          onConfirm: () async => confirmed.add(1),
        ),
      );
      return confirmed;
    }

    testWidgets('asks in place, and Keep puts the row back', (tester) async {
      final confirmed = await pump(tester);

      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(find.text('Reset every setting?'), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(ModalRoute), findsNothing);

      await tester.tap(find.text('Keep'));
      await tester.pump();
      expect(find.text('Everything but your theme'), findsOneWidget);
      expect(confirmed, isEmpty);
    });

    testWidgets('confirming acts once and says so on the row', (tester) async {
      final confirmed = await pump(tester);

      await tester.tap(find.text('Reset'));
      await tester.pump();
      await tester.tap(find.text('Reset all'));
      await tester.pump();

      expect(confirmed, [1]);
      expect(find.text('Settings reset'), findsOneWidget);
      expect(find.text('Reset every setting?'), findsNothing);
    });

    testWidgets('keyboard focus moves to the safe answer', (tester) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();

      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(
        focused.findAncestorWidgetOfExactType<Pressable>()?.label,
        'Keep',
      );
    });
  });

  group('ThemeSwatch', () {
    testWidgets('is a radio named by its theme, checked when selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTestApp(
        tester,
        home: ThemeSwatch(
          bg: const Color(0xFF000000),
          orbs: const [Color(0xFFFF0000), Color(0xFF00FF00), Color(0xFF0000FF)],
          ink: const Color(0xFFFFFFFF),
          selected: true,
          label: 'Amoled',
          onTap: () {},
        ),
      );
      final data = tester
          .getSemantics(find.bySemanticsLabel('Amoled'))
          .getSemanticsData();
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(data.flagsCollection.isChecked, CheckedState.isTrue);
      handle.dispose();
    });
  });

  group('AnimatedPaletteScope', () {
    testWidgets('cross-fades to a new palette, instantly without motion', (
      tester,
    ) async {
      final a = Palette.derive(
        dark: false,
        bg: const Color(0xFFFFFFFF),
        fg: const Color(0xFF000000),
        accent: const Color(0xFF0000FF),
      );
      final b = Palette.derive(
        dark: true,
        bg: const Color(0xFF000000),
        fg: const Color(0xFFFFFFFF),
        accent: const Color(0xFFFFFF00),
      );
      late Palette seen;
      Widget app(Palette p, {bool still = false}) => MediaQuery(
        data: MediaQueryData(disableAnimations: still),
        child: AnimatedPaletteScope(
          palette: p,
          child: Builder(
            builder: (context) {
              seen = context.palette;
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(app(a));
      await tester.pumpWidget(app(b));
      await tester.pump(const Duration(milliseconds: 100));
      expect(seen, isNot(a));
      expect(seen, isNot(b));
      await tester.pumpAndSettle();
      expect(seen, b);

      await tester.pumpWidget(app(a, still: true));
      await tester.pump();
      expect(seen, a);
    });
  });
}
