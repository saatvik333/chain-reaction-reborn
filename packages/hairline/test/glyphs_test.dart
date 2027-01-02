import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: HairlineScope(
      palette: HairlinePalettes.notte,
      child: HairlineSurface(child: Center(child: child)),
    ),
  );
}

void main() {
  testWidgets('bar glyphs share the 24 dp Hairline grid', (tester) async {
    await tester.pumpWidget(
      _host(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HairlinePauseIcon(),
            HairlineUndoIcon(),
            HairlineInfoIcon(),
            HairlineSettingsIcon(),
          ],
        ),
      ),
    );
    for (final type in [
      HairlinePauseIcon,
      HairlineUndoIcon,
      HairlineInfoIcon,
      HairlineSettingsIcon,
    ]) {
      final size = tester.getSize(find.byType(type));
      expect(size, const Size(24, 24), reason: '$type');
    }
  });

  testWidgets('the outbound mark is the kit 18 dp diagonal', (tester) async {
    await tester.pumpWidget(_host(const HairlineOutboundIcon()));
    expect(
      tester.getSize(find.byType(HairlineOutboundIcon)),
      const Size.square(HairlineOutboundIcon.defaultSize),
    );
  });
}
