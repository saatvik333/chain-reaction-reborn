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
            HairlineBackIcon(),
            HairlinePauseIcon(),
            HairlineUndoIcon(),
            HairlineInfoIcon(),
            HairlineSettingsIcon(),
          ],
        ),
      ),
    );
    for (final type in [
      HairlineBackIcon,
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
            HairlineBackIcon(color: Color(0xFFFFFFFF)),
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
    expect(iconOf(HairlineBackIcon).icon, LucideIcons300.arrowLeft);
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

  testWidgets('header back button and top bar buttons align on midline', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Column(
          children: [
            HairlineHeader(title: 'Settings', onBack: () {}),
            HairlineTopBar(
              leading: HairlineTopBarButton(
                icon: const HairlinePauseIcon(),
                label: 'Pause',
                onTap: () {},
              ),
              title: 'Game',
              trailing: HairlineTopBarButton(
                icon: const HairlineUndoIcon(),
                label: 'Undo',
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );

    final headerRect = tester.getRect(find.byType(HairlineHeader));
    final backRect = tester.getRect(find.bySemanticsLabel('Back'));
    final backIconRect = tester.getRect(find.byType(HairlineBackIcon));
    expect(backRect.size, const Size.square(HairlineTokens.touch));
    expect(backRect.center.dy, headerRect.center.dy);
    expect(backIconRect.center, backRect.center);

    final topBarRect = tester.getRect(find.byType(HairlineTopBar));
    final pauseRect = tester.getRect(find.bySemanticsLabel('Pause'));
    final undoRect = tester.getRect(find.bySemanticsLabel('Undo'));
    expect(pauseRect.center.dy, topBarRect.center.dy);
    expect(undoRect.center.dy, topBarRect.center.dy);
  });
}
