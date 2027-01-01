import 'dart:math' as math;

/// Motion of the design system. Time constants are seconds, matching `Motion`.
abstract final class HairlineMotion {
  /// Switch thumb and segmented highlight.
  static const double control = 0.06;

  /// Page cross-fade (settings over the main page).
  static const double page = 0.085;

  /// Overlay cross-fade, such as pause over the board. Same time constant
  /// as [page]; the case is named so surfaces do not invent a duration.
  static const double overlay = page;

  /// Theme cross-fade duration, eased with [ease].
  static const double theme = 0.45;

  /// One frame of exponential smoothing toward [target]; snaps within 0.002.
  static double approach(double v, double target, double dt, double tau) {
    final n = target + (v - target) * math.exp(-dt / tau);
    return (n - target).abs() < 0.002 ? target : n;
  }

  /// Cubic ease-in-out of t in [0, 1].
  static double ease(double t) {
    return t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
  }

  /// Smoothstep of t, clamped to [0, 1].
  static double smooth(double t) {
    final c = clamp(t, 0, 1);
    return c * c * (3 - 2 * c);
  }

  static double clamp(double v, double lo, double hi) {
    if (v < lo) return lo;
    if (v > hi) return hi;
    return v;
  }

  /// Settling window of about 4τ, in milliseconds, for Flutter tickers.
  static int settleMs(double tauSeconds) => (tauSeconds * 4 * 1000).round();
}
