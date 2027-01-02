import 'dart:async';

import 'package:flutter/material.dart';

import 'glyphs.dart';
import 'hits.dart';
import 'motion.dart';
import 'palette.dart';
import 'pressable.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'tokens.dart';
import 'type.dart';

/// Centred title and a back chevron (`Kit.header`).
class HairlineHeader extends StatelessWidget {
  const HairlineHeader({
    required this.title,
    this.onBack,
    this.backLabel = 'Back',
    super.key,
  });

  final String title;
  final VoidCallback? onBack;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final titleSize = context.hairlineSp(HairlineTokens.title);
    return SizedBox(
      height: HairlineTokens.settingsListBelowInset,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HairlineTokens.touch + HairlineTokens.gap,
            ),
            child: Semantics(
              header: true,
              child: HairlineFitText(
                title,
                style: HairlineType.title.copyWith(
                  fontSize: titleSize,
                  color: p.fg,
                ),
              ),
            ),
          ),
          if (onBack != null)
            Positioned(
              left: HairlineTokens.gap,
              top: 0,
              bottom: 0,
              child: Center(
                child: SizedBox.square(
                  dimension: HairlineTokens.touch,
                  child: HairlinePressable(
                    shape: HairlineHitShape.circle,
                    onTap: onBack,
                    label: backLabel,
                    child: const Center(child: HairlineBackIcon()),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Canvas-first top bar (`Kit.topBar`): 56 dp tall inside the top safe inset,
/// leading/trailing 48×48 utility slots and optional [title] or [center] pill.
class HairlineTopBar extends StatelessWidget {
  const HairlineTopBar({
    this.leading,
    this.title,
    this.center,
    this.trailing,
    super.key,
  });

  final Widget? leading;
  final String? title;
  final Widget? center;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final titleSize = context.hairlineSp(HairlineTokens.title);
    return SizedBox(
      height: HairlineTokens.topBar,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (center != null || title != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HairlineTokens.touch + HairlineTokens.pad,
              ),
              child:
                  center ??
                  Semantics(
                    header: true,
                    child: HairlineFitText(
                      title!,
                      style: HairlineType.title.copyWith(
                        fontSize: titleSize,
                        color: p.fg,
                      ),
                    ),
                  ),
            ),
          if (leading != null)
            Positioned(
              left: HairlineTokens.gap,
              top: 0,
              bottom: 0,
              child: Center(child: leading!),
            ),
          if (trailing != null)
            Positioned(
              right: HairlineTokens.gap,
              top: 0,
              bottom: 0,
              child: Center(child: trailing!),
            ),
        ],
      ),
    );
  }
}

/// Circular 48×48 icon utility button for [HairlineTopBar].
class HairlineTopBarButton extends StatelessWidget {
  const HairlineTopBarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.state = HairlineUiState.idle,
    super.key,
  });

  final Widget icon;
  final String label;
  final VoidCallback? onTap;
  final HairlineUiState state;

  @override
  Widget build(BuildContext context) {
    final paint = HairlineStatePaint.of(state);
    final enabled = paint.enabled && onTap != null;
    final p = context.hairline;
    return HairlineState(
      state: state,
      child: SizedBox.square(
        dimension: HairlineTokens.touch,
        child: HairlinePressable(
          shape: HairlineHitShape.circle,
          label: label,
          onTap: enabled ? onTap : null,
          enabled: enabled,
          child: Center(
            child: IconTheme(
              data: IconThemeData(color: enabled ? p.dim : p.line),
              child: Opacity(opacity: enabled ? 1 : 0.45, child: icon),
            ),
          ),
        ),
      ),
    );
  }
}

/// Page action pill: the same full column width on Home, Settings, Pause,
/// Winner, and the error screen. Height, radius, padding, and inset highlight
/// come from [HairlinePill].
class HairlineActionPill extends StatelessWidget {
  const HairlineActionPill({
    required this.label,
    required this.onTap,
    this.filled = false,
    this.destructive = false,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool destructive;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return HairlinePill(
          label: label,
          filled: filled,
          destructive: destructive,
          maxWidth: constraints.maxWidth,
          focusNode: focusNode,
          onTap: onTap,
        );
      },
    );
  }
}

/// Pill button (`Kit.pill`). Filled is the one primary or destructive answer.
class HairlinePill extends StatelessWidget {
  const HairlinePill({
    required this.label,
    this.onTap,
    this.filled = false,
    this.destructive = false,
    this.height,
    this.maxWidth,
    this.focusNode,
    super.key,
  });

