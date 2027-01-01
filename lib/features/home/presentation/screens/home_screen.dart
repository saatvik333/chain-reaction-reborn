import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/constants/breakpoints.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_controls.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:flutter/material.dart';

/// How wide Home's controls get. Wider windows keep them this wide, centred.
const double _controlsMaxWidth = 400;

/// The home screen: one step, no header.
///
/// - **xs/sm**: one centred column, the orb above the controls.
/// - **md+**: two panes, the orb on the left and the controls on the right.
///
/// Either way the content is centred on the screen's vertical centre line
/// (the bottom bar's height is reserved above it too) and scrolls when the
/// window or the text size leaves too little room. Back is the platform
/// default: Home is the root page.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final twoPane = breakpointForWidth(
              constraints.maxWidth,
            ).supportsTwoPaneLayout;

            return twoPane
                ? const _TwoPaneLayout()
                : const _ControlsPane(
                    leading: HomeOrb(),
                    horizontalPadding: AppDimensions.paddingM,
                  );
          },
        ),
      ),
    );
  }
}

/// The controls and the bottom bar. [leading] (the orb, in the single-column
/// layout) sits above the controls, in the same centred block.
class _ControlsPane extends StatelessWidget {
  const _ControlsPane({
    required this.horizontalPadding,
    this.leading,
  });

  final Widget? leading;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // As tall as the bar below: the block between them is
                  // centred on the whole screen.
                  const SizedBox(height: HomeBottomBar.height),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _controlsMaxWidth,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (leading != null) ...[
                          Center(child: leading),
                          const SizedBox(height: AppDimensions.paddingL),
                        ],
                        const HomeControls(),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _controlsMaxWidth,
                    ),
                    child: const HomeBottomBar(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Orb on the left, controls on the right, both centred on the same line.
class _TwoPaneLayout extends StatelessWidget {
  const _TwoPaneLayout();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Column(
            children: [
              SizedBox(height: HomeBottomBar.height),
              Expanded(child: Center(child: HomeOrb())),
              SizedBox(height: HomeBottomBar.height),
            ],
          ),
        ),
        Expanded(
          child: _ControlsPane(horizontalPadding: AppDimensions.paddingXL),
        ),
      ],
    );
  }
}
