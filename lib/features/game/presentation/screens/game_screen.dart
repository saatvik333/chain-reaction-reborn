import 'dart:async';

import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/presentation/providers/providers.dart';
import 'package:chain_reaction/features/game/presentation/widgets/game_grid.dart';
import 'package:chain_reaction/features/game/presentation/widgets/pause_menu.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';

/// Plays one game, new or resumed, and replaces itself with the winner
/// screen when it ends.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.args, super.key});
  final GameRouteArgs args;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _isMenuOpen = false;
  bool _isShowingWinner = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (widget.args) {
        case final NewGameArgs args:
          _startGame(args);
        case ResumeGameArgs():
          _resumeGame();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ref.read(gameProvider.notifier).reduceMotion =
        MediaQuery.disableAnimationsOf(context);
  }

  void _startGame(NewGameArgs args) {
    final l10n = AppLocalizations.of(context)!;
    final names = ref.read(playerNamesProvider);
    final colors = ref.read(themeProvider).playerColors;

    final players = List.generate(args.playerCount, (index) {
      final isAI = args.aiDifficulty != null && index == 1;
      return Player(
        id: 'player_${index + 1}',
        name: isAI ? l10n.computerPlayer : names.displayName(index + 1, l10n),
        color: colors[index % colors.length].toARGB32(),
        type: isAI ? PlayerType.ai : PlayerType.human,
        difficulty: isAI ? args.aiDifficulty : null,
      );
    });

    ref.read(gameProvider.notifier).initGame(players, gridSize: args.gridSize);
  }

  void _resumeGame() {
    if (ref.read(gameProvider.notifier).loadSavedGame()) return;
    context.goNamed(AppRouteNames.home);
  }

  NewGameArgs _playAgainArgs(GameState game) => switch (widget.args) {
    final NewGameArgs args => args,
    ResumeGameArgs() => NewGameArgs(
      playerCount: game.players.length,
      gridSize: game.gridSizeKey!,
      aiDifficulty: game.players.where((p) => p.isAI).firstOrNull?.difficulty,
    ),
  };

  void _onGameChanged(GameState? _, GameState? next) {
    if (_isShowingWinner || next == null || !next.isGameOver) return;
    final winner = next.winner;
    if (winner == null) return;

    _isShowingWinner = true;
    final args = WinnerRouteArgs(
      winnerPlayerIndex: next.players.indexOf(winner) + 1,
      winnerName: winner.name,
      totalMoves: next.totalMoves,
      gameDuration: next.formattedDuration,
      territoryPercentage: next.territoryPercentage,
      playAgain: _playAgainArgs(next),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.pushReplacementNamed(AppRouteNames.winner, extra: args);
      }
    });
  }

  Future<void> _openMenu() async {
    if (_isMenuOpen || _isShowingWinner || ref.read(gameProvider) == null) {
      return;
    }
    final notifier = ref.read(gameProvider.notifier)..pause();
    setState(() => _isMenuOpen = true);

    final action = await PauseMenu.open(context);
    if (!mounted) return;

    switch (action) {
      case PauseMenuAction.exit:
        context.goNamed(AppRouteNames.home);
        return;
      case PauseMenuAction.newGame:
        notifier.restart();
      case null:
        notifier.resume();
    }
    setState(() => _isMenuOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<GameState?>(gameProvider, _onGameChanged);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) unawaited(_openMenu());
      },
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
          const SingleActivator(LogicalKeyboardKey.keyZ, meta: true): _undo,
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(_openMenu()),
        },
        child: HairlineSurface(
          child: Column(
            children: [
              const HairlineColumn(child: _GameHud()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HairlineTokens.pad,
                    HairlineTokens.pad,
                    HairlineTokens.pad,
                    HairlineTokens.pad,
                  ),
                  child: GameGrid(isPaused: _isMenuOpen),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  bottom: HairlineTokens.bottomBarAboveInset,
                ),
                child: _GameBar(onPause: () => unawaited(_openMenu())),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _undo() => ref.read(gameProvider.notifier).undo();
}

class _GameHud extends ConsumerWidget {
  const _GameHud();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final l10n = AppLocalizations.of(context)!;
    final player = game?.currentPlayer;

    final hudState = game == null
        ? HairlineUiState.loading
        : game.isProcessing || (player?.isAI ?? false)
        ? HairlineUiState.active
        : HairlineUiState.idle;

    final turnLabel = switch (player) {
      null => l10n.gameBoardLabel,
      Player(isAI: true) => l10n.computerThinking,
      Player(:final name) => l10n.playerTurn(name),
    };
    final caption = switch (player) {
      null => l10n.gameBoardLabel,
      Player(isAI: true) => l10n.computerThinking,
      Player(:final name) => l10n.playerTurn(name),
    };

    final color = player == null ? context.hairline.line : Color(player.color);
    final paint = HairlineStatePaint.of(hudState);
    final p = context.hairline;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HairlineTokens.pad,
        HairlineTokens.pad,
        HairlineTokens.pad,
        HairlineTokens.gap,
      ),
      child: Semantics(
        liveRegion: true,
        label: turnLabel,
        excludeSemantics: true,
        child: HairlineState(
          state: hudState,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: SizedBox.square(
                      dimension: HairlineTokens.controlH,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.line),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: HairlineTokens.gap),
                  Flexible(
                    child: HairlineValue(
                      player?.name ?? '—',
                      size: HairlineTokens.valueHud,
                      color: paint.enabled ? p.fg : p.dim,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: HairlineTokens.subGap),
              HairlineSlot(
                minHeight:
                    HairlineTokens.caption * HairlineTokens.captionLineHeight,
                child: HairlineCaption(caption),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pause and undo as Hairline bar icons, 40 dp above the inset.
class _GameBar extends ConsumerWidget {
  const _GameBar({required this.onPause});

  final VoidCallback onPause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(gameProvider.notifier);
    final canUndo =
        game != null &&
        !game.isProcessing &&
        !game.isGameOver &&
        notifier.canUndo;
    final p = context.hairline;

    return HairlineBottomBar(
      items: [
        HairlineBottomBarItem(
          label: l10n.pauseGame,
          icon: HairlinePauseIcon(color: p.fg),
          onTap: onPause,
        ),
        HairlineBottomBarItem(
          label: l10n.undoMove,
          icon: HairlineUndoIcon(color: canUndo ? p.fg : p.line),
          onTap: canUndo ? notifier.undo : null,
          state: canUndo ? HairlineUiState.idle : HairlineUiState.disabled,
        ),
      ],
    );
  }
}
