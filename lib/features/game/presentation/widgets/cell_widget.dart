import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// Renders a single cell in the game grid. The grid draws the lines between
/// cells; a cell draws its ownership tint, its orbs and the keyboard
/// selection ring.
class CellWidget extends StatefulWidget {
  const CellWidget({
    required this.cell,
    required this.cellColor,
    required this.washColor,
    required this.focusColor,
    required this.outlineColor,
    required this.atomSize,
    required this.onTap,
    required this.animation,
    required this.semanticLabel,
    super.key,
    this.angleOffset = 0.0,
    this.isEnabled = true,
    this.isAtomRotationOn = true,
    this.isAtomVibrationOn = true,
    this.isAtomBreathingOn = true,
    this.isCellHighlightOn = true,
    this.isKeyboardSelected = false,
    this.seatLabel,
  });
  final Cell cell;
  final int? seatLabel;

  /// The owner's colour, or transparent for an empty cell.
  final Color cellColor;

  /// The hover and press wash, at low opacity.
  final Color washColor;

  /// Colour of the keyboard selection ring.
  final Color focusColor;

  /// Ring drawn around each orb.
  final Color outlineColor;

  /// Side of the square the orbs are drawn in.
  final double atomSize;
  final VoidCallback onTap;
  final Animation<double> animation;
  final double angleOffset;
  final String semanticLabel;

  /// Whether the current player may place an orb here now.
  final bool isEnabled;
  final bool isAtomRotationOn;
  final bool isAtomVibrationOn;
  final bool isAtomBreathingOn;
  final bool isCellHighlightOn;
  final bool isKeyboardSelected;

  static bool get _isTouchPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  State<CellWidget> createState() => _CellWidgetState();
}

class _CellWidgetState extends State<CellWidget> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cell = widget.cell;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final pressedWash = _pressed
        ? widget.washColor.withValues(alpha: AppDimensions.pressOpacity)
        : null;

    final content = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: AppDimensions.cellAnimationDurationMs),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color:
            pressedWash ??
            (widget.isCellHighlightOn && cell.ownerId != null
                ? widget.cellColor.withValues(
                    alpha: AppDimensions.cellHighlightOpacity,
                  )
                : Colors.transparent),
      ),
      foregroundDecoration: widget.isKeyboardSelected
          ? BoxDecoration(
              border: Border.all(
                color: widget.focusColor,
                width: HairlineTokens.focusW,
              ),
            )
          : null,
      child: Center(
        child: AtomWidget(
          color: widget.cellColor,
          outlineColor: widget.outlineColor,
          // An overloaded cell is about to explode; never draw more orbs than
          // it holds.
          count: math.min(cell.atomCount, cell.capacity),
          isUnstable: cell.atomCount > cell.capacity,
          isCritical: cell.atomCount == cell.capacity,
          isAtomRotationOn: widget.isAtomRotationOn,
          isAtomVibrationOn: widget.isAtomVibrationOn,
          isAtomBreathingOn: widget.isAtomBreathingOn,
          animation: widget.animation,
          angleOffset: widget.angleOffset,
          cellSize: widget.atomSize,
          seatLabel: widget.seatLabel,
        ),
      ),
    );

    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        enabled: widget.isEnabled,
        label: widget.semanticLabel,
        onTap: widget.isEnabled ? widget.onTap : null,
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: CellWidget._isTouchPlatform
              ? GestureDetector(
                  onTap: widget.isEnabled ? widget.onTap : null,
                  onTapDown: widget.isEnabled
                      ? (_) => setState(() => _pressed = true)
                      : null,
                  onTapUp: widget.isEnabled
                      ? (_) => setState(() => _pressed = false)
                      : null,
                  onTapCancel: widget.isEnabled
                      ? () => setState(() => _pressed = false)
                      : null,
                  behavior: HitTestBehavior.opaque,
                  child: content,
                )
              // The grid is one focus stop; cells never take focus.
              : InkWell(
                  onTap: widget.isEnabled ? widget.onTap : null,
                  canRequestFocus: false,
                  splashFactory: NoSplash.splashFactory,
                  hoverColor: widget.isEnabled
                      ? widget.washColor.withValues(
                          alpha: AppDimensions.cellHoverOpacity,
                        )
                      : Colors.transparent,
                  highlightColor: widget.isEnabled
                      ? widget.washColor.withValues(
                          alpha: AppDimensions.pressOpacity,
                        )
                      : Colors.transparent,
                  child: content,
                ),
        ),
      ),
    );
  }
}
