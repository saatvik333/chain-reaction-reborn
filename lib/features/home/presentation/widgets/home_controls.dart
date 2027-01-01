import 'dart:async';

import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/home/presentation/providers/home_provider.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_labels.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Everything Home asks before a game, in one column.
///
/// Continue always occupies the same slot: disabled when there is no save,
/// primary when a save exists. Switching mode swaps the stepper value, not
/// the layout.
class HomeControls extends ConsumerWidget {
  const HomeControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final isVsComputer = state.selectedMode == GameMode.vsComputer;

    final summary = ref.watch(
      savedGameProvider.select(
        (game) => game == null ? null : savedGameSummary(l10n, game),
      ),
    );
    final hasSave = summary != null;
    const difficulties = AIDifficulty.values;
    final modeIndex = isVsComputer ? 1 : 0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HairlineRowText(label: l10n.gameModeLabel),
        const SizedBox(height: HairlineTokens.labelControlGap),
        HairlineSegmented(
          options: [l10n.localMultiplayer, l10n.vsComputer],
          selected: modeIndex,
          onSelected: (i) => notifier.setMode(
            i == 0 ? GameMode.localMultiplayer : GameMode.vsComputer,
          ),
        ),
        const SizedBox(height: HairlineTokens.pad),
        HairlineRowText(
          label: isVsComputer ? l10n.difficultyLabel : l10n.playersLabel,
        ),
        const SizedBox(height: HairlineTokens.labelControlGap),
        Align(
          child: HairlineStepper(
            value: isVsComputer
                ? state.aiDifficulty.label(l10n)
                : '${state.playerCount}',
            onDecrease: isVsComputer
                ? (state.aiDifficulty.index > 0
                      ? () => notifier.setDifficulty(
                          difficulties[state.aiDifficulty.index - 1],
                        )
                      : null)
                : (state.playerCount > HomeState.minPlayers
                      ? () => notifier.setPlayerCount(state.playerCount - 1)
                      : null),
            onIncrease: isVsComputer
                ? (state.aiDifficulty.index < difficulties.length - 1
                      ? () => notifier.setDifficulty(
                          difficulties[state.aiDifficulty.index + 1],
                        )
                      : null)
                : (state.playerCount < HomeState.maxPlayers
                      ? () => notifier.setPlayerCount(state.playerCount + 1)
                      : null),
            decreaseLabel: isVsComputer
                ? l10n.previousDifficulty
                : l10n.previousPlayerCount,
            increaseLabel: isVsComputer
                ? l10n.nextDifficulty
                : l10n.nextPlayerCount,
          ),
        ),
        const SizedBox(height: HairlineTokens.pad),
        HairlineRowText(label: l10n.gridSizeLabel),
        const SizedBox(height: HairlineTokens.labelControlGap),
        Align(
          child: HairlineStepper(
            value: localizedGridSize(l10n, state.currentGridSize),
            onDecrease: state.gridSizeIndex > 0
                ? () => notifier.setGridSizeIndex(state.gridSizeIndex - 1)
                : null,
            onIncrease: state.gridSizeIndex < HomeState.gridSizeKeys.length - 1
                ? () => notifier.setGridSizeIndex(state.gridSizeIndex + 1)
                : null,
            decreaseLabel: l10n.previousGridSize,
            increaseLabel: l10n.nextGridSize,
          ),
        ),
        const SizedBox(height: HairlineTokens.pad),
        HairlineSlot(
          state: hasSave ? HairlineUiState.idle : HairlineUiState.empty,
          minHeight:
              HairlineTokens.touch +
              HairlineTokens.sub * HairlineTokens.subLineHeight +
              HairlineTokens.subGap,
          child: Column(
            children: [
              HairlinePill(
                label: l10n.continueGame,
                filled: hasSave,
                onTap: hasSave
                    ? () => unawaited(
                        context.pushNamed(
                          AppRouteNames.game,
                          extra: const ResumeGameArgs(),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: HairlineTokens.subGap),
              HairlineFitText(
                summary ?? l10n.noSavedGame,
                style: HairlineType.sub.copyWith(
                  fontSize: context.hairlineSp(HairlineTokens.sub),
                  color: context.hairline.dim,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: HairlineTokens.pad),
        Align(
          child: HairlinePill(
            label: l10n.startGame,
            filled: !hasSave,
            onTap: () => unawaited(
              context.pushNamed(
                AppRouteNames.game,
                extra: NewGameArgs(
                  playerCount: isVsComputer ? 2 : state.playerCount,
                  gridSize: state.currentGridSize,
                  aiDifficulty: isVsComputer ? state.aiDifficulty : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
