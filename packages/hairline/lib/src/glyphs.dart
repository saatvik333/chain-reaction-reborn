import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'scope.dart';
import 'tokens.dart';

/// Open chevron pointing left ([dir] -1) or right (+1), matching `Kit.chevron`.
class HairlineChevron extends StatelessWidget {
  const HairlineChevron({
    this.dir = -1,
    this.size = HairlineTokens.headerChevron,
    this.stroke = HairlineTokens.headerStroke,
    this.color,
    super.key,
  });

  final int dir;
  final double size;
  final double stroke;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 2),
      painter: _ChevronPainter(
        dir: dir,
        size: size,
        stroke: stroke,
        color: color ?? context.hairline.fg,
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter({
    required this.dir,
    required this.size,
    required this.stroke,
    required this.color,
  });

  final int dir;
  final double size;
  final double stroke;
  final Color color;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final x = canvasSize.width / 2;
    final y = canvasSize.height / 2;
    final tip = x + dir * size * 0.5;
    final back = x - dir * size * 0.5;
    final path = Path()
      ..moveTo(back, y - size)
      ..lineTo(tip, y)
      ..lineTo(back, y + size);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.dir != dir ||
      old.size != size ||
      old.stroke != stroke ||
      old.color != color;
}

/// Settings glyph (two sliders), matching `Kit.settingsIcon`.
class HairlineSettingsIcon extends StatelessWidget {
  const HairlineSettingsIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final themed = IconTheme.of(context).color;
    return CustomPaint(
      size: const Size(24, 24),
      painter: _SettingsIconPainter(
        color: color ?? themed ?? p.dim,
        hole: p.bg,
      ),
    );
  }
}

class _SettingsIconPainter extends CustomPainter {
  _SettingsIconPainter({required this.color, required this.hole});

  final Color color;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = HairlineTokens.iconStroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      c + const Offset(-10, -4.5),
      c + const Offset(10, -4.5),
      stroke,
    );
    canvas.drawLine(
      c + const Offset(-10, 4.5),
      c + const Offset(10, 4.5),
      stroke,
    );
    final fill = Paint()..color = hole;
    canvas.drawCircle(c + const Offset(-3.5, -4.5), 3, fill);
    canvas.drawCircle(c + const Offset(4, 4.5), 3, fill);
    canvas.drawCircle(c + const Offset(-3.5, -4.5), 3, stroke);
    canvas.drawCircle(c + const Offset(4, 4.5), 3, stroke);
  }

  @override
  bool shouldRepaint(_SettingsIconPainter old) =>
      old.color != color || old.hole != hole;
}

/// Info glyph: a hairline circle with a stem and dot, same 24 dp as the bar.
class HairlineInfoIcon extends StatelessWidget {
  const HairlineInfoIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final themed = IconTheme.of(context).color;
    return CustomPaint(
      size: const Size(24, 24),
      painter: _InfoIconPainter(color: color ?? themed ?? p.dim),
    );
  }
}

class _InfoIconPainter extends CustomPainter {
  _InfoIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = HairlineTokens.iconStroke
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero);
    canvas.drawCircle(c, 9, stroke);
    canvas.drawLine(
      c + const Offset(0, -1.5),
      c + const Offset(0, 4.5),
      stroke,
    );
    canvas.drawCircle(
      c + const Offset(0, -5),
      1.1,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_InfoIconPainter old) => old.color != color;
}

/// Pause glyph: two hairline bars, same stroke as the other bar icons.
class HairlinePauseIcon extends StatelessWidget {
  const HairlinePauseIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final themed = IconTheme.of(context).color;
    return CustomPaint(
      size: const Size(24, 24),
      painter: _PauseIconPainter(color: color ?? themed ?? p.dim),
    );
  }
}

class _PauseIconPainter extends CustomPainter {
  _PauseIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = HairlineTokens.iconStroke
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero);
    canvas.drawLine(c + const Offset(-4, -7), c + const Offset(-4, 7), stroke);
    canvas.drawLine(c + const Offset(4, -7), c + const Offset(4, 7), stroke);
  }

  @override
  bool shouldRepaint(_PauseIconPainter old) => old.color != color;
}

