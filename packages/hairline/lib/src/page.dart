import 'package:flutter/material.dart';

import 'components.dart';
import 'glyphs.dart';
import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'tokens.dart';
import 'type.dart';

/// A full-screen Hairline surface. Every page uses the same canvas, insets
/// and (when scrolling) the same centred column. No game mode is consulted.
class HairlineSurface extends StatelessWidget {
  const HairlineSurface({
    required this.child,
    this.scrolls = false,
    super.key,
  });

  final Widget child;

  /// Scrolling pages follow the system font scale fully.
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.modeAgnostic);
    assert(HairlineRules.fullyFree);
    final parent = HairlineScope.of(context);
    final p = parent.palette;
    final incoming = parent.textScaler ?? MediaQuery.textScalerOf(context);
    final scaler = scrolls
        ? incoming
        : incoming.clamp(maxScaleFactor: HairlineTokens.maxFontScale);
    return HairlineScope(
      palette: p,
      motion: parent.motion,
      fullText: scrolls,
      textScaler: scaler,
      onHaptic: parent.onHaptic,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle(
            style: HairlineType.label.copyWith(
              color: p.fg,
              decoration: TextDecoration.none,
            ),
            child: ColoredBox(
              color: p.bg,
              child: SafeArea(child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary page: header, then a centred ruled column at most 480 dp wide.
class HairlinePage extends StatelessWidget {
  const HairlinePage({
    required this.title,
    required this.child,
    this.onBack,
    super.key,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return HairlineSurface(
      scrolls: true,
      child: Column(
        children: [
          HairlineHeader(title: title, onBack: onBack),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Main instrument page: the instrument on the centre line, an optional
/// bottom bar 40 dp above the inset. Same surface rules as [HairlinePage].
class HairlineInstrumentPage extends StatelessWidget {
  const HairlineInstrumentPage({
    required this.instrument,
    this.bottomBar,
    super.key,
  });

  final Widget instrument;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return HairlineSurface(
      child: Column(
        children: [
          Expanded(child: Center(child: instrument)),
          HairlineSlot(
            minHeight:
                HairlineTokens.bottomBarAboveInset + HairlineTokens.touch,
            child: bottomBar == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(
                      bottom: HairlineTokens.bottomBarAboveInset,
                    ),
                    child: bottomBar,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Scrolls [child] and, when it is shorter than the viewport, centres it.
///
/// Hairline controls use [LayoutBuilder], so this cannot ask for intrinsic
/// height. It measures the child during layout and grows only when needed.
class HairlineCenteredScroll extends StatelessWidget {
  const HairlineCenteredScroll({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [child],
            ),
          ),
        );
      },
    );
  }
}

/// Hairline between rows of a column (`ruled`).
List<Widget> hairlineRuled(List<Widget> rows) => [
  for (final (i, row) in rows.indexed) ...[
    if (i > 0) const HairlineRule(),
    row,
  ],
];

/// Centred column at most [HairlineTokens.column] wide, 24 dp side margins.
///
/// [alignment] is [Alignment.topCenter] for scrolling lists and
/// [Alignment.center] when the column should sit on the instrument centre.
class HairlineColumn extends StatelessWidget {
  const HairlineColumn({
    required this.child,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final Widget child;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: HairlineTokens.column),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HairlineTokens.columnMargin,
          ),
          child: child,
        ),
      ),
    );
  }
}
