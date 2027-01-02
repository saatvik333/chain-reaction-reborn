import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hairline/hairline.dart';

void main() {
  for (final theme in AppThemes.all) {
    for (final isDark in [false, true]) {
      group('${theme.name} ${isDark ? 'dark' : 'light'}', () {
        final p = theme.palette(isDark: isDark);

        test('text and second lines read on the canvas (4.5:1)', () {
          expect(contrast(p.fg, p.bg), greaterThanOrEqualTo(4.5));
          expect(contrast(p.dim, p.bg), greaterThanOrEqualTo(4.5));
        });

        test('dim is quieter than fg', () {
          expect(contrast(p.dim, p.bg), lessThan(contrast(p.fg, p.bg)));
        });

        test('accent as text reads on the canvas and on its wash', () {
          final wash = mix(p.bg, p.accent, kHairlineTint);
          expect(contrast(p.accentText, p.bg), greaterThanOrEqualTo(4.5));
          expect(contrast(p.accentText, wash), greaterThanOrEqualTo(4.5));
        });

        test('text on an accent fill reads (4.5:1)', () {
          expect(contrast(p.onAccentText, p.accent), greaterThanOrEqualTo(4.5));
        });

        test('the accent as a ring is visible (3:1)', () {
          final softened = mix(p.bg, p.accentStroke, kHairlineStrokeAlpha);
          expect(contrast(softened, p.bg), greaterThanOrEqualTo(3));
        });

        test('high contrast raises text to 7:1 and lines to 3:1', () {
          final c = p.contrasted();
          expect(contrast(c.fg, c.bg), greaterThanOrEqualTo(7));
          expect(contrast(c.dim, c.bg), greaterThanOrEqualTo(7));
          expect(contrast(c.line, c.bg), greaterThanOrEqualTo(3));
          expect(contrast(c.accentText, c.bg), greaterThanOrEqualTo(7));
          expect(c.bg, p.bg);
        });
      });
    }
  }

  test('lerp returns its ends exactly and mixes every token between', () {
    final a = AppThemes.defaultTheme.palette(isDark: false);
    final b = AppThemes.earthy.palette(isDark: true);
    expect(HairlinePalette.lerp(a, b, 0), a);
    expect(HairlinePalette.lerp(a, b, 1), b);
    final mid = HairlinePalette.lerp(a, b, 0.5);
    expect(mid.bg, mix(a.bg, b.bg, 0.5));
    expect(mid.accentText, mix(a.accentText, b.accentText, 0.5));
  });

  test('Hairline built-ins keep their native tokens', () {
    expect(
      AppThemes.aurum.palette(isDark: true).bg,
      HairlinePalettes.aurum.bg,
    );
    expect(
      AppThemes.rosa.palette(isDark: false).accent,
      HairlinePalettes.rosa.accent,
    );
    expect(
      AppThemes.notte.palette(isDark: true).bg,
      HairlinePalettes.notte.bg,
    );
    expect(
      AppThemes.all.map((t) => t.name),
      [
        'Default',
        'Earthy',
        'Aurum',
        'Ambra',
        'Rosa',
        'Celeste',
        'Salvia',
        'Notte',
      ],
    );
    expect(AppThemes.byName('Pastel'), AppThemes.defaultTheme);
    expect(AppThemes.byName('Amoled'), AppThemes.defaultTheme);
  });

  test('each Hairline theme keeps its native interface tokens', () {
    void native(AppTheme theme, HairlinePalette palette) {
      final p = theme.palette(isDark: palette.dark);
      expect(p.bg, palette.bg);
      expect(p.fg, palette.fg);
      expect(p.dim, palette.dim);
      expect(p.line, palette.line);
      expect(p.accent, palette.accent);
    }

    native(AppThemes.aurum, HairlinePalettes.aurum);
    native(AppThemes.ambra, HairlinePalettes.ambra);
    native(AppThemes.rosa, HairlinePalettes.rosa);
    native(AppThemes.celeste, HairlinePalettes.celeste);
    native(AppThemes.salvia, HairlinePalettes.salvia);
    native(AppThemes.notte, HairlinePalettes.notte);
  });

  test('kept themes have distinct board accents', () {
    final boards = {
      for (final theme in AppThemes.all)
        theme.darkAccents.all.map((c) => c.toARGB32()).join(','),
    };
    expect(boards, hasLength(AppThemes.all.length));
  });

  test('each theme has its own accent', () {
    final accents = {
      for (final t in AppThemes.all) t.palette(isDark: false).accent,
    };
    expect(accents, hasLength(AppThemes.all.length));
  });
}
