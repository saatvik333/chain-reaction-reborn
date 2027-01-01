import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Opacity of an accent wash behind a highlighted row.
const double kTint = 0.10;

/// Opacity of a softened accent stroke.
const double kStrokeAlpha = 0.85;

const Color _ink = Color(0xFF000000);
const Color _paper = Color(0xFFFFFFFF);

/// The colour tokens every surface is drawn from.
///
/// Six are chosen ([bg], [fg], [dim], [line], [accent], [onAccent]); three
/// are derived so text and strokes keep WCAG contrast whatever the six are:
/// [accentText] (4.5:1 on [bg] and on the accent wash), [onAccentText]
/// (4.5:1 on [accent]) and [accentStroke] (3:1 on [bg]).
@immutable
class Palette {
  factory Palette({
    required bool dark,
    required Color bg,
    required Color fg,
    required Color dim,
    required Color line,
    required Color accent,
    required Color onAccent,
  }) {
    return Palette._(
      dark: dark,
      bg: bg,
      fg: fg,
      dim: dim,
      line: line,
      accent: accent,
      onAccent: onAccent,
      accentText: _accentText(bg, fg, accent, 4.5),
      onAccentText: _onAccentText(onAccent, accent, 4.5),
      accentStroke: _accentStroke(bg, fg, accent, 3),
    );
  }

  /// A palette from just a canvas, a text colour and an accent: [dim] is the
  /// colour between [fg] and [bg] that still reads as text (4.5:1 on [bg]),
  /// and [line] a faint mix of the two.
  factory Palette.derive({
    required bool dark,
    required Color bg,
    required Color fg,
    required Color accent,
    Color? onAccent,
  }) {
    return Palette(
      dark: dark,
      bg: bg,
      fg: fg,
      dim: toward(mix(fg, bg, 0.55), fg, bg, 4.5),
      line: mix(bg, fg, dark ? 0.18 : 0.13),
      accent: accent,
      onAccent: onAccent ?? bg,
    );
  }

  const Palette._({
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
  });

  /// In-between palette for a theme cross-fade: every token mixed, derived
  /// ones included.
  factory Palette.lerp(Palette a, Palette b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    return Palette._(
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
    );
  }

  final bool dark;

  /// The canvas, and the system bars behind it.
  final Color bg;

  /// Primary text and glyphs; 4.5:1 on [bg].
  final Color fg;

  /// Second lines, captions, idle icons; 4.5:1 on [bg].
  final Color dim;

  /// Hairlines and outlines. Decorative: never the only sign of a state.
  final Color line;

  /// The one saturated colour: what is on, chosen or live.
  final Color accent;
  final Color onAccent;

  /// The accent as text.
  final Color accentText;

  /// Text and glyphs on an [accent] fill.
  final Color onAccentText;

  /// The accent as a ring: focus, the selected swatch.
  final Color accentStroke;

  /// This palette for the system's high-contrast setting: [fg] and [dim] at
  /// 7:1, [line] at 3:1 so outlines read as boundaries, [accentText] at 7:1
  /// and [accentStroke] at 4.5:1.
  Palette contrasted() {
    final pole = contrast(_ink, bg) >= contrast(_paper, bg) ? _ink : _paper;
    final f = toward(fg, pole, bg, 7);
    return Palette._(
      dark: dark,
      bg: bg,
      fg: f,
      dim: toward(dim, f, bg, 7),
      line: toward(line, f, bg, 3),
      accent: accent,
      onAccent: onAccent,
      accentText: _accentText(bg, pole, accent, 7),
      onAccentText: _onAccentText(onAccent, accent, 7),
      accentStroke: _accentStroke(bg, f, accent, 4.5),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Palette &&
      other.dark == dark &&
      other.bg == bg &&
      other.fg == fg &&
      other.dim == dim &&
      other.line == line &&
      other.accent == accent &&
      other.onAccent == onAccent &&
      other.accentText == accentText &&
      other.onAccentText == onAccentText &&
      other.accentStroke == accentStroke;

  @override
  int get hashCode => Object.hash(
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
  );
}

/// [c] moved toward [goal] in 2 % steps until it reaches [ratio] on [bg]
/// (or reaches [goal]).
Color toward(Color c, Color goal, Color bg, double ratio) {
  var out = c;
  for (var i = 1; i <= 50 && contrast(out, bg) < ratio; i++) {
    out = mix(c, goal, i / 50);
  }
  return out;
}

Color _accentText(Color bg, Color fg, Color accent, double ratio) {
  final tint = mix(bg, accent, kTint);
  var at = accent;
  for (
    var i = 1;
    i <= 50 && (contrast(at, bg) < ratio || contrast(at, tint) < ratio);
    i++
  ) {
    at = mix(accent, fg, i / 50);
  }
  return at;
}

Color _accentStroke(Color bg, Color fg, Color accent, double ratio) {
  var at = accent;
  for (
    var i = 1;
    i <= 50 && contrast(mix(bg, at, kStrokeAlpha), bg) < ratio;
    i++
  ) {
    at = mix(accent, fg, i / 50);
  }
  return at;
}

Color _onAccentText(Color onAccent, Color accent, double ratio) {
  if (contrast(onAccent, accent) >= ratio) return onAccent;
  final pole = contrast(_ink, accent) >= contrast(_paper, accent)
      ? _ink
      : _paper;
  return contrast(onAccent, accent) >= contrast(pole, accent) ? onAccent : pole;
}

/// Per-channel mix of two colours, alpha included.
Color mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// WCAG 2 contrast ratio of two opaque colours (1 to 21).
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}
