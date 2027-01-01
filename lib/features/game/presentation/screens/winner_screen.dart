import 'package:chain_reaction/core/theme/palette_derive.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// The result of a finished game: winner, score, then Play again.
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

    Widget score(String label, String value) => Semantics(
      label: '$label, $value',
      excludeSemantics: true,
      child: Column(
        children: [
          HairlineCaption(label),
          const SizedBox(height: HairlineTokens.subGap),
          Text(
            value,
            textAlign: TextAlign.center,
            style: HairlineType.control.copyWith(
              fontSize: context.hairlineSp(HairlineTokens.label),
              color: p.fg,
            ),
          ),
        ],
      ),
    );

    final result = HairlineColumn(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HairlineCaption(l10n.winner),
          const SizedBox(height: HairlineTokens.gap),
          HairlineValue(args.winnerName, size: HairlineTokens.valuePage),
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
          const HairlineRule(),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: HairlineTokens.pad,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stats = [
                  score(l10n.totalMoves, '${args.totalMoves}'),
                  score(l10n.duration, args.gameDuration),
                  score(
                    l10n.territory,
                    '${args.territoryPercentage}%',
                  ),
                ];
                if (constraints.maxWidth < 280) {
                  return Column(
                    children: [
                      for (final (i, child) in stats.indexed) ...[
                        if (i > 0) const SizedBox(height: HairlineTokens.pad),
                        child,
                      ],
                    ],
                  );
                }
                return Row(
                  children: [
                    for (final child in stats) Expanded(child: child),
                  ],
                );
              },
            ),
          ),
          const HairlineRule(),
        ],
      ),
    );

    final actions = HairlineColumn(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => HairlinePill(
              label: l10n.playAgain,
              filled: true,
              maxWidth: constraints.maxWidth,
              onTap: () => context.pushReplacementNamed(
                AppRouteNames.game,
                extra: args.playAgain,
              ),
            ),
          ),
          const SizedBox(height: HairlineTokens.pad),
          LayoutBuilder(
            builder: (context, constraints) => HairlinePill(
              label: l10n.mainMenu,
              maxWidth: constraints.maxWidth,
              onTap: () => context.goNamed(AppRouteNames.home),
            ),
          ),
        ],
      ),
    );

    return HairlineSurface(
      scrolls: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fill =
              constraints.maxHeight >= 560 &&
              MediaQuery.textScalerOf(context).scale(1) <= 1.3;
          if (!fill) {
            return HairlineCenteredScroll(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  result,
                  const SizedBox(
                    height: HairlineTokens.pad + HairlineTokens.gap,
                  ),
                  actions,
                  const SizedBox(height: HairlineTokens.pad),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      result,
                      const SizedBox(
                        height: HairlineTokens.pad + HairlineTokens.gap,
                      ),
                      actions,
                    ],
                  ),
                ),
              ),
              const SizedBox(height: HairlineTokens.bottomBarAboveInset),
            ],
          );
        },
      ),
    );
  }
}
