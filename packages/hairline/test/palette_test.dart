import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

void main() {
  test('built-in derived tokens match Hairline DESIGN.md', () {
    expect(HairlinePalettes.aurum.accentText.toARGB32() & 0xFFFFFF, 0xBCAD7E);
    expect(HairlinePalettes.ambra.accentText.toARGB32() & 0xFFFFFF, 0xF09441);
    expect(HairlinePalettes.ambra.onAccentText.toARGB32() & 0xFFFFFF, 0x000000);
    expect(HairlinePalettes.rosa.accentText.toARGB32() & 0xFFFFFF, 0xA25257);
    expect(HairlinePalettes.rosa.onAccentText.toARGB32() & 0xFFFFFF, 0x000000);
    expect(HairlinePalettes.celeste.accentText.toARGB32() & 0xFFFFFF, 0x576E7F);
    expect(HairlinePalettes.celeste.accentStroke.toARGB32() & 0xFFFFFF, 0x5E809A);
    expect(HairlinePalettes.salvia.accentStroke.toARGB32() & 0xFFFFFF, 0x697F65);
    expect(HairlinePalettes.notte.accentText.toARGB32() & 0xFFFFFF, 0xE6E6E6);
  });

  test('built-ins keep 4.5:1 text on the canvas', () {
    for (final p in HairlinePalettes.builtIn) {
      expect(contrast(p.fg, p.bg), greaterThanOrEqualTo(4.5), reason: p.name);
      expect(contrast(p.dim, p.bg), greaterThanOrEqualTo(4.5), reason: p.name);
      expect(contrast(p.accentText, p.bg), greaterThanOrEqualTo(4.5), reason: p.name);
      expect(
        contrast(p.onAccentText, p.accent),
        greaterThanOrEqualTo(4.5),
        reason: p.name,
      );
    }
  });

  test('rules are mode-agnostic and name every UI state', () {
    expect(HairlineRules.stableLayout, isTrue);
    expect(HairlineRules.minimalLanguage, isTrue);
    expect(HairlineRules.explicitStates, isTrue);
    expect(HairlineRules.modeAgnostic, isTrue);
    expect(HairlineRules.fullyFree, isTrue);
    expect(HairlineRules.themesUngated, isTrue);
    expect(HairlineRules.coffeeIsOutboundLink, isTrue);
    expect(HairlineThemes.ungated, isTrue);
    expect(HairlineTokens.CAPTION, 12);
    expect(HairlineTokens.caption, HairlineTokens.CAPTION);
    expect(HairlineType.caption.fontSize, 12);
    expect(HairlineUiState.values, hasLength(7));
    expect(HairlineStatePaint.of(HairlineUiState.error).secondLineIsAlert, isTrue);
    expect(HairlineStatePaint.of(HairlineUiState.disabled).enabled, isFalse);
    expect(HairlineStatePaint.of(HairlineUiState.selected).usesAccent, isTrue);
  });

  test('every built-in theme is in the ungated list', () {
    expect(HairlineThemes.builtIn, hasLength(6));
    expect(
      HairlineThemes.builtIn.map((p) => p.name).toList(),
      ['Aurum', 'Ambra', 'Rosa', 'Celeste', 'Salvia', 'Notte'],
    );
    final row = HairlineThemesRow(selected: 5, onSelected: (_) {});
    expect(row.themes, HairlineThemes.builtIn);
    expect(row.sub, 'Notte');
  });

  test('shop items have no price and coffee is optional', () {
    const item = HairlineShopItem(label: 'Aurum', sub: 'Free');
    expect(item.label, 'Aurum');
    expect(item.sub, 'Free');
    const shop = HairlineShop(items: [item]);
    expect(shop.coffee, isNull);
    const coffee = HairlineCoffeeLink(onOpen: _noop);
    expect(coffee.label, 'Buy Me a Coffee');
  });
}

void _noop() {}
