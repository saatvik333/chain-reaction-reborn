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
class CellWidget extends StatelessWidget {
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
  });
  final Cell cell;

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
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final content = AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: AppDimensions.cellAnimationDurationMs),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isCellHighlightOn && cell.ownerId != null
            ? cellColor.withValues(alpha: AppDimensions.cellHighlightOpacity)
            : Colors.transparent,
      ),
      foregroundDecoration: isKeyboardSelected
          ? BoxDecoration(
              border: Border.all(
                color: focusColor,
                width: HairlineTokens.focusW,
              ),
              borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            )
          : null,
      child: Center(
        child: AtomWidget(
          color: cellColor,
          outlineColor: outlineColor,
          // An overloaded cell is about to explode; never draw more orbs than
          // it holds.
          count: math.min(cell.atomCount, cell.capacity),
          isUnstable: cell.atomCount > cell.capacity,
          isCritical: cell.atomCount == cell.capacity,
          isAtomRotationOn: isAtomRotationOn,
          isAtomVibrationOn: isAtomVibrationOn,
          isAtomBreathingOn: isAtomBreathingOn,
          animation: animation,
          angleOffset: angleOffset,
          cellSize: atomSize,
        ),
      ),
    );

    return Expanded(
      child: Semantics(
        container: true,
        button: true,
        enabled: isEnabled,
        label: semanticLabel,
        onTap: isEnabled ? onTap : null,
        excludeSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: _isTouchPlatform
              ? GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: content,
                )
              // The grid is one focus stop; cells never take focus.
              : InkWell(
                  onTap: onTap,
                  canRequestFocus: false,
                  splashFactory: NoSplash.splashFactory,
                  hoverColor: washColor.withValues(
                    alpha: AppDimensions.cellHoverOpacity,
                  ),
                  highlightColor: washColor.withValues(
                    alpha: AppDimensions.pressOpacity,
                  ),
                  child: content,
                ),
        ),
      ),
    );
  }
}
