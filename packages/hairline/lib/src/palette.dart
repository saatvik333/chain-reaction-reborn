import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Opacity of an accent wash behind a highlighted row (`Palette.TINT`).
const double kHairlineTint = 0.10;

/// Opacity of a softened accent stroke (`Palette.STROKE_ALPHA`).
const double kHairlineStrokeAlpha = 0.85;

const int _ink = 0xFF000000;
const int _paper = 0xFFFFFFFF;

/// Colour tokens. Six are chosen; three are derived so text and strokes keep
/// WCAG contrast. Derivation matches `me.saatvik.hairline.Palette`.
@immutable
class HairlinePalette {
  factory HairlinePalette({
    required String name,
    required bool dark,
    required Color bg,
    required Color fg,
    required Color dim,
    required Color line,
    required Color accent,
    required Color onAccent,
  }) {
    final bgI = bg.toARGB32();
    final fgI = fg.toARGB32();
    final accentI = accent.toARGB32();
    final onAccentI = onAccent.toARGB32();
    final dangerBase = dark ? 0xFFE5534B : 0xFFC62828;
    final dangerPole = dark ? _paper : _ink;
    return HairlinePalette._(
      name: name,
      dark: dark,
      bg: bg,
      fg: fg,
      dim: dim,
      line: line,
      accent: accent,
      onAccent: onAccent,
      accentText: Color(_accentText(bgI, fgI, accentI, 4.5)),
      onAccentText: Color(_onAccentText(onAccentI, accentI, 4.5)),
      accentStroke: Color(_accentStroke(bgI, fgI, accentI, 3)),
      controlBorder: Color(toward(line.toARGB32(), fgI, bgI, 3)),
      dangerText: Color(toward(dangerBase, dangerPole, bgI, 4.5)),
    );
  }

  const HairlinePalette._({
    required this.name,
    required this.dark,
    required this.bg,
    required this.fg,
    required this.dim,
    required this.line,
    required this.accent,
    required this.onAccent,
    required this.accentText,
    required this.onAccentText,
    required this.accentStroke,
    required this.controlBorder,
    required this.dangerText,
  });

  final String name;
  final bool dark;
  final Color bg;
  final Color fg;
  final Color dim;
  final Color line;
  final Color accent;
  final Color onAccent;
  final Color accentText;
  final Color onAccentText;
  final Color accentStroke;

  /// `line` lifted to at least 3:1 on `bg` (4.5:1 high contrast) for
  /// interactive control outlines (pills, steppers, segments, swatches,
  /// sheets) per WCAG 2.2 SC 1.4.11.
  final Color controlBorder;

  /// High-contrast semantic red for destructive action foregrounds: at least
  /// 4.5:1 on `bg` (7:1 in [contrasted]).
  final Color dangerText;

  /// High-contrast variant: same name, bg and accent; raised bars as in Java.
  HairlinePalette contrasted() {
    final bgI = bg.toARGB32();
    final pole = contrastInts(_ink, bgI) >= contrastInts(_paper, bgI)
        ? _ink
        : _paper;
    final f = toward(fg.toARGB32(), pole, bgI, 7);
    final dangerBase = dark ? 0xFFE5534B : 0xFFC62828;
    return HairlinePalette._(
      name: name,
      dark: dark,
      bg: bg,
      fg: Color(f),
      dim: Color(toward(dim.toARGB32(), f, bgI, 7)),
      line: Color(toward(line.toARGB32(), f, bgI, 3)),
      accent: accent,
      onAccent: onAccent,
      accentText: Color(_accentText(bgI, pole, accent.toARGB32(), 7)),
      onAccentText: Color(_onAccentText(onAccent.toARGB32(), accent.toARGB32(), 7)),
      accentStroke: Color(_accentStroke(bgI, f, accent.toARGB32(), 4.5)),
      controlBorder: Color(toward(line.toARGB32(), f, bgI, 4.5)),
      dangerText: Color(toward(dangerBase, pole, bgI, 7)),
    );
  }

