import 'package:flutter/foundation.dart';

/// Rules every Hairline surface inherits.
///
/// Screens do not opt in per game mode. Local play with 2–8 players and one
/// player versus the computer at any difficulty use the same tokens, the
/// same column, and the same state painting.
///
/// The package is a drawing kit. It has no purchase, tip, paywall, lock,
/// or upsell API. Every built-in theme is available to select. A single
/// optional Buy Me a Coffee control may exist only as a plain outbound link.
@immutable
abstract final class HairlineRules {
  /// Almost no layout shift. Widgets keep a reserved slot, wrap or stack,
  /// and never shrink a scrolling-page label to fit.
  static const bool stableLayout = true;

  /// Minimal finished-game language: flat colour, hairlines, one accent,
  /// circles and pills, one centred column, no cards, shadows, dialogs,
  /// snackbars or tooltips.
  static const bool minimalLanguage = true;

  /// Every control and status paints one of [HairlineUiState].
  static const bool explicitStates = true;

  /// The same rules apply on every surface. The package has no game-mode
  /// or difficulty branch.
  static const bool modeAgnostic = true;

  /// The kit is free. There is no store, ad, tip, paywall, entitlement,
  /// upsell, or locked-content type in the public API.
  static const bool fullyFree = true;

  /// Every theme in a list can be selected. Swatches have no owned, locked,
  /// or purchase parameter.
  static const bool themesUngated = true;

  /// Buy Me a Coffee, if shown, is a plain outbound link. It is never a
  /// purchase, a price, or a fallback nag.
  static const bool coffeeIsOutboundLink = true;
}

/// Explicit UI states. A widget is always in exactly one of these.
enum HairlineUiState {
  /// Content is not ready. The slot stays; the second line is the loading
  /// copy. The control is not tappable.
  loading,

  /// There is nothing to show. The slot stays; the second line is the empty
  /// copy. The control is not tappable unless the row offers an action.
  empty,

  /// Something failed. The second line is the error in `accentText`. The
  /// control may offer Retry.
  error,

  /// The control can be used. Idle look: `fg` / `dim` / `line`.
  idle,

  /// The control is held or otherwise live. Press wash; accent if it is a
  /// chosen or on control.
  active,

  /// The control cannot be used. Painted in `dim` / `line`; not tappable.
  disabled,

  /// One option of a choice, or a switch that is on, or a filled primary.
  selected,
}

/// How a [HairlineUiState] is painted. Shared by every surface.
@immutable
class HairlineStatePaint {
  const HairlineStatePaint({
    required this.state,
    required this.interactive,
    required this.usesAccent,
    required this.secondLineIsAlert,
  });

  factory HairlineStatePaint.of(HairlineUiState state) {
    return switch (state) {
      HairlineUiState.loading => const HairlineStatePaint(
        state: HairlineUiState.loading,
        interactive: false,
        usesAccent: false,
        secondLineIsAlert: false,
      ),
      HairlineUiState.empty => const HairlineStatePaint(
        state: HairlineUiState.empty,
        interactive: false,
        usesAccent: false,
        secondLineIsAlert: false,
      ),
      HairlineUiState.error => const HairlineStatePaint(
        state: HairlineUiState.error,
        interactive: true,
        usesAccent: false,
        secondLineIsAlert: true,
      ),
      HairlineUiState.idle => const HairlineStatePaint(
        state: HairlineUiState.idle,
        interactive: true,
        usesAccent: false,
        secondLineIsAlert: false,
      ),
      HairlineUiState.active => const HairlineStatePaint(
        state: HairlineUiState.active,
        interactive: true,
        usesAccent: true,
        secondLineIsAlert: false,
      ),
      HairlineUiState.disabled => const HairlineStatePaint(
        state: HairlineUiState.disabled,
        interactive: false,
        usesAccent: false,
        secondLineIsAlert: false,
      ),
      HairlineUiState.selected => const HairlineStatePaint(
        state: HairlineUiState.selected,
        interactive: true,
        usesAccent: true,
        secondLineIsAlert: false,
      ),
    };
  }

  final HairlineUiState state;
  final bool interactive;
  final bool usesAccent;
  final bool secondLineIsAlert;

  bool get enabled => interactive && state != HairlineUiState.disabled;
}
