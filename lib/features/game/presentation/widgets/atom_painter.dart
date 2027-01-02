import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';

/// Draws the orbs of one cell, flat: one, two or three (cells never show
/// more than their capacity).
///
/// Repaints on every tick of [animation], the board's shared motion loop.
class AtomPainter extends CustomPainter {
  AtomPainter({
    required this.animation,
    required this.color,
    required this.outlineColor,
    required this.count,
    required this.isUnstable,
    required this.isCritical,
    required this.isRotationOn,
    required this.isVibrationOn,
    required this.isBreathingOn,
    required this.angleOffset,
    required this.cellSize,
    this.seatLabel,
  }) : super(repaint: animation);

  /// The board's motion loop, 0.0 to 1.0.
  final Animation<double> animation;
  final Color color;

  /// Thin ring around each orb so it stays visible on any background.
  final Color outlineColor;
  final int count;

  /// Optional player numeral (1..8) drawn inside each orb for colorblind /
  /// high-contrast play (WCAG 2.2 SC 1.4.1).
  final int? seatLabel;

  /// More orbs than the cell holds: it is about to explode.
  final bool isUnstable;

  /// The cell is full.
  final bool isCritical;
  final bool isRotationOn;
  final bool isVibrationOn;
  final bool isBreathingOn;

  /// Phase shift (0.0 to 1.0) so neighbouring cells don't move in lockstep.
  final double angleOffset;
  final double cellSize;

  /// How much orb geometry is scaled for a cell of [cellSize].
  static double scaleFor(double cellSize) =>
      (cellSize / AppDimensions.atomReferenceCellSize).clamp(0.5, 2.0);

  @override
  void paint(Canvas canvas, Size size) {
    if (color == Colors.transparent || count == 0) return;

    final scale = scaleFor(cellSize);
    final phase = animation.value + angleOffset;
    final center = Offset(size.width / 2, size.height / 2);

    final rotationAngle = isRotationOn && count > 1 ? phase * 2 * math.pi : 0.0;

    var vibrateX = 0.0;
    var vibrateY = 0.0;
    if (isVibrationOn && (isCritical || isUnstable)) {
      final v = math.sin(
        animation.value * AppDimensions.atomVibrationFrequency * math.pi,
      );
      final amplitude = AppDimensions.atomVibrationAmplitude * scale;
      vibrateX = v * amplitude;
      vibrateY = (1 - v.abs()) * amplitude * (v > 0 ? 1 : -1);
    }

    // Breathing moves the orbs apart and back together.
    final spread = isBreathingOn
        ? 1.0 +
              math.sin(phase * 4 * math.pi) * AppDimensions.atomBreathingScaleBy
        : 1.0;

    final radius = AppDimensions.orbSizeSmall / 2 * scale;
    final fill = Paint()..color = color;
    final outline = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppDimensions.orbOutlineWidth;

    final labelText = seatLabel?.toString();
    final labelPainter = labelText == null
        ? null
        : (TextPainter(
            text: TextSpan(
              text: labelText,
              style: TextStyle(
                color: color.computeLuminance() > 0.35
                    ? Colors.black
                    : Colors.white,
                fontSize: (radius * 1.15).clamp(8.0, 14.0),
                fontWeight: FontWeight.w500,
                height: 1,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout());

    void drawOrb(Offset offset) {
      canvas
        ..drawCircle(offset, radius, fill)
        ..drawCircle(offset, radius, outline);
      if (labelPainter != null) {
        labelPainter.paint(
          canvas,
          offset - Offset(labelPainter.width / 2, labelPainter.height / 2),
        );
      }
    }

    canvas
      ..save()
      ..translate(center.dx + vibrateX, center.dy + vibrateY)
      ..rotate(rotationAngle);

    switch (count) {
      case 1:
        drawOrb(Offset.zero);
      case 2:
        final d = AppDimensions.atomSpacing2 * scale * spread;
        drawOrb(Offset(-d, -d));
        drawOrb(Offset(d, d));
      default:
        final s = scale * spread;
        drawOrb(Offset(0, -AppDimensions.atomTriangleTopY * s));
        drawOrb(
          Offset(
            -AppDimensions.atomTriangleBottomX * s,
            AppDimensions.atomTriangleBottomY * s,
          ),
        );
        drawOrb(
          Offset(
            AppDimensions.atomTriangleBottomX * s,
            AppDimensions.atomTriangleBottomY * s,
          ),
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant AtomPainter oldDelegate) {
    return oldDelegate.animation != animation ||
        oldDelegate.color != color ||
        oldDelegate.outlineColor != outlineColor ||
        oldDelegate.count != count ||
        oldDelegate.isUnstable != isUnstable ||
        oldDelegate.isCritical != isCritical ||
        oldDelegate.isRotationOn != isRotationOn ||
        oldDelegate.isVibrationOn != isVibrationOn ||
        oldDelegate.isBreathingOn != isBreathingOn ||
        oldDelegate.angleOffset != angleOffset ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.seatLabel != seatLabel;
  }
}
