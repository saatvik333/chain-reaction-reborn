import 'dart:async';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/presentation/widgets/game_selector.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:chain_reaction/core/presentation/widgets/segmented_pill.dart';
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

/// Everything Home asks before a game, in one column: the mode, the one
/// selector that mode needs (players, or the computer's difficulty: the same
/// height, so switching mode moves nothing), the grid size and the actions.
///
/// With a saved game, Continue is the primary action with the save's summary
/// right under it and Start game is outlined; without one, Start game is the
/// primary action. The saved game is read synchronously, so the first frame
/// already has its final layout.
class HomeControls extends ConsumerWidget {
  const HomeControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeProvider);
    final notifier = ref.read(homeProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final isVsComputer = state.selectedMode == GameMode.vsComputer;

    // Only the summary matters here: Home is not rebuilt for every save the
    // game writes while it is covered, only when the summary changes.
    final summary = ref.watch(
      savedGameProvider.select(
        (game) => game == null ? null : savedGameSummary(l10n, game),
      ),
    );
    final hasSave = summary != null;

    const difficulties = AIDifficulty.values;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedPill<GameMode>(
          semanticLabel: l10n.gameModeLabel,
          selected: state.selectedMode,
          onChanged: notifier.setMode,
          options: [
            SegmentedPillOption(
              value: GameMode.localMultiplayer,
              label: l10n.localMultiplayer,
            ),
            SegmentedPillOption(
              value: GameMode.vsComputer,
              label: l10n.vsComputer,
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.paddingL),
        if (isVsComputer)
          GameSelector(
            label: l10n.difficultyLabel,
            options: [for (final level in difficulties) level.label(l10n)],
            selectedIndex: state.aiDifficulty.index,
            onChanged: (index) => notifier.setDifficulty(difficulties[index]),
            previousTooltip: l10n.previousDifficulty,
            nextTooltip: l10n.nextDifficulty,
          )
        else
          GameSelector(
            label: l10n.playersLabel,
            options: [
              for (var n = HomeState.minPlayers; n <= HomeState.maxPlayers; n++)
                '$n',
            ],
            selectedIndex: state.playerCount - HomeState.minPlayers,
            onChanged: (index) =>
                notifier.setPlayerCount(HomeState.minPlayers + index),
            previousTooltip: l10n.previousPlayerCount,
            nextTooltip: l10n.nextPlayerCount,
          ),
        const SizedBox(height: AppDimensions.paddingM),
        GameSelector(
          label: l10n.gridSizeLabel,
          options: [
            for (final key in HomeState.gridSizeKeys)
              localizedGridSize(l10n, key),
          ],
          selectedIndex: state.gridSizeIndex,
          onChanged: notifier.setGridSizeIndex,
          previousTooltip: l10n.previousGridSize,
          nextTooltip: l10n.nextGridSize,
        ),
        const SizedBox(height: AppDimensions.paddingXL),
        if (summary != null) ...[
          PillButton(
            text: l10n.continueGame,
            type: PillButtonType.primary,
            onTap: () => unawaited(
              context.pushNamed(
                AppRouteNames.game,
                extra: const ResumeGameArgs(),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.paddingS),
          Text(
            summary,
            textAlign: TextAlign.center,
            style: AppType.sub.copyWith(color: p.dim),
          ),
          const SizedBox(height: AppDimensions.paddingSM),
        ],
        PillButton(
          text: l10n.startGame,
          type: hasSave ? PillButtonType.secondary : PillButtonType.primary,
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
      ],
    );
  }
}
