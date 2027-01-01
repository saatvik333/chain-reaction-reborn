import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

Widget _host(Widget child, {double width = 400, bool scrolls = false}) {
  return MaterialApp(
    home: HairlineScope(
      palette: HairlinePalettes.celeste,
      child: HairlineSurface(
        scrolls: scrolls,
        child: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a surface gives text a Material ancestor', (tester) async {
    await tester.pumpWidget(
      _host(const HairlineStepper(value: '2')),
    );
    expect(
      find.ancestor(of: find.text('2'), matching: find.byType(Material)),
      findsWidgets,
    );
    final style = tester.widget<Text>(find.text('2')).style;
    expect(style?.decoration, isNot(TextDecoration.underline));
  });

  testWidgets('a stepper laid out at width 0 recovers when width returns', (
    tester,
  ) async {
    await tester.pumpWidget(_host(const HairlineStepper(value: '2'), width: 0));
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_host(const HairlineStepper(value: '2')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('2'), findsOneWidget);
    expect(
      tester.getSize(find.byType(HairlineStepper)).width,
      greaterThanOrEqualTo(152),
    );
  });

  testWidgets(
    'scrolling type follows 200% once, instrument type stops at 1.3x',
    (
      tester,
    ) async {
      Future<double> labelHeight({required bool scrolls}) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        await tester.pumpWidget(
          _host(
            Builder(
              builder: (context) => Text(
                'Players',
                style: HairlineType.label.copyWith(
                  fontSize: context.hairlineSp(HairlineTokens.label),
                ),
              ),
            ),
            scrolls: scrolls,
          ),
        );
        return tester.getSize(find.text('Players')).height;
      }

      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.platformDispatcher.textScaleFactorTestValue = 1;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Text(
              'Players',
              style: HairlineType.label.copyWith(
                fontSize: context.hairlineSp(HairlineTokens.label),
              ),
            ),
          ),
        ),
      );
      final base = tester.getSize(find.text('Players')).height;
      final scrolling = await labelHeight(scrolls: true);
      final instrument = await labelHeight(scrolls: false);
      expect(scrolling, closeTo(base * 2, 1));
      expect(instrument, closeTo(base * HairlineTokens.maxFontScale, 1));
      expect(instrument, lessThan(scrolling));
    },
  );

  testWidgets('a long stepper value stays clear of the end chevrons', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _host(const HairlineStepper(value: 'Extra small'), width: 280),
    );
    final stepper = tester.getRect(find.byType(HairlineStepper));
    final value = tester.getRect(find.text('Extra small'));
    expect(value.left - stepper.left, greaterThanOrEqualTo(40));
    expect(stepper.right - value.right, greaterThanOrEqualTo(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a scrolling segmented choice stacks when labels would shrink', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      _host(
        HairlineSegmented(
          options: const ['With friends', 'Vs computer'],
          selected: 0,
          onSelected: (_) {},
        ),
        width: 240,
        scrolls: true,
      ),
    );
    expect(find.byType(HairlineRadio), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
