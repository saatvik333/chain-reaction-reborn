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

/// Match setup for the lobby: mode, a compact option strip, then Play.
///
/// Continue appears only when a saved game exists. Switching mode swaps the
/// stepper value, not the layout.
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
        HairlineTabs(
          options: [l10n.localMultiplayer, l10n.vsComputer],
          selected: modeIndex,
          onSelected: (i) => notifier.setMode(
            i == 0 ? GameMode.localMultiplayer : GameMode.vsComputer,
          ),
        ),
        const SizedBox(height: HairlineTokens.pad),
        LayoutBuilder(
          builder: (context, constraints) {
            final first = _OptionStepper(
              label: isVsComputer ? l10n.difficultyLabel : l10n.playersLabel,
              stepper: HairlineStepper(
                expand: true,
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
            );
            final second = _OptionStepper(
              label: l10n.gridSizeLabel,
              stepper: HairlineStepper(
                expand: true,
                value: localizedGridSize(l10n, state.currentGridSize),
                onDecrease: state.gridSizeIndex > 0
                    ? () => notifier.setGridSizeIndex(state.gridSizeIndex - 1)
                    : null,
                onIncrease:
                    state.gridSizeIndex < HomeState.gridSizeKeys.length - 1
                    ? () => notifier.setGridSizeIndex(state.gridSizeIndex + 1)
                    : null,
                decreaseLabel: l10n.previousGridSize,
                increaseLabel: l10n.nextGridSize,
              ),
            );
            final stacked =
                constraints.maxWidth < 340 ||
                context.hairlineTextScaler.scale(HairlineTokens.control) > 16;
            if (stacked) {
              return Column(
                children: [
                  first,
                  const SizedBox(height: HairlineTokens.pad),
                  second,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: first),
                const SizedBox(width: HairlineTokens.gap),
                Expanded(child: second),
              ],
            );
          },
        ),
        const SizedBox(height: HairlineTokens.pad),
        if (hasSave) ...[
          _PlayPill(
            label: l10n.continueGame,
            filled: true,
            onTap: () => unawaited(
              context.pushNamed(
                AppRouteNames.game,
                extra: const ResumeGameArgs(),
              ),
            ),
          ),
          const SizedBox(height: HairlineTokens.gap),
          HairlineSlot(
            minHeight: HairlineTokens.sub * HairlineTokens.subLineHeight,
            child: Text(
              summary,
              textAlign: TextAlign.center,
              style: HairlineType.sub.copyWith(
                fontSize: context.hairlineSp(HairlineTokens.sub),
                color: context.hairline.dim,
              ),
            ),
          ),
          const SizedBox(height: HairlineTokens.pad),
        ],
        _PlayPill(
          label: l10n.startGame,
          filled: !hasSave,
          onTap: () => unawaited(
            _startMatch(
              context,
              l10n: l10n,
              hasSave: hasSave,
              args: NewGameArgs(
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

  Future<void> _startMatch(
    BuildContext context, {
    required AppLocalizations l10n,
    required bool hasSave,
    required NewGameArgs args,
  }) async {
    if (hasSave) {
      final confirmed = await showHairlineSheet<bool>(
        context: context,
        builder: (sheetContext) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HairlineValue(l10n.newGame, size: HairlineTokens.valueHud),
            const SizedBox(height: HairlineTokens.gap),
            Text(
              l10n.newGameQuestion,
              textAlign: TextAlign.center,
              style: HairlineType.sub.copyWith(
                fontSize: sheetContext.hairlineSp(HairlineTokens.sub),
                color: sheetContext.hairline.accentText,
              ),
            ),
            const SizedBox(height: HairlineTokens.pad + HairlineTokens.gap),
            HairlineActionPill(
              label: l10n.cancel,
              onTap: () => Navigator.of(sheetContext).pop(false),
            ),
            const SizedBox(height: HairlineTokens.pad),
            HairlineActionPill(
              label: l10n.startOver,
              filled: true,
              onTap: () => Navigator.of(sheetContext).pop(true),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    if (!context.mounted) return;
    unawaited(context.pushNamed(AppRouteNames.game, extra: args));
  }
}

/// Full-width play action: the control a player reaches for first.
class _PlayPill extends StatelessWidget {
  const _PlayPill({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HairlineActionPill(label: label, filled: filled, onTap: onTap);
  }
}

/// Caption above a centred stepper: a match option, not a settings row.
class _OptionStepper extends StatelessWidget {
  const _OptionStepper({required this.label, required this.stepper});

  final String label;
  final HairlineStepper stepper;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HairlineCaption(label),
        const SizedBox(height: HairlineTokens.gap),
        stepper,
      ],
    );
  }
}
