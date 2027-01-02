import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/theme/palette_derive.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairline/hairline.dart';

/// The mark on the home screen: a 3×3 Hairline board drawn the same way as
/// play (hairlines, player colours, 1/2/3 orb clusters). It loops a quiet
/// chain-reaction sequence, or holds a still snapshot when animations are
/// off. Decorative, so hidden from semantics. No glow, no title.
class HomeOrb extends ConsumerStatefulWidget {
  const HomeOrb({this.maxSize = _maxSize, super.key});

  /// Upper bound when the parent offers a tight square, as on the home
  /// instrument. Loose parents keep the original 80–180 dp range.
  final double maxSize;

  static const double _minSize = 80;
  static const double _maxSize = 180;
  static const double _sizeFactor = 0.4;

  @override
  ConsumerState<HomeOrb> createState() => _HomeOrbState();
}

class _HomeOrbState extends ConsumerState<HomeOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;
  late final _MarkScript _script;

  @override
  void initState() {
    super.initState();
    _script = _MarkScript.build();
    _loop = AnimationController(vsync: this, duration: _script.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _loop
        ..stop()
        ..value = 0;
    } else if (!_loop.isAnimating) {
      unawaited(_loop.repeat());
    }
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final seats = ref.watch(themeProvider.select((t) => t.playerColors));
    final first = seats.isNotEmpty ? seats[0] : p.fg;
    final second = seats.length > 1 ? seats[1] : p.accent;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final available = math.min(
          maxW.isFinite ? maxW : widget.maxSize,
          maxH.isFinite ? maxH : widget.maxSize,
        );
        final tight = constraints.hasTightWidth && constraints.hasTightHeight;
        final size = tight
            ? available.clamp(HomeOrb._minSize, widget.maxSize)
            : (available * HomeOrb._sizeFactor).clamp(
                HomeOrb._minSize,
                widget.maxSize,
              );

        return ExcludeSemantics(
          child: CustomPaint(
            size: Size.square(size),
            painter: _BoardMarkPainter(
              line: p.line,
              outline: orbOutlineColor(p),
              first: first,
              second: second,
              script: _script,
              loop: reduce ? null : _loop,
            ),
          ),
        );
      },
    );
  }
}

/// Three legal 3×3 games. Each starts empty and ends on a different chain:
/// opposite corners, a top-edge sweep, then a centre burst.
@visibleForTesting
const List<List<(int, int, String)>> homeMarkLoopVariations = [
  [
    (0, 0, '1'),
    (2, 2, '2'),
    (0, 2, '1'),
    (2, 0, '2'),
    (0, 0, '1'),
    (2, 2, '2'),
    (0, 2, '1'),
  ],
  [
    (0, 1, '1'),
    (1, 0, '2'),
    (0, 1, '1'),
    (1, 2, '2'),
    (0, 1, '1'),
    (2, 1, '2'),
    (1, 1, '1'),
  ],
  [
    (1, 1, '1'),
    (0, 0, '2'),
    (1, 1, '1'),
    (2, 2, '2'),
    (1, 1, '1'),
    (0, 2, '2'),
    (1, 1, '1'),
    (2, 0, '2'),
  ],
];

/// Flattened moves, kept for tests that walk every placement.
@visibleForTesting
List<(int, int, String)> get homeMarkLoopMoves => [
  for (final variation in homeMarkLoopVariations) ...variation,
];