  final String label;
  final VoidCallback? onTap;
  final bool filled;
  final bool destructive;
  final double? height;
  final double? maxWidth;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final h = height ?? context.hairlineControlH;
    final size = context.hairlineSp(HairlineTokens.control);
    final style = HairlineType.control.copyWith(fontSize: size);
    final scaler = MediaQuery.textScalerOf(context);
    final tw = hairlineMeasure(label, style, scaler);
    var w = tw + HairlineTokens.pillHorizontalPad * 2;
    if (w < HairlineTokens.pillMinWidth) w = HairlineTokens.pillMinWidth;
    if (maxWidth != null) {
      w = maxWidth! < HairlineTokens.pillMinWidthFloor
          ? HairlineTokens.pillMinWidthFloor
          : maxWidth!;
    }

    final enabled = onTap != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        var width = w;
        if (constraints.maxWidth.isFinite && width > constraints.maxWidth) {
          width = constraints.maxWidth;
        }
        final touchH = h < HairlineTokens.touch ? HairlineTokens.touch : h;
        // A tight parent can stretch this pill past the drawn capsule. The
        // wash stays on that capsule, inset by the press gap.
        final laidOut = constraints.hasTightWidth
            ? constraints.maxWidth
            : width;
        final side = laidOut > width ? (laidOut - width) / 2 : 0.0;
        final child = SizedBox(
          width: width,
          height: touchH,
          child: Center(
            child: Container(
              width: width,
              height: h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: filled ? (enabled ? p.accent : p.line) : null,
                borderRadius: BorderRadius.circular(h / 2),
                border: filled
                    ? null
                    : Border.all(color: enabled ? p.controlBorder : p.line),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: HairlineTokens.pillHorizontalPad / 2,
              ),
              child: HairlineFitText(
                label,
                maxWidth: width > HairlineTokens.pillHorizontalPad * 2
                    ? width - HairlineTokens.pillHorizontalPad * 2
                    : width,
                style: style.copyWith(
                  color: filled
                      ? (enabled ? p.onAccentText : p.dim)
                      : (enabled ? (destructive ? p.dangerText : p.fg) : p.dim),
                ),
              ),
            ),
          ),
        );

        return HairlinePressable(
          onTap: onTap,
          label: label,
          focusNode: focusNode,
          shape: HairlineHitShape.pill,
          wash: filled ? p.onAccentText : (destructive ? p.dangerText : null),
          visualPadding: EdgeInsets.fromLTRB(
            side,
            (touchH - h) / 2,
            side,
            (touchH - h) / 2,
          ),
          child: child,
        );
      },
    );
  }
}

