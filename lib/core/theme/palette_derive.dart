import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// Builds a Hairline palette from a canvas, text colour and accent.
///
/// [dim] is the colour between [fg] and [bg] that still reads as text
/// (4.5:1 on [bg]); [line] is a faint mix of the two. Remaining tokens are
/// derived by [HairlinePalette] itself.
HairlinePalette deriveHairlinePalette({
  required String name,
  required bool dark,
  required Color bg,
  required Color fg,
  required Color accent,
  Color? onAccent,
}) {
  return HairlinePalette(
    name: name,
    dark: dark,
    bg: bg,
    fg: fg,
    dim: Color(
      toward(mix(fg, bg, 0.55).toARGB32(), fg.toARGB32(), bg.toARGB32(), 4.5),
    ),
    line: mix(bg, fg, dark ? 0.18 : 0.13),
    accent: accent,
    onAccent: onAccent ?? bg,
  );
}

/// The thin ring drawn around every orb so it stays visible on any canvas.
Color orbOutlineColor(HairlinePalette palette) =>
    palette.fg.withValues(alpha: AppDimensions.orbOutlineOpacity);
