import 'dart:ui' show Tristate;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

ShapeDecoration _decorationOf(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(
      of: find.byType(PillButton),
      matching: find.byType(DecoratedBox),
    ),
  );
  return box.decoration as ShapeDecoration;
}

void main() {
  group('PillButton', () {
    testWidgets('announces its label once, as an enabled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTestApp(
        tester,
        home: PillButton(text: 'Start game', onTap: () {}),
      );

      final data = tester
          .getSemantics(find.bySemanticsLabel('Start game'))
          .getSemanticsData();
      expect(data.label, 'Start game');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('is not tappable when disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpTestApp(tester, home: const PillButton(text: 'Buy'));

      final data = tester
          .getSemantics(find.bySemanticsLabel('Buy'))
          .getSemanticsData();
      expect(data.flagsCollection.isEnabled, Tristate.isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('primary is the accent fill, secondary an outline', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        home: PillButton(
          text: 'Start game',
          type: PillButtonType.primary,
          onTap: () {},
        ),
      );
      final palette = containerOf(tester).read(themeProvider).palette;
      expect(_decorationOf(tester).color, palette.accent);
      final label = tester.widget<Text>(find.text('Start game'));
      expect(label.style!.color, palette.onAccentText);

      await pumpTestApp(
        tester,
        home: PillButton(text: 'Next', onTap: () {}),
      );
      final outline = _decorationOf(tester);
      expect(outline.color, isNull);
      expect((outline.shape as StadiumBorder).side.width, greaterThan(0));
    });

    testWidgets('grows with the text scale instead of clipping the label', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        home: SizedBox(
          width: 200,
          child: PillButton(text: 'Restore purchases now', onTap: () {}),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(PillButton)).height,
        greaterThan(AppDimensions.pillButtonHeight),
      );
    });

    testWidgets('compact fits its label at control height', (tester) async {
      await pumpTestApp(
        tester,
        home: Row(
          mainAxisSize: MainAxisSize.min,
          children: [PillButton(text: 'Reset', compact: true, onTap: () {})],
        ),
      );
      final size = tester.getSize(find.byType(PillButton));
      expect(size.height, AppDimensions.controlHeight);
      expect(size.width, greaterThanOrEqualTo(PillButton.minCompactWidth));
      expect(size.width, lessThan(300));
    });

    testWidgets('activating it gives one feedback and one tap', (tester) async {
      var taps = 0;
      final feedback = <UiFeedback>[];
      await pumpTestApp(
        tester,
        home: Builder(
          builder: (context) => PaletteScope(
            palette: context.palette,
            onFeedback: feedback.add,
            child: PillButton(text: 'Go', onTap: () => taps++),
          ),
        ),
      );
      await tester.tap(find.byType(PillButton));
      expect(taps, 1);
      expect(feedback, [UiFeedback.tap]);
    });
  });
}
