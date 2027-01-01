import 'dart:math' as math;

import 'package:chain_reaction/core/design/design.dart';
import 'package:flutter/material.dart';

/// The orb on the home screen: a cell's ring, a thinner ring inside it and
/// the orb itself. Flat and still (no shadow, nothing animates), and purely
/// decorative, so hidden from semantics.
///
/// It is sized from the space it is given, so it renders correctly in
/// split-screen and resizable windows.
class HomeOrb extends StatelessWidget {
  const HomeOrb({super.key});

  static const double _minSize = 80;
  static const double _maxSize = 180;
  static const double _sizeFactor = 0.4;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = math.min(constraints.maxWidth, constraints.maxHeight);
        final size = (available * _sizeFactor).clamp(_minSize, _maxSize);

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

  // Proportions of the orb's diameter.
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
