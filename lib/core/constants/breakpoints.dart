/// Canonical breakpoints for responsive layout decisions.
///
/// These breakpoints define when UI structure should change, not just scale.
/// All layout decisions should flow through [breakpointForWidth].
enum Breakpoint {
  /// Extra small: < 600dp (phones, split-screen)
  xs,

  /// Small: 600–839dp (small tablets, large phones landscape)
  sm,

  /// Medium: 840–1199dp (tablets, small desktops)
  md,

  /// Large: 1200–1599dp (desktops)
  lg,

  /// Extra large: ≥ 1600dp (large desktops, ultra-wide)
  xl,
}

/// Returns the [Breakpoint] for the given [width] in logical pixels.
///
/// Use with `LayoutBuilder` constraints:
/// ```dart
/// LayoutBuilder(
///   builder: (context, constraints) {
///     final bp = breakpointForWidth(constraints.maxWidth);
///     // Layout decisions based on bp
///   },
/// )
/// ```
Breakpoint breakpointForWidth(double width) {
  if (width < 600) return Breakpoint.xs;
  if (width < 840) return Breakpoint.sm;
  if (width < 1200) return Breakpoint.md;
  if (width < 1600) return Breakpoint.lg;
  return Breakpoint.xl;
}

/// Structural layout decisions derived from a [Breakpoint].
extension BreakpointLayoutX on Breakpoint {
  /// Whether the layout can place content side by side (`md` and wider).
  bool get supportsTwoPaneLayout => index >= Breakpoint.md.index;

  /// Content max-width for this breakpoint, or `null` for no cap.
  ///
  /// Caps content width on larger screens to maintain readability.
  double? get contentMaxWidth => switch (this) {
    Breakpoint.xs => null,
    Breakpoint.sm => null,
    Breakpoint.md => 720.0,
    Breakpoint.lg => 960.0,
    Breakpoint.xl => 1200.0,
  };
}
