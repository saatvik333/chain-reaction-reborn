import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:flutter/material.dart';

enum PillButtonType {
  /// Filled with the accent: the one primary (or destructive) answer on a
  /// screen.
  primary,

  /// Outlined: every other action.
  secondary,
}

/// A stadium-shaped button. Filled ([PillButtonType.primary]) for the single
/// main or destructive answer of a screen, outlined otherwise. Grows with the
/// text scale, so labels wrap instead of clipping. Disabled when [onTap] is
/// null.
///
/// Full width by default; [compact] makes it fit its label (at least
/// [minCompactWidth]) and [AppDimensions.controlHeight] tall, for use beside
/// text in a row.
class PillButton extends StatelessWidget {
  const PillButton({
    required this.text,
    super.key,
    this.onTap,
    this.width,
    this.height = AppDimensions.pillButtonHeight,
    this.type = PillButtonType.secondary,
    this.compact = false,
    this.focusNode,
  }) : assert(
         height >= AppDimensions.minTapTarget,
         'Tap targets must be at least ${AppDimensions.minTapTarget}dp tall',
       );

  final String text;
  final VoidCallback? onTap;
  final double? width;

  /// Minimum height; the button grows beyond it when the label wraps.
  final double height;
  final PillButtonType type;
  final bool compact;
  final FocusNode? focusNode;

  static const double minCompactWidth = 104;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onTap != null;
    final filled = type == PillButtonType.primary;

    final Color textColor;
    final ShapeDecoration decoration;
    if (filled) {
      textColor = enabled ? p.onAccentText : p.dim;
      decoration = ShapeDecoration(
        shape: const StadiumBorder(),
        color: enabled ? p.accent : p.line,
      );
    } else {
      textColor = enabled ? p.fg : p.dim;
      decoration = ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(
            color: enabled ? p.dim.withValues(alpha: 0.6) : p.line,
            width: AppDimensions.pressOutline,
          ),
        ),
      );
    }

    final label = Text(
      text,
      textAlign: TextAlign.center,
      style: AppType.control.copyWith(color: textColor),
    );

    final pill = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: compact ? AppDimensions.controlHeight : height,
        minWidth: compact ? minCompactWidth : 0,
      ),
      child: DecoratedBox(
        decoration: decoration,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingS,
          ),
          child: Center(
            widthFactor: compact ? 1 : null,
            heightFactor: 1,
            child: label,
          ),
        ),
      ),
    );

    return SizedBox(
      width: compact ? width : (width ?? double.infinity),
      child: Pressable(
        onTap: onTap,
        label: text,
        focusNode: focusNode,
        child: pill,
      ),
    );
  }
}