/// Undo glyph: a 1.5 dp arc with a chevron head, same stroke as the bar icons.
class HairlineUndoIcon extends StatelessWidget {
  const HairlineUndoIcon({this.color, super.key});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final themed = IconTheme.of(context).color;
    return CustomPaint(
      size: const Size(24, 24),
      painter: _UndoIconPainter(color: color ?? themed ?? p.dim),
    );
  }
}

class _UndoIconPainter extends CustomPainter {
  _UndoIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24;
    final c = size.center(Offset.zero);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = HairlineTokens.iconStroke * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Offset p(double x, double y) => c + Offset(x * s, y * s);

    // Same undo arc and chevron head as the previous Hairline glyph, on a
    // 24 dp grid, with the kit's 1.5 dp stroke.
    canvas.drawArc(
      Rect.fromCircle(center: p(1, 1.5), radius: 6.5 * s),
      math.pi * 1.05,
      math.pi * 1.35,
      false,
      stroke,
    );
    final head = Path()
      ..moveTo(p(-8, -4.5).dx, p(-8, -4.5).dy)
      ..lineTo(p(-5.5, 0).dx, p(-5.5, 0).dy)
      ..lineTo(p(-1, -2).dx, p(-1, -2).dy);
    canvas.drawPath(head, stroke);
  }

  @override
  bool shouldRepaint(_UndoIconPainter old) => old.color != color;
}

/// While [on], a 16 dp accent disc behind the glyph (`Kit.iconDisc`).
class HairlineIconDisc extends StatelessWidget {
  const HairlineIconDisc({
    required this.on,
    required this.child,
    super.key,
  });

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    return SizedBox.square(
      dimension: HairlineTokens.touch,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (on)
            Container(
              width: HairlineTokens.iconDisc * 2,
              height: HairlineTokens.iconDisc * 2,
              decoration: BoxDecoration(
                color: p.accent,
                shape: BoxShape.circle,
              ),
            ),
          IconTheme(
            data: IconThemeData(color: on ? p.onAccentText : p.dim),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// 1 dp rule in `line` (`Kit.rule`).
class HairlineRule extends StatelessWidget {
  const HairlineRule({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: HairlineTokens.hairline,
      width: double.infinity,
      child: ColoredBox(color: context.hairline.line),
    );
  }
}

/// 2 dp scroll thumb in `line` (`Kit.scrollThumb`).
class HairlineScrollThumb extends StatelessWidget {
  const HairlineScrollThumb({
    required this.viewExtent,
    required this.contentExtent,
    required this.scroll,
    required this.maxScroll,
    super.key,
  });

  final double viewExtent;
  final double contentExtent;
  final double scroll;
  final double maxScroll;

  @override
  Widget build(BuildContext context) {
    if (maxScroll <= 0) return const SizedBox.shrink();
    return CustomPaint(
      painter: _ThumbPainter(
        color: context.hairline.line,
        viewExtent: viewExtent,
        contentExtent: contentExtent,
        scroll: scroll,
        maxScroll: maxScroll,
      ),
    );
  }
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter({
    required this.color,
    required this.viewExtent,
    required this.contentExtent,
    required this.scroll,
    required this.maxScroll,
  });

  final Color color;
  final double viewExtent;
  final double contentExtent;
  final double scroll;
  final double maxScroll;

  @override
  void paint(Canvas canvas, Size size) {
    final trackH = viewExtent - 32;
    final thumbH = (trackH * viewExtent / contentExtent).clamp(
      HairlineTokens.scrollThumbMin,
      trackH,
    );
    final ty = 16 + (trackH - thumbH) * (scroll / maxScroll);
    canvas.drawLine(
      Offset(size.width / 2, ty),
      Offset(size.width / 2, ty + thumbH),
      Paint()
        ..color = color
        ..strokeWidth = HairlineTokens.scrollThumb
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ThumbPainter old) =>
      old.color != color ||
      old.viewExtent != viewExtent ||
      old.contentExtent != contentExtent ||
      old.scroll != scroll ||
      old.maxScroll != maxScroll;
}
