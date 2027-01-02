import 'package:flutter/material.dart';

import 'hits.dart';
import 'scope.dart';
import 'tokens.dart';

/// Press wash and keyboard focus ring matching `Kit.feedback`.
class HairlinePressable extends StatefulWidget {
  const HairlinePressable({
    required this.child,
    required this.onTap,
    this.label,
    this.shape = HairlineHitShape.pill,
    this.role = HairlineRole.button,
    this.checked,
    this.toggled,
    this.inGroup = false,
    this.focusNode,
    this.enabled = true,
    this.visualPadding = EdgeInsets.zero,
    this.wash,
    this.washInset = HairlineTokens.pressInset,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final HairlineHitShape shape;
  final HairlineRole role;
  final bool? checked;
  final bool? toggled;
  final bool inGroup;
  final FocusNode? focusNode;
  final bool enabled;

  /// Insets the wash and focus ring onto the drawn control when the hit
  /// target is larger than the control.
  final EdgeInsets visualPadding;

  /// Override for the tap wash. Filled accent controls pass [onAccentText]
  /// so the highlight stays visible on the black pill.
  final Color? wash;

  /// Gap between the drawn control and the tap wash. Circles keep
  /// [HairlineTokens.pressInset]; pill toggles pass a smaller inset.
  final double washInset;

  @override
  State<HairlinePressable> createState() => _HairlinePressableState();
}

class _HairlinePressableState extends State<HairlinePressable> {
  bool _pressed = false;
  bool _focused = false;

  void _activate() {
    final onTap = widget.onTap;
    if (onTap == null || !widget.enabled) return;
    context.hairlineHaptic();
    onTap();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    final enabled = widget.enabled && widget.onTap != null;
    final isText = widget.role == HairlineRole.text;

    return Semantics(
      container: true,
      button: widget.role == HairlineRole.button,
      toggled: widget.toggled,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inGroup,
      enabled: enabled,
      label: widget.label,
      onTap: enabled && !isText ? _activate : null,
      excludeSemantics: widget.label != null,
      child: FocusableActionDetector(
        enabled: enabled && !isText,
        focusNode: widget.focusNode,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: enabled && !isText ? _activate : null,
          child: CustomPaint(
            foregroundPainter: _FeedbackPainter(
              shape: widget.shape,
              visualPadding: widget.visualPadding,
              washInset: widget.washInset,
              wash: _pressed
                  ? (widget.wash ?? p.fg).withValues(
                      alpha: widget.wash == null
                          ? HairlineTokens.pressWash
                          : HairlineTokens.pressWashOnAccent,
                    )
                  : null,
              ring: _focused ? p.accentStroke : null,
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class _FeedbackPainter extends CustomPainter {
  _FeedbackPainter({
    required this.shape,
    required this.visualPadding,
    required this.washInset,
    this.wash,
    this.ring,
  });

  final HairlineHitShape shape;
  final EdgeInsets visualPadding;
  final double washInset;
  final Color? wash;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = visualPadding.deflateRect(Offset.zero & size);
    final washRect = rect.deflate(washInset);
    final rrect = switch (shape) {
      HairlineHitShape.circle => RRect.fromRectAndRadius(
        Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2),
        Radius.circular(rect.shortestSide / 2),
      ),
      HairlineHitShape.pill => RRect.fromRectAndRadius(
        rect,
        Radius.circular(rect.height / 2),
      ),
      HairlineHitShape.area => RRect.fromRectAndRadius(
        rect.deflate(HairlineTokens.focusGap),
        const Radius.circular(10),
      ),
    };

    final wash = this.wash;
    if (wash != null && washRect.width > 0 && washRect.height > 0) {
      final washShape = switch (shape) {
        HairlineHitShape.circle => RRect.fromRectAndRadius(
          Rect.fromCircle(
            center: washRect.center,
            radius: washRect.shortestSide / 2,
          ),
          Radius.circular(washRect.shortestSide / 2),
        ),
        HairlineHitShape.pill => RRect.fromRectAndRadius(
          washRect,
          Radius.circular(washRect.height / 2),
        ),
        HairlineHitShape.area => RRect.fromRectAndRadius(
          washRect,
          const Radius.circular(10),
        ),
      };
      canvas.drawRRect(washShape, Paint()..color = wash);
    }

    final ring = this.ring;
    if (ring != null) {
      const w = HairlineTokens.focusW;
      final inflated = shape == HairlineHitShape.area
          ? rrect
          : rrect.inflate(HairlineTokens.focusGap + w / 2);
      canvas.drawRRect(
        inflated,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
  }

  @override
  bool shouldRepaint(_FeedbackPainter old) =>
      old.shape != shape ||
      old.visualPadding != visualPadding ||
      old.washInset != washInset ||
      old.wash != wash ||
      old.ring != ring;
}
