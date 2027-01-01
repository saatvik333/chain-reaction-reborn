import 'dart:ui' show CheckedState;

import 'package:chain_reaction/core/presentation/widgets/segmented_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// A pill over [ThemeMode] whose selection lives in [selected].
class _Harness extends StatefulWidget {
  const _Harness({required this.selected, required this.direction});

  final ValueNotifier<ThemeMode> selected;
  final TextDirection direction;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.selected,
      builder: (context, value, _) => Directionality(
        textDirection: widget.direction,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SegmentedPill<ThemeMode>(
            semanticLabel: 'Appearance',
            selected: value,
            onChanged: (mode) => widget.selected.value = mode,
            options: const [
              SegmentedPillOption(value: ThemeMode.system, label: 'System'),
              SegmentedPillOption(value: ThemeMode.light, label: 'Light'),
              SegmentedPillOption(value: ThemeMode.dark, label: 'Dark'),
            ],
          ),
        ),
      ),
    );
  }
}

Future<ValueNotifier<ThemeMode>> _pump(
  WidgetTester tester, {
  // The test font draws every glyph a full em wide, so side-by-side options
  // need more room than real text does.
  Size size = const Size(560, 300),
  double textScale = 1,
  bool disableAnimations = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  final selected = ValueNotifier(ThemeMode.system);
  addTearDown(selected.dispose);
  await pumpTestApp(
    tester,
    home: _Harness(selected: selected, direction: direction),
    size: size,
    textScale: textScale,
    disableAnimations: disableAnimations,
  );
  return selected;
}

SemanticsData _semanticsOf(WidgetTester tester, String label) =>
    tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

void main() {
  testWidgets('each option is a radio button; only the selected one checked', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    for (final label in ['System', 'Light', 'Dark']) {
      final data = _semanticsOf(tester, label);
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(
        data.flagsCollection.isChecked,
        label == 'System' ? CheckedState.isTrue : CheckedState.isFalse,
        reason: label,
      );
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
    expect(find.bySemanticsLabel('Appearance'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping an option selects it and moves the thumb', (
    tester,
  ) async {
    final selected = await _pump(tester);
    final thumb = find.byType(AnimatedPositionedDirectional);
    final startLeft = tester.getTopLeft(thumb).dx;

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(selected.value, ThemeMode.dark);
    expect(
      tester.getCenter(thumb).dx,
      moreOrLessEquals(tester.getCenter(find.text('Dark')).dx, epsilon: 20),
    );
    expect(tester.getTopLeft(thumb).dx, greaterThan(startLeft));
  });

  testWidgets('keyboard focus and Enter select an option', (tester) async {
    final selected = await _pump(tester);

    // System, then Light.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(selected.value, ThemeMode.light);
  });

  testWidgets('stacks the options when labels do not fit side by side', (
    tester,
  ) async {
    final selected = await _pump(
      tester,
      size: const Size(320, 600),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    final system = tester.getCenter(find.text('System'));
    final dark = tester.getCenter(find.text('Dark'));
    expect(dark.dy, greaterThan(system.dy));
    expect(dark.dx, moreOrLessEquals(system.dx, epsilon: 30));

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(selected.value, ThemeMode.dark);
  });

  testWidgets('options sit side by side at normal text size', (tester) async {
    await _pump(tester);

    final system = tester.getCenter(find.text('System'));
    final dark = tester.getCenter(find.text('Dark'));
    expect(dark.dy, moreOrLessEquals(system.dy, epsilon: 1));
    expect(dark.dx, greaterThan(system.dx));
  });

  testWidgets('with reduced motion the thumb jumps without animating', (
    tester,
  ) async {
    await _pump(tester, disableAnimations: true);
    final thumb = find.byType(AnimatedPositionedDirectional);

    await tester.tap(find.text('Dark'));
    await tester.pump();
    await tester.pump();

    expect(
      tester.getCenter(thumb).dx,
      moreOrLessEquals(tester.getCenter(find.text('Dark')).dx, epsilon: 20),
    );
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('in right-to-left layouts the thumb follows the option', (
    tester,
  ) async {
    await _pump(tester, direction: TextDirection.rtl);
    final thumb = find.byType(AnimatedPositionedDirectional);

    // System is first, so it sits on the right.
    expect(
      tester.getCenter(thumb).dx,
      moreOrLessEquals(tester.getCenter(find.text('System')).dx, epsilon: 20),
    );

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(thumb).dx,
      moreOrLessEquals(tester.getCenter(find.text('Dark')).dx, epsilon: 20),
    );
  });
}