  /// Mix every token, derived ones included. Name comes from [b].
  static HairlinePalette lerp(HairlinePalette a, HairlinePalette b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return HairlinePalette._(
      name: b.name,
      dark: t < 0.5 ? a.dark : b.dark,
      bg: mix(a.bg, b.bg, t),
      fg: mix(a.fg, b.fg, t),
      dim: mix(a.dim, b.dim, t),
      line: mix(a.line, b.line, t),
      accent: mix(a.accent, b.accent, t),
      onAccent: mix(a.onAccent, b.onAccent, t),
      accentText: mix(a.accentText, b.accentText, t),
      onAccentText: mix(a.onAccentText, b.onAccentText, t),
      accentStroke: mix(a.accentStroke, b.accentStroke, t),
      controlBorder: mix(a.controlBorder, b.controlBorder, t),
      dangerText: mix(a.dangerText, b.dangerText, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HairlinePalette &&
      other.name == name &&
      other.dark == dark &&
      other.bg == bg &&
      other.fg == fg &&
      other.dim == dim &&
      other.line == line &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.accentText == accentText &&
      other.onAccentText == onAccentText &&
      other.accentStroke == accentStroke &&
      other.controlBorder == controlBorder &&
      other.dangerText == dangerText;

  @override
  int get hashCode => Object.hash(
    name,
    dark,
    bg,
    fg,
    dim,
    line,
    accent,
    onAccent,
    accentText,
    onAccentText,
    accentStroke,
    controlBorder,
    dangerText,
  );
}

/// Built-in themes, in swatch order. Values match `Palette.BUILT_IN`.
abstract final class HairlinePalettes {
  static final HairlinePalette aurum = HairlinePalette(
    name: 'Aurum',
    dark: true,
    bg: const Color(0xFF2B2A27),
    fg: const Color(0xFFE9E5D9),
    dim: const Color(0xFF9C978A),
    line: const Color(0xFF4A4741),
    accent: const Color(0xFFBCAD7E),
    onAccent: const Color(0xFF2B2A27),
  );

  static final HairlinePalette ambra = HairlinePalette(
    name: 'Ambra',
    dark: true,
    bg: const Color(0xFF353432),
    fg: const Color(0xFFEDEBE8),
    dim: const Color(0xFFA19D98),
    line: const Color(0xFF4E4C48),
    accent: const Color(0xFFF08A2E),
    onAccent: const Color(0xFFFFF8F0),
  );

  static final HairlinePalette rosa = HairlinePalette(
    name: 'Rosa',
    dark: false,
    bg: const Color(0xFFFAF9F9),
    fg: const Color(0xFF4A4646),
    dim: const Color(0xFF757070),
    line: const Color(0xFFE4DEDE),
    accent: const Color(0xFFC4575E),
    onAccent: const Color(0xFFFFFFFF),
  );

  static final HairlinePalette celeste = HairlinePalette(
    name: 'Celeste',
    dark: false,
    bg: const Color(0xFFF5F7F8),
    fg: const Color(0xFF4B5055),
    dim: const Color(0xFF6A7076),
    line: const Color(0xFFDCE2E6),
    accent: const Color(0xFF6A9EC4),
    onAccent: const Color(0xFFFFFFFF),
  );

  static final HairlinePalette salvia = HairlinePalette(
    name: 'Salvia',
    dark: false,
    bg: const Color(0xFFEFF1EB),
    fg: const Color(0xFF3F453D),
    dim: const Color(0xFF676E64),
    line: const Color(0xFFD6DCD1),
    accent: const Color(0xFF7D9A78),
    onAccent: const Color(0xFFFFFFFF),
  );

  static final HairlinePalette notte = HairlinePalette(
    name: 'Notte',
    dark: true,
    bg: const Color(0xFF000000),
    fg: const Color(0xFFE6E6E6),
    dim: const Color(0xFF8A8A8A),
    line: const Color(0xFF262626),
    accent: const Color(0xFFE6E6E6),
    onAccent: const Color(0xFF000000),
  );

  static final List<HairlinePalette> builtIn = [
    aurum,
    ambra,
    rosa,
    celeste,
    salvia,
    notte,
  ];
}

/// Per-channel mix of two colours, alpha included, matching `Palette.mix`.
Color mix(Color a, Color b, double t) {
  if (t <= 0) return a;
  if (t >= 1) return b;
  return Color(mixInts(a.toARGB32(), b.toARGB32(), t));
}

int mixInts(int c1, int c2, double t) {
  if (t <= 0) return c1;
  if (t >= 1) return c2;
  final a = _ch(c1 >>> 24, c2 >>> 24, t);
  final r = _ch((c1 >> 16) & 0xFF, (c2 >> 16) & 0xFF, t);
  final g = _ch((c1 >> 8) & 0xFF, (c2 >> 8) & 0xFF, t);
  final b = _ch(c1 & 0xFF, c2 & 0xFF, t);
  return (a << 24) | (r << 16) | (g << 8) | b;
}

int _ch(int x, int y, double t) => (x + (y - x) * t).round();

/// WCAG 2 contrast of two opaque colours.
double contrast(Color a, Color b) => contrastInts(a.toARGB32(), b.toARGB32());

double contrastInts(int a, int b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

double _luminance(int c) {
  return 0.2126 * _lin((c >> 16) & 0xFF) +
      0.7152 * _lin((c >> 8) & 0xFF) +
      0.0722 * _lin(c & 0xFF);
}

double _lin(int v) {
  final s = v / 255.0;
  return s <= 0.03928 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
}

/// Multiplies the colour's existing alpha by [a] (`Palette.alpha`).
Color hairlineAlpha(Color c, double a) {
  if (a >= 1) return c;
  if (a <= 0) return c.withValues(alpha: 0);
  return c.withValues(alpha: c.a * a);
}

/// [c] moved toward [goal] in 2% steps until it reaches [ratio] on [bg].
int toward(int c, int goal, int bg, double ratio) {
  var out = c;
  for (var i = 1; i <= 50 && contrastInts(out, bg) < ratio; i++) {
    out = mixInts(c, goal, i / 50);
  }
  return out;
}

int _accentText(int bg, int fg, int accent, double ratio) {
  final tint = mixInts(bg, accent, kHairlineTint);
  var at = accent;
  for (
    var i = 1;
    i <= 50 &&
        (contrastInts(at, bg) < ratio || contrastInts(at, tint) < ratio);
    i++
  ) {
    at = mixInts(accent, fg, i / 50);
  }
  return at;
}

int _accentStroke(int bg, int fg, int accent, double ratio) {
  var at = accent;
  for (
    var i = 1;
    i <= 50 && contrastInts(mixInts(bg, at, kHairlineStrokeAlpha), bg) < ratio;
    i++
  ) {
    at = mixInts(accent, fg, i / 50);
  }
  return at;
}

int _onAccentText(int onAccent, int accent, double ratio) {
  if (contrastInts(onAccent, accent) >= ratio) return onAccent;
  final pole = contrastInts(_ink, accent) >= contrastInts(_paper, accent)
      ? _ink
      : _paper;
  return contrastInts(onAccent, accent) >= contrastInts(pole, accent)
      ? onAccent
      : pole;
}
