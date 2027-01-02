import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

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

  testWidgets('all bar and outbound glyphs use Lucide 300', (tester) async {
    await tester.pumpWidget(
      _host(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HairlinePauseIcon(color: Color(0xFFFFFFFF)),
            HairlineUndoIcon(color: Color(0xFFFFFFFF)),
            HairlineInfoIcon(color: Color(0xFFFFFFFF)),
            HairlineSettingsIcon(color: Color(0xFFFFFFFF)),
            HairlineOutboundIcon(color: Color(0xFFFFFFFF)),
          ],
        ),
      ),
    );
    Icon iconOf(Type type) => tester.widget<Icon>(
      find.descendant(of: find.byType(type), matching: find.byType(Icon)),
    );
    expect(iconOf(HairlinePauseIcon).icon, LucideIcons300.pause);
    expect(iconOf(HairlineUndoIcon).icon, LucideIcons300.undo2);
    expect(iconOf(HairlineInfoIcon).icon, LucideIcons300.info);
    expect(iconOf(HairlineSettingsIcon).icon, LucideIcons300.slidersHorizontal);
    expect(iconOf(HairlineOutboundIcon).icon, LucideIcons300.arrowUpRight);
    expect(iconOf(HairlinePauseIcon).size, 24);
    expect(iconOf(HairlineUndoIcon).size, 24);
  });

  testWidgets('the outbound mark is the kit 18 dp diagonal', (tester) async {
    await tester.pumpWidget(_host(const HairlineOutboundIcon()));
    expect(
      tester.getSize(find.byType(HairlineOutboundIcon)),
      const Size.square(HairlineOutboundIcon.defaultSize),
    );
  });
}
