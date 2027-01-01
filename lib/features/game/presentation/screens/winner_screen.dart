import 'package:chain_reaction/core/theme/palette_derive.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// The result of a finished game, in one centred Hairline column.
class WinnerScreen extends ConsumerWidget {
  const WinnerScreen({required this.args, super.key});
  final WinnerRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final winnerColor = ref.watch(
      themeProvider.select((t) => t.getPlayerColor(args.winnerPlayerIndex)),
    );
    final p = context.hairline;

    Widget stat(String label, String value) => HairlineStatus(
      label: label,
      state: HairlineUiState.idle,
      message: value,
    );

    return HairlineSurface(
      scrolls: true,
      child: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          child: HairlineColumn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HairlineHud(
                  caption: l10n.winner,
                  value: args.winnerName,
                  status: '',
                  valueSize: HairlineTokens.valuePage,
                ),
                const SizedBox(height: HairlineTokens.pad),
                Center(
                  child: ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: HairlineTokens.mark,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: winnerColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: orbOutlineColor(p)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: HairlineTokens.pad),
                HairlineList(
                  children: [
                    Semantics(
                      label: '${l10n.totalMoves}, ${args.totalMoves}',
                      excludeSemantics: true,
                      child: stat(l10n.totalMoves, '${args.totalMoves}'),
                    ),
                    Semantics(
                      label: '${l10n.duration}, ${args.gameDuration}',
                      excludeSemantics: true,
                      child: stat(l10n.duration, args.gameDuration),
                    ),
                    Semantics(
                      label: '${l10n.territory}, ${args.territoryPercentage}%',
                      excludeSemantics: true,
                      child: stat(
                        l10n.territory,
                        '${args.territoryPercentage}%',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: HairlineTokens.pad),
                Align(
                  child: HairlinePill(
                    label: l10n.playAgain,
                    filled: true,
                    onTap: () => context.pushReplacementNamed(
                      AppRouteNames.game,
                      extra: args.playAgain,
                    ),
                  ),
                ),
                const SizedBox(height: HairlineTokens.pad),
                Align(
                  child: HairlinePill(
                    label: l10n.mainMenu,
                    onTap: () => context.goNamed(AppRouteNames.home),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
