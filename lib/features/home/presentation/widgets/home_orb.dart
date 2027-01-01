import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// The orb on the home screen: a cell's ring, a thinner ring inside it and
/// the orb itself. Flat and still (no shadow, nothing animates), and purely
/// decorative, so hidden from semantics.
class HomeOrb extends StatelessWidget {
  const HomeOrb({this.maxSize = _maxSize, super.key});

  /// Upper bound when the parent offers a tight square, as on the home
  /// instrument. Loose parents keep the original 80–180 dp range.
  final double maxSize;

  static const double _minSize = 80;
  static const double _maxSize = 180;
  static const double _sizeFactor = 0.4;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final available = math.min(
          maxW.isFinite ? maxW : maxSize,
          maxH.isFinite ? maxH : maxSize,
        );
        final tight = constraints.hasTightWidth && constraints.hasTightHeight;
        final size = tight
            ? available.clamp(_minSize, maxSize)
            : (available * _sizeFactor).clamp(_minSize, maxSize);

        return ExcludeSemantics(
          child: CustomPaint(
            size: Size.square(size),
            painter: _OrbPainter(ring: p.line, core: p.fg),
          ),
        );
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.ring, required this.core});

  final Color ring;
  final Color core;

  static const double _outerStroke = 0.1;
  static const double _innerDiameter = 0.5;
  static const double _innerStroke = 0.025;
  static const double _coreDiameter = 0.375;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final c = size.center(Offset.zero);

    void stroked(double diameter, double stroke) => canvas.drawCircle(
      c,
      (diameter - stroke) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = ring,
    );

    stroked(d, d * _outerStroke);
    stroked(d * _innerDiameter, d * _innerStroke);
    canvas.drawCircle(c, d * _coreDiameter / 2, Paint()..color = core);
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.ring != ring || old.core != core;
}
