import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Thin line glyphs with round caps, drawn rather than taken from an icon
/// font so they share one stroke weight.
enum Glyph {
  back,
  previous,
  next,
  pause,
  undo,
  lock,
  outward,
  settings,
  bag,
  info,
}

/// A [glyph] [size] across in [color]. Decorative: the control it sits in
/// carries the name.
class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {required this.color, this.size = 24, super.key});

  final Glyph glyph;
  final Color color;
  final double size;

  /// Stroke width on the 24-unit grid.
  static const double stroke = 1.6;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _GlyphPainter(glyph, color),
    ),
  );
}

class _GlyphPainter extends CustomPainter {
  _GlyphPainter(this.glyph, this.color);

  final Glyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = GlyphIcon.stroke * s.clamp(0.75, 1.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Offset p(double x, double y) => c + Offset(x * s, y * s);
    Path poly(List<(double, double)> points) {
      final path = Path()
        ..moveTo(
          p(points[0].$1, points[0].$2).dx,
          p(points[0].$1, points[0].$2).dy,
        );
      for (final (x, y) in points.skip(1)) {
        final o = p(x, y);
        path.lineTo(o.dx, o.dy);
      }
      return path;
    }

    switch (glyph) {
      case Glyph.back:
        canvas.drawPath(poly([(4, -7), (-3, 0), (4, 7)]), paint);
      case Glyph.previous:
        canvas.drawPath(poly([(3, -6), (-3, 0), (3, 6)]), paint);
      case Glyph.next:
        canvas.drawPath(poly([(-3, -6), (3, 0), (-3, 6)]), paint);
      case Glyph.pause:
        canvas
          ..drawLine(p(-3.5, -6.5), p(-3.5, 6.5), paint)
          ..drawLine(p(3.5, -6.5), p(3.5, 6.5), paint);
      case Glyph.undo:
        canvas
          ..drawArc(
            Rect.fromCircle(center: p(1, 1.5), radius: 6.5 * s),
            math.pi * 1.05,
            math.pi * 1.35,
            false,
            paint,
          )
          ..drawPath(poly([(-8, -4.5), (-5.5, 0), (-1, -2)]), paint);
      case Glyph.lock:
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: p(0, 3), width: 12 * s, height: 9 * s),
              Radius.circular(2.5 * s),
            ),
            paint,
          )
          ..drawArc(
            Rect.fromCircle(center: p(0, -2), radius: 3.5 * s),
            math.pi,
            math.pi,
            false,
            paint,
          )
          ..drawLine(p(-3.5, -2), p(-3.5, -1.5), paint)
          ..drawLine(p(3.5, -2), p(3.5, -1.5), paint);
      case Glyph.outward:
        canvas
          ..drawLine(p(-4.5, 4.5), p(4.5, -4.5), paint)
          ..drawPath(poly([(-2, -4.5), (4.5, -4.5), (4.5, 2)]), paint);
      case Glyph.settings:
        // Two sliders rather than a cog; each line stops at its knob.
        canvas
          ..drawLine(p(-8, -4), p(-5.6, -4), paint)
          ..drawLine(p(-0.4, -4), p(8, -4), paint)
          ..drawCircle(p(-3, -4), 2.6 * s, paint)
          ..drawLine(p(-8, 4), p(0.9, 4), paint)
          ..drawLine(p(6.1, 4), p(8, 4), paint)
          ..drawCircle(p(3.5, 4), 2.6 * s, paint);
      case Glyph.bag:
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: p(0, 2), width: 15 * s, height: 12 * s),
              Radius.circular(3 * s),
            ),
            paint,
          )
          ..drawArc(
            Rect.fromCircle(center: p(0, -4), radius: 3.5 * s),
            math.pi,
            math.pi,
            false,
            paint,
          );
      case Glyph.info:
        canvas
          ..drawCircle(c, 8.5 * s, paint)
          ..drawLine(p(0, -0.5), p(0, 4.5), paint)
          ..drawCircle(p(0, -4), 0.4 * s, paint);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}