/// A legal mid-game snapshot used when motion is off: corners hold 1, edges
/// 2, centre 3.
const List<_MarkCell> _stillCells = [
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

class _Flight {
  const _Flight({
    required this.fromX,
    required this.fromY,
    required this.toX,
    required this.toY,
    required this.owner,
  });

  final int fromX;
  final int fromY;
  final int toX;
  final int toY;
  final int owner;
}

class _Beat {
  const _Beat.hold(this.grid, this.duration) : flights = const [];

  const _Beat.flight(this.grid, this.flights, this.duration);

  final List<List<Cell>> grid;
  final List<_Flight> flights;
  final Duration duration;

  bool get isFlight => flights.isNotEmpty;
}

class _MarkScript {
  _MarkScript(this.beats)
    : duration = beats.fold(
        Duration.zero,
        (sum, beat) => sum + beat.duration,
      );

  /// Quiet two-player sequence on a 3×3 board, resolved with [GameRules].
  factory _MarkScript.build() {
    const rules = GameRules();
    final beats = <_Beat>[];

    for (final moves in homeMarkLoopVariations) {
      var grid = _empty(rules);
      beats.add(_Beat.hold(grid, const Duration(milliseconds: 520)));
      for (final (x, y, player) in moves) {
        grid = rules.placeOrb(grid, x, y, player);
        beats.add(_Beat.hold(grid, const Duration(milliseconds: 480)));
        while (true) {
          final wave = rules.explodeWave(grid, playerId: player);
          if (wave == null) break;
          final owner = player == '1' ? 0 : 1;
          beats.add(
            _Beat.flight(
              wave.departed,
              [
                for (var i = 0; i < wave.sources.length; i++)
                  for (final target in wave.targets[i])
                    _Flight(
                      fromX: wave.sources[i].x,
                      fromY: wave.sources[i].y,
                      toX: target.x,
                      toY: target.y,
                      owner: owner,
                    ),
              ],
              const Duration(milliseconds: AppDimensions.flightDurationMs),
            ),
          );
          grid = wave.landed;
          beats.add(_Beat.hold(grid, const Duration(milliseconds: 220)));
        }
      }
      beats.add(_Beat.hold(grid, const Duration(milliseconds: 1100)));
    }

    beats.add(_Beat.hold(_empty(rules), const Duration(milliseconds: 640)));
    return _MarkScript(beats);
  }

  final List<_Beat> beats;
  final Duration duration;

  static List<List<Cell>> _empty(GameRules rules) => [
    for (var y = 0; y < 3; y++)
      [
        for (var x = 0; x < 3; x++)
          Cell(x: x, y: y, capacity: rules.calculateCapacity(x, y, 3, 3)),
      ],
  ];

  (_Beat beat, double t) at(double loopValue) {
    var remaining = loopValue * duration.inMicroseconds;
    for (final beat in beats) {
      final span = beat.duration.inMicroseconds;
      if (remaining <= span || beat == beats.last) {
        final t = span == 0 ? 1.0 : (remaining / span).clamp(0.0, 1.0);
        return (beat, t);
      }
      remaining -= span;
    }
    return (beats.last, 1);
  }
}

class _BoardMarkPainter extends CustomPainter {
  _BoardMarkPainter({
    required this.line,
    required this.outline,
    required this.first,
    required this.second,
    required this.script,
    required this.loop,
  }) : super(repaint: loop);

  final Color line;
  final Color outline;
  final Color first;
  final Color second;
  final _MarkScript script;
  final Animation<double>? loop;

  static const int _n = 3;

  Color _owner(int owner) => owner == 0 ? first : second;

  int _ownerIndex(String? id) => id == '2' ? 1 : 0;

  @override
  void paint(Canvas canvas, Size size) {
    final d = size.shortestSide;
    final cell = d / _n;
    const stroke = HairlineTokens.hairline;
    const half = stroke / 2;

    final gridPaint = Paint()
      ..color = line
      ..strokeWidth = stroke;
    for (var i = 0; i <= _n; i++) {
      final x = (d * i / _n).clamp(half, d - half);
      canvas.drawLine(Offset(x, 0), Offset(x, d), gridPaint);
      final y = (d * i / _n).clamp(half, d - half);
      canvas.drawLine(Offset(0, y), Offset(d, y), gridPaint);
    }

    final scale = AtomPainter.scaleFor(cell);
    final radius = AppDimensions.orbSizeSmall / 2 * scale;

    if (loop == null) {
      for (final cellState in _stillCells) {
        _drawCluster(
          canvas,
          origin: Offset(
            (cellState.col + 0.5) * cell,
            (cellState.row + 0.5) * cell,
          ),
          count: cellState.count,
          fillColor: _owner(cellState.owner),
          scale: scale,
          radius: radius,
        );
      }
      return;
    }

    final (beat, t) = script.at(loop!.value);
    for (final row in beat.grid) {
      for (final cellState in row) {
        if (cellState.atomCount == 0) continue;
        final count = math.min(cellState.atomCount, cellState.capacity);
        _drawCluster(
          canvas,
          origin: Offset(
            (cellState.x + 0.5) * cell,
            (cellState.y + 0.5) * cell,
          ),
          count: count,
          fillColor: _owner(_ownerIndex(cellState.ownerId)),
          scale: scale,
          radius: radius,
        );
      }
    }

    if (!beat.isFlight) return;
    final progress = Curves.easeInOut.transform(t);
    for (final flight in beat.flights) {
      final from = Offset(
        (flight.fromX + 0.5) * cell,
        (flight.fromY + 0.5) * cell,
      );
      final to = Offset((flight.toX + 0.5) * cell, (flight.toY + 0.5) * cell);
      final origin = Offset(
        lerpDouble(from.dx, to.dx, progress)!,
        lerpDouble(from.dy, to.dy, progress)!,
      );
      _drawCluster(
        canvas,
        origin: origin,
        count: 1,
        fillColor: _owner(flight.owner),
        scale: scale,
        radius: radius,
      );
    }
  }

  void _drawCluster(
    Canvas canvas, {
    required Offset origin,
    required int count,
    required Color fillColor,
    required double scale,
    required double radius,
  }) {
    final fill = Paint()..color = fillColor;
    final ring = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppDimensions.orbOutlineWidth;
    for (final offset in _cluster(count, scale)) {
      canvas
        ..drawCircle(origin + offset, radius, fill)
        ..drawCircle(origin + offset, radius, ring);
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
      old.second != second ||
      old.loop != loop ||
      old.script != script;
}
