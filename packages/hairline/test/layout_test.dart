import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

Future<ui.Color> _pixel(
  WidgetTester tester,
  GlobalKey key,
  Offset global,
) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await tester.runAsync(boundary.toImage);
  final data = await tester.runAsync(
    () => image!.toByteData(),
  );
  final local = boundary.globalToLocal(global);
  final width = image!.width;
  final height = image.height;
  // RenderRepaintBoundary.toImage defaults to pixelRatio 1.
  final x = local.dx.floor().clamp(0, width - 1);
  final y = local.dy.floor().clamp(0, height - 1);
  final offset = (y * width + x) * 4;
  final bytes = data!;
  return ui.Color.fromARGB(
    bytes.getUint8(offset + 3),
    bytes.getUint8(offset),
    bytes.getUint8(offset + 1),
    bytes.getUint8(offset + 2),
  );
}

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

  testWidgets('an area press washes the row itself', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: _host(
          HairlinePressable(
            shape: HairlineHitShape.area,
            onTap: () {},
            label: 'Buy Me a Coffee',
            child: const SizedBox(
              width: 280,
              height: 64,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Buy Me a Coffee'),
              ),
            ),
          ),
        ),
      ),
    );
    final row = tester.getRect(find.byType(HairlinePressable));
    final sample = Offset(row.right - 12, row.center.dy);
    final idle = await _pixel(tester, key, sample);
    final gesture = await tester.startGesture(sample);
    await tester.pump();
    final pressed = await _pixel(tester, key, sample);
    expect(pressed, isNot(idle));
    await gesture.up();
  });

  testWidgets('a swatch wash stays on the disc, not the larger hit box', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: _host(
          HairlineSwatch(
            theme: HairlinePalettes.celeste,
            selected: false,
            onTap: () {},
            label: 'Celeste theme',
          ),
        ),
      ),
    );
    final hit = tester.getRect(find.byType(HairlineSwatch));
    final outside = Offset(hit.left + 2, hit.center.dy);
    final idleOutside = await _pixel(tester, key, outside);
    final idleCentre = await _pixel(tester, key, hit.center);
    final gesture = await tester.startGesture(hit.center);
    await tester.pump();
    expect(await _pixel(tester, key, outside), idleOutside);
    expect(await _pixel(tester, key, hit.center), isNot(idleCentre));
    await gesture.up();
    await tester.pump();
  });

  testWidgets('a selected swatch ring is a full circle around the disc', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: _host(
          Center(
            child: HairlineSwatch(
              theme: HairlinePalettes.celeste,
              selected: true,
              onTap: () {},
              label: 'Celeste theme',
            ),
          ),
        ),
      ),
    );
    final hit = tester.getRect(find.byType(HairlineSwatch));
    expect(hit.width, closeTo(hit.height, 0.5));
    final ring = HairlinePalettes.celeste.accentStroke;
    final left = await _pixel(
      tester,
      key,
      Offset(hit.center.dx - 23.5, hit.center.dy),
    );
    final right = await _pixel(
      tester,
      key,
      Offset(hit.center.dx + 23.5, hit.center.dy),
    );
    expect(left, ring);
    expect(right, ring);
  });

  testWidgets('a stepper chevron wash stays inside the capsule', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: _host(
          HairlineStepper(
            value: '2',
            expand: true,
            onIncrease: () {},
            onDecrease: () {},
            increaseLabel: 'Next player count',
            decreaseLabel: 'Previous player count',
          ),
        ),
      ),
    );
    final stepper = tester.getRect(find.byType(HairlineStepper));
    final chevron = tester.getRect(find.bySemanticsLabel('Next player count'));
    final outside = Offset(chevron.center.dx, stepper.top + 1);
    final idleOutside = await _pixel(tester, key, outside);
    final idleChevron = await _pixel(tester, key, chevron.center);
    final endCenter = Offset(
      stepper.right - HairlineTokens.controlH / 2,
      stepper.center.dy,
    );
    final idleEnd = await _pixel(tester, key, endCenter);
    final gesture = await tester.startGesture(chevron.center);
    await tester.pump();
    expect(await _pixel(tester, key, outside), idleOutside);
    expect(await _pixel(tester, key, chevron.center), isNot(idleChevron));
    expect(await _pixel(tester, key, endCenter), isNot(idleEnd));
    await gesture.up();
    await tester.pump();
  });
}