/// Hairline capsule; accent highlight slides to [selected] (`Kit.segmented`).
class HairlineSegmented extends StatelessWidget {
  const HairlineSegmented({
    required this.options,
    required this.selected,
    required this.onSelected,
    this.pos,
    super.key,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;
  final double? pos;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) {
      return SizedBox(
        height: context.hairlineControlH < HairlineTokens.touch
            ? HairlineTokens.touch
            : context.hairlineControlH,
      );
    }
    final p = context.hairline;
    final h = context.hairlineControlH;
    final t = pos ?? selected.toDouble();
    final touchH = h < HairlineTokens.touch ? HairlineTokens.touch : h;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (!w.isFinite || w <= 0) return SizedBox(height: touchH);
        final n = options.length;
        final scaler = MediaQuery.textScalerOf(context);
        final size = context.hairlineSp(HairlineTokens.control);
        final measureStyle = HairlineType.control.copyWith(fontSize: size);
        final room = (w / n - 12) / HairlineTokens.minSegmentFit;
        final stacked =
            HairlineScope.of(context).fullText &&
            options.any((o) => hairlineMeasure(o, measureStyle, scaler) > room);
        if (stacked) {
          final optionH = () {
            final raw =
                size * HairlineTokens.stackedOptionLine +
                HairlineTokens.stackedOptionExtra;
            return raw > HairlineTokens.touch ? raw : HairlineTokens.touch;
          }();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < n; i++)
                HairlinePressable(
                  shape: HairlineHitShape.area,
                  onTap: () => onSelected(i),
                  label: options[i],
                  role: HairlineRole.radio,
                  inGroup: true,
                  checked: i == selected,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: optionH),
                    child: Row(
                      children: [
                        Expanded(
                          child: HairlineFitText(
                            options[i],
                            align: TextAlign.left,
                            maxWidth: w - 40,
                            style: measureStyle.copyWith(color: p.fg),
                          ),
                        ),
                        HairlineRadio(t: i == selected ? 1 : 0),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        final sw = w / n;
        final animDuration = context.hairlineMotion(HairlineMotion.control);
        Widget buildTrack(double currentT) => SizedBox(
          height: touchH,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SegmentTrackPainter(
                    color: p.controlBorder,
                    height: h,
                  ),
                ),
              ),
              Positioned(
                left:
                    HairlineMotion.clamp(currentT, 0, n - 1) * sw +
                    HairlineTokens.segmentInset,
                width: sw - 2 * HairlineTokens.segmentInset,
                height: h - 2 * HairlineTokens.segmentInset,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.accent,
                    borderRadius: BorderRadius.circular(
                      h / 2 - HairlineTokens.segmentInset,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < n; i++)
                    SizedBox(
                      width: sw,
                      height: touchH,
                      child: HairlinePressable(
                        onTap: () => onSelected(i),
                        label: options[i],
                        role: HairlineRole.radio,
                        inGroup: true,
                        checked: i == selected,
                        shape: HairlineHitShape.pill,
                        wash: i == selected ? p.onAccentText : null,
                        washInset: HairlineTokens.segmentPressInset,
                        visualPadding: EdgeInsets.fromLTRB(
                          HairlineTokens.segmentInset,
                          (touchH - h) / 2 + HairlineTokens.segmentInset,
                          HairlineTokens.segmentInset,
                          (touchH - h) / 2 + HairlineTokens.segmentInset,
                        ),
                        child: Center(
                          child: HairlineFitText(
                            options[i],
                            maxWidth: sw > 12 ? sw - 12 : 0,
                            style: HairlineType.control.copyWith(
                              fontSize: size,
                              color: mix(
                                p.fg,
                                p.onAccentText,
                                HairlineMotion.clamp(
                                  1 - (currentT - i).abs(),
                                  0,
                                  1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
        if (pos != null) return buildTrack(pos!);
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(end: t),
          duration: animDuration,
          curve: Curves.easeOutCubic,
          builder: (_, value, _) => buildTrack(value),
        );
      },
    );
  }
}

class _SegmentTrackPainter extends CustomPainter {
  _SegmentTrackPainter({required this.color, required this.height});

  final Color color;
  final double height;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (size.height - height) / 2;
    final r = RRect.fromLTRBR(
      0,
      top,
      size.width,
      top + height,
      Radius.circular(height / 2),
    );
    canvas.drawRRect(
      r,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = HairlineTokens.hairline,
    );
  }

  @override
  bool shouldRepaint(_SegmentTrackPainter old) =>
      old.color != color || old.height != height;
}

/// Value in a hairline capsule with chevrons (`Kit.stepper`).
class HairlineStepper extends StatefulWidget {
  const HairlineStepper({
    required this.value,
    this.onDecrease,
    this.onIncrease,
    this.decreaseLabel,
    this.increaseLabel,
    this.expand = false,
    super.key,
  });

  final String value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;
  final String? decreaseLabel;
  final String? increaseLabel;

  /// When true, the capsule fills a finite max width so it can share an edge
  /// with the controls above and below it.
  final bool expand;

  @override
  State<HairlineStepper> createState() => _HairlineStepperState();
}

class _HairlineStepperState extends State<HairlineStepper> {
  Timer? _delay;
  Timer? _repeat;

  void _startRepeat(int dir) {
    _stopRepeat();
    final initial = dir < 0 ? widget.onDecrease : widget.onIncrease;
    if (initial == null) return;
    _delay = Timer(
      const Duration(milliseconds: HairlineTokens.stepperRepeatDelayMs),
      () {
        if (!mounted) return;
        _tickRepeat(dir);
        _repeat = Timer.periodic(
          const Duration(milliseconds: HairlineTokens.stepperRepeatMs),
          (_) => _tickRepeat(dir),
        );
      },
    );
  }

  void _tickRepeat(int dir) {
    if (!mounted) {
      _stopRepeat();
      return;
    }
    final action = dir < 0 ? widget.onDecrease : widget.onIncrease;
    if (action == null) {
      _stopRepeat();
      return;
    }
    context.hairlineHaptic();
    action();
  }

  void _stopRepeat() {
    _delay?.cancel();
    _repeat?.cancel();
    _delay = null;
    _repeat = null;
  }

  @override
  void dispose() {
    _stopRepeat();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final h = context.hairlineControlH;
    final size = context.hairlineSp(HairlineTokens.control);
    final style = HairlineType.control.copyWith(fontSize: size, color: p.fg);
    final scaler = MediaQuery.textScalerOf(context);
    final tw = hairlineMeasure(widget.value, style, scaler);
    final end =
        22 +
        h / 2 -
        3 +
        HairlineTokens.focusGap +
        HairlineTokens.focusW / 2 +
        4;
    var w = tw + 2 * end;
    if (w < 152) w = 152;

    Widget chevron({
      required int dir,
      required VoidCallback? onTap,
      required String label,
      required double slotW,
    }) {
      final touchH = h < HairlineTokens.touch ? HairlineTokens.touch : h;
      // The capsule end is a circle of diameter [h], centred h/2 in from the
      // stepper edge. The 48 dp hit box is wider, so the wash and the chevron
      // sit on that end circle rather than in the middle of the hit box.
      final endInset = touchH - h;
      final sideInset = (touchH - h) / 2;
      return SizedBox(
        width: slotW,
        height: touchH,
        child: Align(
          alignment: dir < 0 ? Alignment.centerLeft : Alignment.centerRight,
          child: Listener(
            onPointerDown: (_) => _startRepeat(dir),
            onPointerUp: (_) => _stopRepeat(),
            onPointerCancel: (_) => _stopRepeat(),
            child: HairlinePressable(
              shape: HairlineHitShape.circle,
              onTap: onTap,
              label: label,
              visualPadding: EdgeInsets.only(
                left: dir < 0 ? 0 : endInset,
                right: dir < 0 ? endInset : 0,
                top: sideInset,
                bottom: sideInset,
              ),
              child: SizedBox.square(
                dimension: touchH,
                child: Align(
                  alignment: dir < 0
                      ? Alignment.centerLeft
                      : Alignment.centerRight,
                  child: SizedBox.square(
                    dimension: h,
                    child: Center(
                      child: HairlineChevron(
                        dir: dir,
                        size: HairlineTokens.stepperChevron,
                        stroke: HairlineTokens.stepperChevronStroke,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final touchH = h < HairlineTokens.touch ? HairlineTokens.touch : h;
        if (maxW.isFinite && maxW <= 0) return SizedBox(height: touchH);
        if (widget.expand && maxW.isFinite && maxW > w) w = maxW;
        if (maxW.isFinite && w > maxW) w = maxW;
        final valueMax = w > 2 * end ? w - 2 * end : 0.0;
        return SizedBox(
          width: w,
          height: touchH,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _SegmentTrackPainter(
                    color: p.controlBorder,
                    height: h,
                  ),
                ),
              ),
              HairlineFitText(widget.value, maxWidth: valueMax, style: style),
              Row(
                children: [
                  chevron(
                    dir: -1,
                    onTap: widget.onDecrease,
                    label: widget.decreaseLabel ?? '${widget.value}. Decrease',
                    slotW: w / 2,
                  ),
                  chevron(
                    dir: 1,
                    onTap: widget.onIncrease,
                    label: widget.increaseLabel ?? '${widget.value}. Increase',
                    slotW: w / 2,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// On/off switch 48 × 28 (`Kit.toggle`). The row around it is the target.
class HairlineToggle extends StatelessWidget {
  const HairlineToggle({required this.t, super.key});

  /// 1 is on.
  final double t;

  @override
  Widget build(BuildContext context) {
    final palette = context.hairline;
    final duration = context.hairlineMotion(HairlineMotion.control);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: t),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => CustomPaint(
        size: const Size(HairlineTokens.switchW, HairlineTokens.switchH),
        painter: _TogglePainter(t: value, palette: palette),
      ),
    );
  }
}

class _TogglePainter extends CustomPainter {
  _TogglePainter({required this.t, required this.palette});

  final double t;
  final HairlinePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rr = size.height / 2;
    final track = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(rr),
    );
    if (t > 0.001) {
      canvas.drawRRect(
        track,
        Paint()..color = palette.accent.withValues(alpha: t),
      );
    }
    if (t < 0.999) {
      canvas.drawRRect(
        track.deflate(HairlineTokens.pressOutline / 2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = HairlineTokens.pressOutline
          ..color = palette.dim.withValues(alpha: 1 - t),
      );
    }
    canvas.drawCircle(
      Offset(rr + t * (size.width - size.height), rr),
      rr - 5,
      Paint()..color = mix(palette.dim, palette.onAccent, t),
    );
  }

  @override
  bool shouldRepaint(_TogglePainter old) =>
      old.t != t || old.palette != palette;
}

/// Stacked-choice radio (`Kit.radio`).
class HairlineRadio extends StatelessWidget {
  const HairlineRadio({required this.t, super.key});

  final double t;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(24),
      painter: _RadioPainter(t: t, palette: context.hairline),
    );
  }
}

class _RadioPainter extends CustomPainter {
  _RadioPainter({required this.t, required this.palette});

  final double t;
  final HairlinePalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const rr = HairlineTokens.radioRadius;
    canvas.drawCircle(
      c,
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = HairlineTokens.radioStroke
        ..color = mix(palette.dim, palette.accentStroke, t),
    );
    if (t > 0.001) {
      canvas.drawCircle(
        c,
        rr * 0.5 * (0.6 + 0.4 * t),
        Paint()..color = palette.accentStroke.withValues(alpha: t),
      );
    }
  }

  @override
  bool shouldRepaint(_RadioPainter old) => old.t != t || old.palette != palette;
}

/// Theme swatch: bg disc, hairline edge, accent centre (`Kit.swatch`).
///
/// The swatch is always a choice. There is no locked, owned, or purchase
/// parameter; a tap selects [theme].
class HairlineSwatch extends StatelessWidget {
  const HairlineSwatch({
    required this.theme,
    required this.selected,
    this.onTap,
    this.radius = HairlineTokens.swatchMax / 2,
    this.label,
    super.key,
  });

  final HairlinePalette theme;
  final bool selected;
  final VoidCallback? onTap;
  final double radius;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final d = radius * 2;
    // Ring sits 3.5 dp outside the disc with a 2 dp stroke.
    const ringOutset = 4.5;
    final paint = d + ringOutset * 2;
    final hit = paint < HairlineTokens.touch ? HairlineTokens.touch : paint;
    return SizedBox.square(
      dimension: hit,
      child: HairlinePressable(
        shape: HairlineHitShape.circle,
        onTap: onTap,
        label: label ?? 'Theme ${theme.name}',
        role: HairlineRole.radio,
        inGroup: true,
        checked: selected,
        visualPadding: EdgeInsets.all((hit - d) / 2),
        child: Center(
          child: CustomPaint(
            size: Size.square(paint),
            painter: _SwatchPainter(
              theme: theme,
              disc: d,
              edge: p.controlBorder,
              ring: selected ? p.accentStroke : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter({
    required this.theme,
    required this.disc,
    required this.edge,
    this.ring,
  });

  final HairlinePalette theme;
  final double disc;
  final Color edge;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = disc / 2;
    canvas.drawCircle(c, r, Paint()..color = theme.bg);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = HairlineTokens.hairline
        ..color = edge,
    );
    canvas.drawCircle(c, r * 0.42, Paint()..color = theme.accent);
    final ring = this.ring;
    if (ring != null) {
      canvas.drawCircle(
        c,
        r + 3.5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.theme != theme ||
      old.disc != disc ||
      old.edge != edge ||
      old.ring != ring;
}

/// Instrument value in Rubik Light.
class HairlineValue extends StatelessWidget {
  const HairlineValue(this.text, {this.size = 64, this.color, super.key});

  final String text;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scaled = context.hairlineSp(size);
    return HairlineFitText(
      text,
      style: HairlineType.value(scaled)
          .copyWith(color: color ?? context.hairline.fg),
    );
  }
}

/// Caption above a value (`HairlineTokens.CAPTION`, 12 sp), never under
/// 10 sp on screen when an instrument is scaled.
class HairlineCaption extends StatelessWidget {
  const HairlineCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final size = context.hairlineSp(HairlineTokens.CAPTION);
    final floor = HairlineTokens.captionFloor;
    return HairlineFitText(
      text,
      style: HairlineType.caption.copyWith(
        fontSize: size < floor ? floor : size,
        color: context.hairline.dim,
      ),
    );
  }
}
