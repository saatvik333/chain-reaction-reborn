import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import 'scope.dart';
import 'tokens.dart';

/// Shared Hairline icon stroke: 1.5 dp, round caps and joins, matching `Kit`.
Paint hairlineGlyphPaint(Color color, {double? stroke}) {
  return Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke ?? HairlineTokens.iconStroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}

Color _glyphColor(
  BuildContext context,
  Color? color, {
  required Color fallback,
}) {
  return color ?? IconTheme.of(context).color ?? fallback;
}

/// Open chevron pointing left ([dir] -1) or right (+1), using Lucide 300
/// (1.5 dp stroke).
class HairlineChevron extends StatelessWidget {
  const HairlineChevron({
    this.dir = -1,
    this.size = HairlineTokens.headerChevron,
    this.stroke = HairlineTokens.headerStroke,
    this.color,
    super.key,
  });

  final int dir;
  final double size;
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconSize = size * 3.0;
    return Icon(
      dir < 0 ? LucideIcons300.chevronLeft : LucideIcons300.chevronRight,
      size: iconSize,
      color: color ?? context.hairline.fg,
    );
  }
}

/// Back arrow glyph, using Lucide 300 on the 24 dp Hairline grid.
class HairlineBackIcon extends StatelessWidget {
  const HairlineBackIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.arrowLeft,
      size: 24,
      color: _glyphColor(context, color, fallback: context.hairline.fg),
    );
  }
}

/// Settings glyph (two sliders), using Lucide 300 on the 24 dp Hairline grid.
class HairlineSettingsIcon extends StatelessWidget {
  const HairlineSettingsIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.slidersHorizontal,
      size: 24,
      color: _glyphColor(context, color, fallback: context.hairline.dim),
    );
  }
}

/// Info glyph (circle with i), using Lucide 300 on the 24 dp Hairline grid.
class HairlineInfoIcon extends StatelessWidget {
  const HairlineInfoIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.info,
      size: 24,
      color: _glyphColor(context, color, fallback: context.hairline.dim),
    );
  }
}

/// Pause glyph, using Lucide 300 on the 24 dp Hairline grid.
class HairlinePauseIcon extends StatelessWidget {
  const HairlinePauseIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.pause,
      size: 24,
      color: _glyphColor(context, color, fallback: context.hairline.dim),
    );
  }
}

/// Undo glyph, using Lucide 300 on the 24 dp Hairline grid.
class HairlineUndoIcon extends StatelessWidget {
  const HairlineUndoIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.undo2,
      size: 24,
      color: _glyphColor(context, color, fallback: context.hairline.dim),
    );
  }
}

/// Outbound arrow glyph, using Lucide 300.
class HairlineOutboundIcon extends StatelessWidget {
  const HairlineOutboundIcon({this.size = defaultSize, this.color, super.key});

  /// Tight box used on Info rows so the right inset matches the label.
  static const double defaultSize = 18;

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      LucideIcons300.arrowUpRight,
      size: size,
      color: _glyphColor(context, color, fallback: context.hairline.fg),
    );
  }
}

/// While [on], a 16 dp accent disc behind the glyph (`Kit.iconDisc`).
class HairlineIconDisc extends StatelessWidget {
  const HairlineIconDisc({required this.on, required this.child, super.key});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    return SizedBox.square(
      dimension: HairlineTokens.touch,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (on)
            Container(
              width: HairlineTokens.iconDisc * 2,
              height: HairlineTokens.iconDisc * 2,
              decoration: BoxDecoration(
                color: p.accent,
                shape: BoxShape.circle,
              ),
            ),
          IconTheme(
            data: IconThemeData(color: on ? p.onAccentText : p.dim),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// 1 dp rule in `line` (`Kit.rule`).
class HairlineRule extends StatelessWidget {
  const HairlineRule({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: HairlineTokens.hairline,
      width: double.infinity,
      child: ColoredBox(color: context.hairline.line),
    );
  }
}

/// 2 dp scroll thumb in `line` (`Kit.scrollThumb`).
class HairlineScrollThumb extends StatelessWidget {
  const HairlineScrollThumb({
    required this.viewExtent,
    required this.contentExtent,
    required this.scroll,
    required this.maxScroll,
    super.key,
  });

  final double viewExtent;
  final double contentExtent;
  final double scroll;
  final double maxScroll;

  @override
  Widget build(BuildContext context) {
    if (maxScroll <= 0) return const SizedBox.shrink();
    return CustomPaint(
      painter: _ThumbPainter(
        color: context.hairline.line,
        viewExtent: viewExtent,
        contentExtent: contentExtent,
        scroll: scroll,
        maxScroll: maxScroll,
      ),
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter({
    required this.color,
    required this.viewExtent,
    required this.contentExtent,
    required this.scroll,
    required this.maxScroll,
  });

  final Color color;
  final double viewExtent;
  final double contentExtent;
  final double scroll;
  final double maxScroll;

  @override
  void paint(Canvas canvas, Size size) {
    final trackH = viewExtent - 32;
    final thumbH = (trackH * viewExtent / contentExtent).clamp(
      HairlineTokens.scrollThumbMin,
      trackH,
    );
    final ty = 16 + (trackH - thumbH) * (scroll / maxScroll);
    canvas.drawLine(
      Offset(size.width / 2, ty),
      Offset(size.width / 2, ty + thumbH),
      Paint()
        ..color = color
        ..strokeWidth = HairlineTokens.scrollThumb
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.color != color ||
      old.viewExtent != viewExtent ||
      old.contentExtent != contentExtent ||
      old.scroll != scroll ||
      old.maxScroll != maxScroll;
}
