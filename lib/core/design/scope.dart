import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/palette.dart';
import 'package:flutter/widgets.dart';

/// Activation feedback a control asks for.
enum UiFeedback {
  /// A light tick: buttons, segments, chevrons.
  tap,

  /// A switch turning on or off.
  toggle,
}

/// Provides the interface [Palette] and activation feedback to every design
/// component below it.
class PaletteScope extends InheritedWidget {
  const PaletteScope({
    required this.palette,
    required super.child,
    this.onFeedback,
    super.key,
  });

  final Palette palette;

  /// Called once per activation (haptics); `null` gives none.
  final void Function(UiFeedback)? onFeedback;

  static PaletteScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PaletteScope>();
    assert(scope != null, 'No PaletteScope above this widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(PaletteScope oldWidget) =>
      palette != oldWidget.palette || onFeedback != oldWidget.onFeedback;
}

extension PaletteContext on BuildContext {
  /// The palette of the nearest [PaletteScope].
  Palette get palette => PaletteScope.of(this).palette;

  /// Gives activation feedback, if the app provides it.
  void feedback(UiFeedback kind) =>
      PaletteScope.of(this).onFeedback?.call(kind);

  /// [ms] milliseconds, or zero when the system asks for no animations.
  Duration motion(int ms) => MediaQuery.disableAnimationsOf(this)
      ? Duration.zero
      : Duration(milliseconds: ms);
}

class _PaletteTween extends Tween<Palette> {
  _PaletteTween({super.end});

  @override
  Palette lerp(double t) => Palette.lerp(begin!, end!, t);
}

/// A [PaletteScope] whose palette cross-fades when it changes (theme or
/// light/dark), and is shown contrasted under the system's high-contrast
/// setting.
class AnimatedPaletteScope extends StatelessWidget {
  const AnimatedPaletteScope({
    required this.palette,
    required this.child,
    this.onFeedback,
    super.key,
  });

  final Palette palette;
  final void Function(UiFeedback)? onFeedback;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = MediaQuery.highContrastOf(context)
        ? palette.contrasted()
        : palette;
    return TweenAnimationBuilder<Palette>(
      tween: _PaletteTween(end: target),
      duration: context.motion(AppDimensions.themeMotionMs),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) =>
          PaletteScope(palette: value, onFeedback: onFeedback, child: child!),
      child: child,
    );
  }
}

/// A value approaching its target exponentially: quick at first, settling
/// without overshoot.
class ApproachCurve extends Curve {
  const ApproachCurve();

  static const double _k = 4;
  static final double _norm = 1 - math.exp(-_k);

  @override
  double transformInternal(double t) => (1 - math.exp(-_k * t)) / _norm;
}
