import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/scope.dart';
import 'package:flutter/material.dart';

/// The shape a [Pressable] shows its press wash and focus ring in.
enum PressShape {
  /// A circle inscribed in the target.
  circle,

  /// A stadium filling the target.
  pill,

  /// A target without a shape of its own (a row): a rounded box, the focus
  /// ring just inside it.
  box,
}

/// Something you press: a foreground wash while held, an accent focus ring
/// outside its shape under keyboard focus, one activation feedback, and one
/// accessibility node named [label]. Acts on release inside the target, or
/// on Enter and Space. Disabled (and unfocusable) when [onTap] is null.
class Pressable extends StatefulWidget {
  const Pressable({
    required this.child,
    required this.onTap,
    this.label,
    this.hint,
    this.shape = PressShape.pill,
    this.feedback = UiFeedback.tap,
    this.toggled,
    this.checked,
    this.inGroup = false,
    this.isButton = true,
    this.isLink = false,
    this.focusNode,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// The accessible name; `null` keeps the child's own semantics.
  final String? label;
  final String? hint;
  final PressShape shape;
  final UiFeedback feedback;

  /// For a switch: whether it is on.
  final bool? toggled;

  /// For one option of a choice: whether it is chosen.
  final bool? checked;

  /// One option of a single choice (announced as a radio).
  final bool inGroup;
  final bool isButton;
  final bool isLink;
  final FocusNode? focusNode;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;
  bool _focused = false;

  void _activate() {
    final onTap = widget.onTap;
    if (onTap == null) return;
    context.feedback(widget.feedback);
    onTap();
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = widget.onTap != null;
    final label = widget.label;

    return Semantics(
      container: true,
      button: widget.isButton && widget.toggled == null && !widget.inGroup,
      link: widget.isLink,
      enabled: enabled,
      toggled: widget.toggled,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inGroup,
      label: label,
      hint: widget.hint,
      onTap: enabled ? _activate : null,
      excludeSemantics: label != null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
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
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          onTap: enabled ? _activate : null,
          child: CustomPaint(
            foregroundPainter: _PressPainter(
              shape: widget.shape,
              wash: _pressed
                  ? p.fg.withValues(alpha: AppDimensions.pressOpacity)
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

class _PressPainter extends CustomPainter {
  _PressPainter({required this.shape, this.wash, this.ring});

  final PressShape shape;
  final Color? wash;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = switch (shape) {
      PressShape.circle => RRect.fromRectAndRadius(
        Rect.fromCircle(center: rect.center, radius: size.shortestSide / 2),
        Radius.circular(size.shortestSide / 2),
      ),
      PressShape.pill => RRect.fromRectAndRadius(
        rect,
        Radius.circular(size.height / 2),
      ),
      PressShape.box => RRect.fromRectAndRadius(
        rect,
        const Radius.circular(AppDimensions.radiusS),
      ),
    };

    final wash = this.wash;
    if (wash != null) canvas.drawRRect(rrect, Paint()..color = wash);

    final ring = this.ring;
    if (ring != null) {
      const w = AppDimensions.focusRingWidth;
      final offset = shape == PressShape.box
          ? -w / 2
          : AppDimensions.focusGap + w / 2;
      canvas.drawRRect(
        rrect.inflate(offset),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = w,
      );
    }
  }

  @override
  bool shouldRepaint(_PressPainter old) =>
      old.shape != shape || old.wash != wash || old.ring != ring;
}
