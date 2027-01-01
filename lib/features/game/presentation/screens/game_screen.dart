import 'dart:async';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/constants/breakpoints.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/presentation/providers/providers.dart';
import 'package:chain_reaction/features/game/presentation/widgets/atom_painter.dart';
import 'package:chain_reaction/features/game/presentation/widgets/game_grid.dart';
import 'package:chain_reaction/features/game/presentation/widgets/pause_menu.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:chain_reaction/routing/route_args.dart';
import 'package:chain_reaction/routing/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Plays one game, new or resumed (see [GameRouteArgs]), and replaces itself
/// with the winner screen when it ends.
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
    // Providers can't be modified while the tree builds.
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
      // Against the computer, it is always player 2.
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
    // Nothing to resume (the save vanished after Home offered it): back to
    // Home, which no longer offers it.
    context.goNamed(AppRouteNames.home);
  }

  /// The configuration "Play again" starts: this game's.
  NewGameArgs _playAgainArgs(GameState game) => switch (widget.args) {
    final NewGameArgs args => args,
    ResumeGameArgs() => NewGameArgs(
      playerCount: game.players.length,
      // Only games on a preset board can be resumed (isResumableGame).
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
    // Let the final board paint before leaving.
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
        // The game stays saved; Home offers to continue it.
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

    final p = context.palette;
    final isCompact =
        breakpointForWidth(MediaQuery.sizeOf(context).width) == Breakpoint.xs;

    // The page has its final layout from the first frame: before the game
    // starts (one frame later) the turn line and the board are just empty.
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
        child: Material(
          color: p.bg,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.column,
                ),
                child: Column(
                  children: [
                    _TopLine(onPause: () => unawaited(_openMenu())),
                    Expanded(
                      child: Padding(
                        // Smaller margins on phones keep cells closer to 48dp.
                        padding: EdgeInsets.all(
                          isCompact
                              ? AppDimensions.paddingS
                              : AppDimensions.gridPadding,
                        ),
                        child: GameGrid(isPaused: _isMenuOpen),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _undo() => ref.read(gameProvider.notifier).undo();
}

/// Pause at the start, whose turn it is in the middle, undo at the end. One
/// fixed-height line: nothing in it moves when the turn changes.
class _TopLine extends StatelessWidget {
  const _TopLine({required this.onPause});

  final VoidCallback onPause;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: AppDimensions.headerHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingS),
        child: Row(
          children: [
            GlyphButton(
              glyph: Glyph.pause,
              label: l10n.pauseGame,
              onTap: onPause,
            ),
            const Expanded(child: _TurnLine()),
            const _UndoButton(),
          ],
        ),
      ),
    );
  }
}

/// The player whose turn it is: a colour dot and their name, or that the
/// computer is thinking. A single line that fills its place in the top line
/// whatever it says, announced to screen readers on every change.
class _TurnLine extends ConsumerWidget {
  const _TurnLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(
      gameProvider.select((game) => game?.currentPlayer),
    );
    final p = context.palette;
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      liveRegion: true,
      label: switch (player) {
        null => null,
        Player(isAI: true) => l10n.computerThinking,
        Player(:final name) => l10n.playerTurn(name),
      },
      excludeSemantics: true,
      child: Center(
        child: player == null
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: AppDimensions.playerIndicatorSize,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color(player.color),
                        shape: BoxShape.circle,
                        // Default width: 1dp, AppDimensions.orbOutlineWidth.
                        border: Border.all(color: orbOutlineColor(p)),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.paddingS),
                  Flexible(
                    child: Text(
                      player.isAI ? l10n.computerThinking : player.name,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.title.copyWith(color: p.fg),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Undo; disabled while a move runs (the computer's included), and when
/// there is nothing to take back.
class _UndoButton extends ConsumerWidget {
  const _UndoButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Undo availability changes with every move, so watch the whole state;
    // only this button rebuilds.
    final game = ref.watch(gameProvider);
    final notifier = ref.read(gameProvider.notifier);
    final enabled =
        game != null &&
        !game.isProcessing &&
        !game.isGameOver &&
        notifier.canUndo;

    return GlyphButton(
      glyph: Glyph.undo,
      label: AppLocalizations.of(context)!.undoMove,
      onTap: enabled ? notifier.undo : null,
    );
  }
}
