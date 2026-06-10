import 'dart:async';
import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/constants/breakpoints.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/home/presentation/providers/home_provider.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_configuration.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_mode_selection.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

export '../providers/home_provider.dart' show GameMode, HomeStep;

/// The main home screen with responsive layout support.
///
/// Layout behavior by breakpoint:
/// - **xs/sm**: Single column with orb above content, bottom navigation bar
/// - **md+**: Two-pane layout with orb on left, content on right
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    final currentStep = ref.watch(homeProvider.select((s) => s.currentStep));
    final notifier = ref.read(homeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, dynamic result) {
        if (didPop) return;
        if (currentStep == HomeStep.modeSelection) {
          // Minimize app instead of exiting
           if (!kIsWeb &&
               (defaultTargetPlatform == TargetPlatform.android ||
                   defaultTargetPlatform == TargetPlatform.iOS)) {
             unawaited(SystemNavigator.pop()); // Minimizes on mobile
          } else if (!kIsWeb &&
              (defaultTargetPlatform == TargetPlatform.windows ||
                  defaultTargetPlatform == TargetPlatform.linux ||
                  defaultTargetPlatform == TargetPlatform.macOS)) {
            unawaited(windowManager.minimize());
          }
        } else {
          notifier.setStep(HomeStep.modeSelection);
        }
      },
      child: Scaffold(
        backgroundColor: theme.bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final breakpoint = breakpointForWidth(constraints.maxWidth);
              final contentMaxWidth =
                  breakpoint.contentMaxWidth ?? constraints.maxWidth;

              if (breakpoint.supportsTwoPaneLayout) {
                return _TwoPaneLayout(
                  currentStep: currentStep,
                  contentMaxWidth: contentMaxWidth,
                  onBack: () => notifier.setStep(HomeStep.modeSelection),
                  backTooltip: l10n.backToModeSelection,
                );
              } else {
                return _SingleColumnLayout(
                  currentStep: currentStep,
                  contentMaxWidth: contentMaxWidth,
                  onBack: () => notifier.setStep(HomeStep.modeSelection),
                  backTooltip: l10n.backToModeSelection,
                );
              }
            },
          ),
        ),
      ),
    );
  }
}

/// Single column layout for mobile (xs, sm breakpoints).
class _SingleColumnLayout extends StatelessWidget {
  const _SingleColumnLayout({
    required this.currentStep,
    required this.contentMaxWidth,
    required this.onBack,
    required this.backTooltip,
  });

  final HomeStep currentStep;
  final double contentMaxWidth;
  final VoidCallback onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(contentMaxWidth, constraints.maxWidth);

        return Center(
          child: SizedBox(
            width: width,
            height: constraints.maxHeight,
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingL,
                        vertical: AppDimensions.paddingXL,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox.shrink(),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const HomeOrb(),
                              const SizedBox(
                                height: AppDimensions.paddingXXL,
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) {
                                  return FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  );
                                },
                                child: currentStep == HomeStep.modeSelection
                                    ? const HomeModeSelection()
                                    : const HomeConfiguration(),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.only(
                              top: AppDimensions.paddingXXL,
                            ),
                            child: HomeBottomBar(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (currentStep == HomeStep.configuration)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: theme.colorScheme.onSurface,
                        size: AppDimensions.iconM,
                      ),
                      onPressed: onBack,
                      tooltip: backTooltip,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Two-pane layout for tablet/desktop (md+ breakpoints).
class _TwoPaneLayout extends StatelessWidget {
  const _TwoPaneLayout({
    required this.currentStep,
    required this.contentMaxWidth,
    required this.onBack,
    required this.backTooltip,
  });

  final HomeStep currentStep;
  final double contentMaxWidth;
  final VoidCallback onBack;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        Row(
          children: [
            const Expanded(
              flex: 5,
              child: Center(child: HomeOrb()),
            ),
            Expanded(
              flex: 5,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxWidth = math.min(
                    contentMaxWidth,
                    constraints.maxWidth,
                  );

                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: maxWidth,
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.paddingXL,
                          vertical: AppDimensions.paddingL,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox.shrink(),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: child,
                                );
                              },
                              child: currentStep == HomeStep.modeSelection
                                  ? const HomeModeSelection()
                                  : const HomeConfiguration(),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(
                                top: AppDimensions.paddingXL,
                              ),
                              child: HomeBottomBar(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        if (currentStep == HomeStep.configuration)
          Positioned(
            top: 4,
            left: 4,
            child: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: theme.colorScheme.onSurface,
                size: AppDimensions.iconM,
              ),
              onPressed: onBack,
              tooltip: backTooltip,
            ),
          ),
      ],
    );
  }
}
