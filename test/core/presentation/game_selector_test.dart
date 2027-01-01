import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/game_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// A selector over [options] that remembers its choice.
class _Harness extends StatefulWidget {
  const _Harness(this.options);

  final List<String> options;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      child: GameSelector(
        label: 'Players',
        options: widget.options,
        selectedIndex: index,
        onChanged: (value) => setState(() => index = value),
        previousTooltip: 'Previous player count',
        nextTooltip: 'Next player count',
      ),
    );
  }
}

SemanticsData _selectorSemantics() =>
    find.semantics.byLabel('Players').evaluate().single.getSemanticsData();

Finder _chevron(String label) => find.ancestor(
  of: find.bySemanticsLabel(label),
  matching: find.byType(Pressable),
);

void main() {
  group('GameSelector', () {
    testWidgets('is one adjustable node with two named chevrons', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTestApp(tester, home: const _Harness(['2', '3', '4']));

      final data = _selectorSemantics();
      expect(data.value, '2');
      expect(data.increasedValue, '3');
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      expect(find.bySemanticsLabel('Previous player count'), findsOneWidget);
      expect(find.bySemanticsLabel('Next player count'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('increase and decrease actions change the value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpTestApp(tester, home: const _Harness(['2', '3', '4']));

      tester.semantics.performAction(
        find.semantics.byLabel('Players'),
        SemanticsAction.increase,
      );
      await tester.pump();
      expect(_selectorSemantics().value, '3');

      tester.semantics.performAction(
        find.semantics.byLabel('Players'),
        SemanticsAction.decrease,
      );
      await tester.pump();
      expect(_selectorSemantics().value, '2');
      handle.dispose();
    });

    testWidgets('stops at each end instead of wrapping', (tester) async {
      await pumpTestApp(tester, home: const _Harness(['2', '3']));

      expect(
        tester.widget<Pressable>(_chevron('Previous player count')).onTap,
        isNull,
      );
      await tester.tap(_chevron('Next player count'));
      await tester.pump();
      expect(find.text('3'), findsOneWidget);
      expect(
        tester.widget<Pressable>(_chevron('Next player count')).onTap,
        isNull,
      );
    });

    testWidgets('a long value moves nothing: same height, same chevrons', (
      tester,
    ) async {
      await pumpTestApp(
        tester,
        home: const _Harness(['Small', 'A much longer grid size name']),
        textScale: 1.5,
      );
      Rect rectOf(Finder f) => tester.getRect(f);
      final selector = rectOf(find.byType(GameSelector));
      final next = rectOf(_chevron('Next player count'));

      await tester.tap(_chevron('Next player count'));
      await tester.pump();

      expect(find.text('A much longer grid size name'), findsOneWidget);
      expect(rectOf(find.byType(GameSelector)), selector);
      expect(rectOf(_chevron('Next player count')), next);
      expect(tester.takeException(), isNull);
    });
  });
}
