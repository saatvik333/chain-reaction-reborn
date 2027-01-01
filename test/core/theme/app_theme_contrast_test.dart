import 'dart:math' as math;

import 'package:chain_reaction/core/design/palette.dart';
import 'package:chain_reaction/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 2.x thresholds.
const _graphicContrast = 3.0;

/// Smallest CIE76 colour difference between two players (a just noticeable
/// difference is about 2.3; 20 reads as clearly different colours).
const _minPlayerDistance = 20.0;

/// sRGB to CIE L*a*b* (D65).
List<double> _lab(Color color) {
  double linear(double c) =>
      c <= 0.04045 ? c / 12.92 : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  double pivot(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : 7.787 * t + 16 / 116;

  final r = linear(color.r);
  final g = linear(color.g);
  final b = linear(color.b);
  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = 0.2126 * r + 0.7152 * g + 0.0722 * b;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;
  return [
    116 * pivot(y) - 16,
    500 * (pivot(x) - pivot(y)),
    200 * (pivot(y) - pivot(z)),
  ];
}

double _distance(Color a, Color b) {
  final la = _lab(a);
  final lb = _lab(b);
  return math.sqrt(
    math.pow(la[0] - lb[0], 2) +
        math.pow(la[1] - lb[1], 2) +
        math.pow(la[2] - lb[2], 2),
  );
}

void main() {
  test('contrast matches the WCAG reference values', () {
    expect(contrast(Colors.black, Colors.white), closeTo(21, 0.001));
    expect(contrast(Colors.white, Colors.white), closeTo(1, 0.001));
    // #767676 on white is the classic 4.54:1 example.
    expect(
      contrast(const Color(0xFF767676), Colors.white),
      closeTo(4.54, 0.01),
    );
  });

  for (final theme in AppThemes.all) {
    for (final isDark in [true, false]) {
      final mode = isDark ? 'dark' : 'light';
      final bg = theme.bg(isDark: isDark);

      group('${theme.name} $mode', () {
        test('every player colour is visible on the background', () {
          final colors = theme.playerColors(isDark: isDark);
          for (var i = 0; i < colors.length; i++) {
            expect(
              contrast(colors[i], bg),
              greaterThanOrEqualTo(_graphicContrast),
              reason: 'player ${i + 1} on the background',
            );
          }
        });

        test('player colours stay clearly different from each other', () {
          final colors = theme.playerColors(isDark: isDark);
          for (var i = 0; i < colors.length; i++) {
            for (var j = i + 1; j < colors.length; j++) {
              expect(
                _distance(colors[i], colors[j]),
                greaterThanOrEqualTo(_minPlayerDistance),
                reason: 'player ${i + 1} vs player ${j + 1}',
              );
            }
          }
        });
      });
    }
  }
}
