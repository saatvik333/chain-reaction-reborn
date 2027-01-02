import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/presentation/test_app.dart';

Finder _drawing() => find.descendant(
  of: find.byType(HomeOrb),
  matching: find.byType(CustomPaint),
);

void main() {
  group('HomeOrb', () {
    testWidgets('is still: nothing animates, with or without reduced motion', (
      tester,
    ) async {
      for (final disableAnimations in [false, true]) {
        await pumpTestApp(
          tester,
          disableAnimations: disableAnimations,
          home: const HomeOrb(),
        );
        await tester.pump(const Duration(seconds: 3));

        expect(
          tester.binding.transientCallbackCount,
          0,
          reason: 'disableAnimations: $disableAnimations',
        );
      }
    });

    testWidgets(
      'is a still Hairline board: grid, clusters, no shadow, blur or layer',
      (tester) async {
        await pumpTestApp(tester, home: const HomeOrb());

        final orb = tester.renderObject(_drawing());
        // 4 lines each way, 12 orbs with an outline each. No cell washes,
        // so the hairline grid stays the structure.
        expect(orb, paintsExactlyCountTimes(#drawRect, 0));
        expect(orb, paintsExactlyCountTimes(#drawLine, 8));
        expect(orb, paintsExactlyCountTimes(#drawCircle, 24));
        expect(orb, paintsExactlyCountTimes(#drawShadow, 0));
        expect(orb, paintsExactlyCountTimes(#saveLayer, 0));
      },
    );

    testWidgets('is decorative: hidden from the semantics tree', (
      tester,
    ) async {
      await pumpTestApp(tester, home: const HomeOrb());

      final excluded = tester.widget<ExcludeSemantics>(
        find
            .descendant(
              of: find.byType(HomeOrb),
              matching: find.byType(ExcludeSemantics),
            )
            .first,
      );
      expect(excluded.excluding, isTrue);
    });

    testWidgets('is sized from the space it is given, within limits', (
      tester,
    ) async {
      Future<double> sizeIn(double side) async {
        await pumpTestApp(
          tester,
          size: const Size(1200, 1200),
          home: ConstrainedBox(
            constraints: BoxConstraints.loose(Size.square(side)),
            child: const HomeOrb(),
          ),
        );
        return tester.getSize(_drawing()).width;
      }

      final tiny = await sizeIn(100);
      final medium = await sizeIn(300);
      final huge = await sizeIn(800);

      expect(tiny, 80);
      expect(medium, greaterThan(tiny));
      expect(medium, lessThan(huge));
      expect(huge, 180);
    });
  });
}
