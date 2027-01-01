import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records where filled orbs are drawn.
class _RecordingCanvas implements Canvas {
  final centers = <Offset>[];

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    if (paint.style == PaintingStyle.fill && paint.maskFilter == null) {
      centers.add(c);
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

List<Offset> orbCenters({required bool breathing, required double t}) {
  final canvas = _RecordingCanvas();
  AtomPainter(
    animation: AlwaysStoppedAnimation(t),
    color: Colors.red,
    outlineColor: Colors.white,
    count: 3,
    isUnstable: false,
    isCritical: false,
    isRotationOn: false,
    isVibrationOn: false,
    isBreathingOn: breathing,
    angleOffset: 0,
    cellSize: 60,
  ).paint(canvas, const Size.square(60));
  return canvas.centers;
}

void main() {
  test('orbs stay put over time with breathing off', () {
    expect(
      orbCenters(breathing: false, t: 0.1),
      orbCenters(breathing: false, t: 0),
    );
  });

  test('orbs move apart and back with breathing on', () {
    expect(
      orbCenters(breathing: true, t: 0.1),
      isNot(orbCenters(breathing: true, t: 0)),
    );
  });

  test('draws every orb with an outline', () {
    final strokes = <Color>[];
    AtomPainter(
      animation: const AlwaysStoppedAnimation(0),
      color: Colors.yellow,
      outlineColor: Colors.black,
      count: 2,
      isUnstable: false,
      isCritical: false,
      isRotationOn: false,
      isVibrationOn: false,
      isBreathingOn: false,
      angleOffset: 0,
      cellSize: 60,
    ).paint(_StrokeCanvas(strokes), const Size.square(60));

    expect(strokes, [Colors.black, Colors.black]);
  });
}

class _StrokeCanvas implements Canvas {
  _StrokeCanvas(this.strokes);
  final List<Color> strokes;

  @override
  void drawCircle(Offset c, double radius, Paint paint) {
    if (paint.style == PaintingStyle.stroke) strokes.add(paint.color);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
