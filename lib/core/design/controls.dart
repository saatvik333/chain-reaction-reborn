import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/glyphs.dart';
import 'package:chain_reaction/core/design/palette.dart';
import 'package:chain_reaction/core/design/pressable.dart';
import 'package:chain_reaction/core/design/scope.dart';
import 'package:flutter/material.dart';

/// A circular glyph button in a 48 dp target; dim by default, line-coloured
/// when disabled.
class GlyphButton extends StatelessWidget {
  const GlyphButton({
    required this.glyph,
    required this.label,
    required this.onTap,
    this.color,
    this.size = 24,
    super.key,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback? onTap;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox.square(
      dimension: AppDimensions.minTapTarget,
      child: Pressable(
        shape: PressShape.circle,
        onTap: onTap,
        label: label,
        child: Center(
          child: GlyphIcon(
            glyph,
            color: onTap == null ? p.line : (color ?? p.dim),
            size: size,
          ),
        ),
      ),
    );
  }
}

/// The look of an on/off switch: an accent track when on, a dim outline when
/// off, the thumb gliding between. The row around it is the target.
class ToggleSwitch extends StatelessWidget {
  const ToggleSwitch({required this.value, super.key});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: value ? 1 : 0),
      duration: context.motion(AppDimensions.controlMotionMs),
      curve: const ApproachCurve(),
      builder: (context, t, _) => CustomPaint(
        size: const Size(
          AppDimensions.switchWidth,
          AppDimensions.switchHeight,
        ),
        painter: _SwitchPainter(t, p),
      ),
    );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(this.t, this.p);

  final double t;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height / 2;
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(r),
    );
    if (t > 0.001) {
      canvas.drawRRect(track, Paint()..color = p.accent.withValues(alpha: t));
    }
    if (t < 0.999) {
      canvas.drawRRect(
        track.deflate(AppDimensions.pressOutline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.pressOutline
          ..color = p.dim.withValues(alpha: 1 - t),
      );
    }
    const thumb = AppDimensions.switchThumb / 2;
    final travel = size.width - 2 * r;
    // Off, the thumb is smaller, like an orb before it is placed.
    canvas.drawCircle(
      Offset(r + t * travel, r),
      thumb * (0.72 + 0.28 * t),
      Paint()..color = mix(p.dim, p.onAccentText, t),
    );
  }

  @override
  bool shouldRepaint(_SwitchPainter old) => old.t != t || old.p != p;
}

/// A one-of-many mark: a dim ring, becoming an accent ring around an accent
/// dot when [selected].
class RadioMark extends StatelessWidget {
  const RadioMark({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1 : 0),
      duration: context.motion(AppDimensions.controlMotionMs),
      curve: const ApproachCurve(),
      builder: (context, t, _) => CustomPaint(
        size: const Size.square(24),
        painter: _RadioPainter(t, p),
      ),
    );
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter(this.t, this.p);

  final double t;
  final Palette p;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppDimensions.pressOutline
        ..color = mix(p.dim, p.accentStroke, t),
    );
    if (t > 0.001) {
      canvas.drawCircle(
        c,
        5 * (0.6 + 0.4 * t),
        Paint()..color = p.accentStroke.withValues(alpha: t),
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) => old.t != t || old.p != p;
}

/// A theme as the game shows it: its canvas as a disc holding three orbs in
/// its first player colours, the way a full cell looks on that board. Ringed
/// in accent when [selected]. When [locked] the orbs fade under a lock, so the
/// theme is still recognisable.
class ThemeSwatch extends StatelessWidget {
  const ThemeSwatch({
    required this.bg,
    required this.orbs,
    required this.ink,
    required this.selected,
    required this.label,
    required this.onTap,
    this.locked = false,
    super.key,
  });

  /// The theme's canvas.
  final Color bg;

  /// The theme's first three player colours.
  final List<Color> orbs;

  /// The theme's text colour (for the lock).
  final Color ink;
  final bool selected;
  final bool locked;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const size = AppDimensions.swatchSize;
    return SizedBox.square(
      dimension: math.max(size + 12, AppDimensions.minTapTarget),
      child: Pressable(
        shape: PressShape.circle,
        onTap: onTap,
        label: label,
        inGroup: true,
        checked: selected,
        child: Center(
          child: CustomPaint(
            size: const Size.square(size),
            painter: _SwatchPainter(
              bg: bg,
              orbs: locked
                  ? [for (final o in orbs) o.withValues(alpha: 0.35)]
                  : orbs,
              edge: p.line,
              ring: selected ? p.accentStroke : null,
            ),
            child: locked
                ? Center(child: GlyphIcon(Glyph.lock, color: ink, size: 20))
                : null,
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter({
    required this.bg,
    required this.orbs,
    required this.edge,
    this.ring,
  });

  final Color bg;
  final List<Color> orbs;
  final Color edge;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas
      ..drawCircle(c, r, Paint()..color = bg)
      ..drawCircle(
        c,
        r - AppDimensions.hairline / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.hairline
          ..color = edge,
      );

    // Three orbs on an equilateral triangle, as in a full centre cell.
    final orbR = r * 0.2;
    final spread = r * 0.36;
    for (final (i, color) in orbs.take(3).indexed) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 3;
      canvas.drawCircle(
        c + Offset(math.cos(angle), math.sin(angle)) * spread,
        orbR,
        Paint()..color = color,
      );
    }

    final ring = this.ring;
    if (ring != null) {
      canvas.drawCircle(
        c,
        r + AppDimensions.focusGap + AppDimensions.focusRingWidth / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.focusRingWidth
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.bg != bg ||
      !_same(old.orbs, orbs) ||
      old.edge != edge ||
      old.ring != ring;

  static bool _same(List<Color> a, List<Color> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
