import 'package:flutter/widgets.dart';

import 'motion.dart';
import 'palette.dart';
import 'tokens.dart';

/// Provides the current [HairlinePalette], motion scale and text-scale mode.
class HairlineScope extends InheritedWidget {
  const HairlineScope({
    required this.palette,
    required super.child,
    this.motion = 1,
    this.fullText = false,
    this.textScaler,
    this.onHaptic,
    super.key,
  });

  final HairlinePalette palette;

  /// System animation scale: 1 normal, 0 when animations are off.
  final double motion;

  /// When true, type follows the system font scale fully (scrolling pages).
  /// When false, scale is capped at [HairlineTokens.maxFontScale].
  final bool fullText;

  /// Scale already chosen for this page. Null means read [MediaQuery].
  ///
  /// The page surface stores the scale here and turns MediaQuery scaling
  /// off, so a size from [HairlineContext.hairlineSp] is applied once.
  final TextScaler? textScaler;

  final VoidCallback? onHaptic;

  static HairlineScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HairlineScope>();
    assert(scope != null, 'No HairlineScope above this widget');
    return scope!;
  }

  static HairlineScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<HairlineScope>();
  }

  @override
  bool updateShouldNotify(HairlineScope oldWidget) =>
      palette != oldWidget.palette ||
      motion != oldWidget.motion ||
      fullText != oldWidget.fullText ||
      textScaler != oldWidget.textScaler ||
      onHaptic != oldWidget.onHaptic;
}

extension HairlineContext on BuildContext {
  HairlinePalette get hairline => HairlineScope.of(this).palette;

  /// The text scale this page uses, after the instrument-page cap.
  TextScaler get hairlineTextScaler {
    final scope = HairlineScope.of(this);
    final scaler = scope.textScaler ?? MediaQuery.textScalerOf(this);
    if (scope.fullText) return scaler;
    return scaler.clamp(maxScaleFactor: HairlineTokens.maxFontScale);
  }

  /// Font scale applied to [size] sp for the current page kind.
  double hairlineSp(double size) => hairlineTextScaler.scale(size);

  /// Control height in a list: 40, or more when large text needs it.
  double get hairlineControlH {
    final h = hairlineSp(HairlineTokens.control) + 24;
    return h > HairlineTokens.controlH ? h : HairlineTokens.controlH;
  }

  Duration hairlineMotion(double tauSeconds) {
    final scale = HairlineScope.of(this).motion;
    if (scale <= 0 || MediaQuery.disableAnimationsOf(this)) {
      return Duration.zero;
    }
    return Duration(
      milliseconds: (HairlineMotion.settleMs(tauSeconds) * scale).round(),
    );
  }

  void hairlineHaptic() => HairlineScope.of(this).onHaptic?.call();
}

/// Cross-fades every palette token when [palette] changes.
class HairlineAnimatedScope extends StatelessWidget {
  const HairlineAnimatedScope({
    required this.palette,
    required this.child,
    this.motion = 1,
    this.highContrast = false,
    this.onHaptic,
    super.key,
  });

  final HairlinePalette palette;
  final double motion;
  final bool highContrast;
  final VoidCallback? onHaptic;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = highContrast || MediaQuery.highContrastOf(context)
        ? palette.contrasted()
        : palette;
    final duration = motion <= 0 || MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Duration(
            milliseconds: (HairlineMotion.theme * 1000 * motion).round(),
          );
    return TweenAnimationBuilder<HairlinePalette>(
      tween: _PaletteTween(end: target),
      duration: duration,
      curve: const _EaseCurve(),
      builder: (context, value, child) => HairlineScope(
        palette: value,
        motion: motion,
        textScaler: MediaQuery.textScalerOf(context),
        onHaptic: onHaptic,
        child: child!,
      ),
      child: child,
    );
  }
}

class _PaletteTween extends Tween<HairlinePalette> {
  _PaletteTween({super.end});

  @override
  HairlinePalette lerp(double t) => HairlinePalette.lerp(begin!, end!, t);
}

class _EaseCurve extends Curve {
  const _EaseCurve();

  @override
  double transformInternal(double t) => HairlineMotion.ease(t);
}
