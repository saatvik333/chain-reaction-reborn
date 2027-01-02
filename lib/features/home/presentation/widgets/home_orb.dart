import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/theme/palette_derive.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairline/hairline.dart';

/// The mark on the home screen: a still 3×3 Hairline board, drawn the same
/// way as play (hairlines, player colours, 1/2/3 orb clusters). Flat and
/// still (no shadow, no glow, nothing animates), and purely decorative, so
/// hidden from semantics.
class HomeOrb extends ConsumerWidget {
  const HomeOrb({this.maxSize = _maxSize, super.key});

  /// Upper bound when the parent offers a tight square, as on the home
  /// instrument. Loose parents keep the original 80–180 dp range.
  final double maxSize;

  static const double _minSize = 80;
  static const double _maxSize = 180;
  static const double _sizeFactor = 0.4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hairline;
    final seats = ref.watch(themeProvider.select((t) => t.playerColors));
    final first = seats.isNotEmpty ? seats[0] : p.fg;
    final second = seats.length > 1 ? seats[1] : p.accent;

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
            painter: _BoardMarkPainter(
              line: p.line,
              outline: orbOutlineColor(p),
              first: first,
              second: second,
            ),
          ),
        );
      },
    );
  }
}

/// A legal mid-game snapshot: corners hold 1, edges 2, centre 3.
const List<_MarkCell> _cells = [
  _MarkCell(row: 0, col: 0, owner: 0, count: 1),
  _MarkCell(row: 0, col: 1, owner: 1, count: 2),
  _MarkCell(row: 0, col: 2, owner: 0, count: 1),
  _MarkCell(row: 1, col: 1, owner: 1, count: 3),
  _MarkCell(row: 1, col: 2, owner: 0, count: 2),
  _MarkCell(row: 2, col: 0, owner: 1, count: 1),
  _MarkCell(row: 2, col: 1, owner: 0, count: 2),
];

class _MarkCell {
  const _MarkCell({
    required this.row,
    required this.col,
    required this.owner,
    required this.count,
  });

  final int row;
  final int col;
  final int owner;
  final int count;
}

class _BoardMarkPainter extends CustomPainter {
  _BoardMarkPainter({
    required this.line,
    required this.outline,
    required this.first,
    required this.second,
  });

  final Color line;
  final Color outline;
  final Color first;
  final Color second;

  static const int _n = 3;

  Color _owner(int owner) => owner == 0 ? first : second;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final cell = d / _n;
    const stroke = HairlineTokens.hairline;
    const half = stroke / 2;

    final grid = Paint()
      ..color = line
      ..strokeWidth = stroke;
    for (var i = 0; i <= _n; i++) {
      final x = (d * i / _n).clamp(half, d - half);
      canvas.drawLine(Offset(x, 0), Offset(x, d), grid);
      final y = (d * i / _n).clamp(half, d - half);
      canvas.drawLine(Offset(0, y), Offset(d, y), grid);
    }

    final scale = AtomPainter.scaleFor(cell);
    final radius = AppDimensions.orbSizeSmall / 2 * scale;
    for (final cellState in _cells) {
      final origin = Offset(
        (cellState.col + 0.5) * cell,
        (cellState.row + 0.5) * cell,
      );
      final fill = Paint()..color = _owner(cellState.owner);
      final ring = Paint()
        ..color = outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppDimensions.orbOutlineWidth;
      for (final offset in _cluster(cellState.count, scale)) {
        canvas
          ..drawCircle(origin + offset, radius, fill)
          ..drawCircle(origin + offset, radius, ring);
      }
    }
  }

  /// Same cluster geometry as [AtomPainter], with motion off.
  static List<Offset> _cluster(int count, double scale) {
    switch (count) {
      case 1:
        return const [Offset.zero];
      case 2:
        final d = AppDimensions.atomSpacing2 * scale;
        return [Offset(-d, -d), Offset(d, d)];
      default:
        return [
          Offset(0, -AppDimensions.atomTriangleTopY * scale),
          Offset(
            -AppDimensions.atomTriangleBottomX * scale,
            AppDimensions.atomTriangleBottomY * scale,
          ),
          Offset(
            AppDimensions.atomTriangleBottomX * scale,
            AppDimensions.atomTriangleBottomY * scale,
          ),
        ];
    }
  }

  @override
  bool shouldRepaint(_BoardMarkPainter old) =>
      old.line != line ||
      old.outline != outline ||
      old.first != first ||
      old.second != second;
}
