import 'dart:math' as math;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The result of a finished game, in one centred column: who won, the
/// game's statistics, then Play again and Main menu. It replaces the game
/// page, so back returns to Home.
class WinnerScreen extends ConsumerWidget {
  const WinnerScreen({required this.args, super.key});
  final WinnerRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;
    final winnerColor = ref.watch(
      themeProvider.select((t) => t.getPlayerColor(args.winnerPlayerIndex)),
    );
    const gap = SizedBox(height: AppDimensions.paddingM);

    Widget stat(String label, String value) => SettingRow(
      label: label,
      semanticLabel: '$label, $value',
      trailing: Text(
        value,
        style: AppType.label.copyWith(
          color: p.fg,
          fontFeatures: AppType.tabular,
        ),
      ),
    );

    return Material(
      color: p.bg,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // A quarter of the column, 64 to 120 across.
            final discSize =
                (math.min(constraints.maxWidth, AppDimensions.column) / 4)
                    .clamp(64.0, 120.0);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.paddingL),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max<double>(
                    0,
                    constraints.maxHeight - AppDimensions.paddingL * 2,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppDimensions.column,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          label: l10n.winner,
                          excludeSemantics: true,
                          child: Text(
                            AppType.caps(l10n.winner),
                            textAlign: TextAlign.center,
                            style: AppType.caption.copyWith(color: p.dim),
                          ),
                        ),
                        gap,
                        Center(
                          child: SizedBox.square(
                            dimension: discSize,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: winnerColor,
                                shape: BoxShape.circle,
                                // Default width: 1dp, like an orb's outline.
                                border: Border.all(color: orbOutlineColor(p)),
                              ),
                            ),
                          ),
                        ),
                        gap,
                        Text(
                          args.winnerName,
                          textAlign: TextAlign.center,
                          style: AppType.value(
                            AppDimensions.fontGiant,
                          ).copyWith(color: p.fg),
                        ),
                        const SizedBox(height: AppDimensions.paddingL),
                        ...ruled([
                          stat(l10n.totalMoves, '${args.totalMoves}'),
                          stat(l10n.duration, args.gameDuration),
                          stat(l10n.territory, '${args.territoryPercentage}%'),
                        ], p.line),
                        const SizedBox(height: AppDimensions.paddingL),
                        PillButton(
                          text: l10n.playAgain,
                          type: PillButtonType.primary,
                          onTap: () => context.pushReplacementNamed(
                            AppRouteNames.game,
                            extra: args.playAgain,
                          ),
                        ),
                        gap,
                        PillButton(
                          text: l10n.mainMenu,
                          onTap: () => context.goNamed(AppRouteNames.home),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
