import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/flying_atom.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:flutter/material.dart';

/// An orb flying from an exploding cell to its neighbour. Place it in a
/// [Stack] covering the grid.
class FlyingAtomWidget extends StatefulWidget {
  const FlyingAtomWidget({
    required this.atom,
    required this.cellSize,
    required this.outlineColor,
    super.key,
    this.duration = const Duration(
      milliseconds: AppDimensions.flightDurationMs,
    ),
  });
  final FlyingAtom atom;
  final Size cellSize;
  final Color outlineColor;

  /// Flight time; zero lands the orb at once.
  final Duration duration;

  @override
  State<FlyingAtomWidget> createState() => _FlyingAtomWidgetState();
}

class _FlyingAtomWidgetState extends State<FlyingAtomWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    unawaited(_controller.forward());
  }

  @override
  void didUpdateWidget(FlyingAtomWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller.duration = widget.duration;
      if (_controller.isAnimating) unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cellSize = widget.cellSize;
    final scale = AtomPainter.scaleFor(
      math.min(cellSize.width, cellSize.height),
    );
    final orbSize = AppDimensions.orbSizeSmall * scale;
    final color = Color(widget.atom.color);
    final atom = widget.atom;

    return AnimatedBuilder(
      animation: _progress,
      // Positions are derived from the current cell size on every frame, so a
      // resize mid-flight keeps the orb on its path.
      builder: (context, child) {
        final t = _progress.value;
        return Positioned(
          left: lerpDouble(atom.fromX, atom.toX, t)! * cellSize.width,
          top: lerpDouble(atom.fromY, atom.toY, t)! * cellSize.height,
          width: cellSize.width,
          height: cellSize.height,
          child: Center(child: child),
        );
      },
      child: SizedBox.square(
        dimension: orbSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            // Default width: 1dp, AppDimensions.orbOutlineWidth.
            border: Border.all(color: widget.outlineColor),
          ),
        ),
      ),
    );
  }
}
