import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:flutter/material.dart';

/// The orbs of one cell, painted by [AtomPainter] and animated by [animation]
/// without rebuilding.
class AtomWidget extends StatelessWidget {
  const AtomWidget({
    required this.color,
    required this.outlineColor,
    required this.count,
    required this.animation,
    required this.cellSize,
    super.key,
    this.angleOffset = 0.0,
    this.isUnstable = false,
    this.isCritical = false,
    this.isAtomRotationOn = true,
    this.isAtomVibrationOn = true,
    this.isAtomBreathingOn = true,
    this.seatLabel,
  });
  final Color color;
  final Color outlineColor;
  final int count;
  final int? seatLabel;
  final bool isUnstable;
  final bool isCritical;
  final bool isAtomRotationOn;
  final bool isAtomVibrationOn;
  final bool isAtomBreathingOn;
  final Animation<double> animation;
  final double angleOffset;

  /// The size of the cell containing this atom.
  /// Atoms scale proportionally to cell size.
  final double cellSize;

  @override
  Widget build(BuildContext context) {
    if (color == Colors.transparent || count == 0) {
      return const SizedBox.shrink();
    }

    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(cellSize),
        painter: AtomPainter(
          animation: animation,
          color: color,
          outlineColor: outlineColor,
          count: count,
          isUnstable: isUnstable,
          isCritical: isCritical,
          isRotationOn: isAtomRotationOn,
          isVibrationOn: isAtomVibrationOn,
          isBreathingOn: isAtomBreathingOn,
          angleOffset: angleOffset,
          cellSize: cellSize,
          seatLabel: seatLabel,
        ),
      ),
    );
  }
}
