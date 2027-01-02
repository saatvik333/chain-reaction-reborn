import 'dart:async';

import 'package:chain_reaction/core/theme/palette_derive.dart';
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
/// screen after a brief settle beat when it ends.
class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.args, super.key});
  final GameRouteArgs args;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen>
    with WidgetsBindingObserver {
  bool _isMenuOpen = false;
  bool _isShowingWinner = false;
  Timer? _winnerTimer;

  static const Duration _winnerSettle = Duration(milliseconds: 650);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
  void dispose() {
    _winnerTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final notifier = ref.read(gameProvider.notifier);
    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        notifier.pause();
      case AppLifecycleState.resumed:
        if (!_isMenuOpen && !_isShowingWinner) notifier.resume();
      case AppLifecycleState.detached:
        break;
    }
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
    final delay = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : _winnerSettle;
    if (delay == Duration.zero) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.pushReplacementNamed(AppRouteNames.winner, extra: args);
        }
      });
    } else {
      _winnerTimer?.cancel();
      _winnerTimer = Timer(delay, () {
        if (mounted) {
          context.pushReplacementNamed(AppRouteNames.winner, extra: args);
        }
      });
    }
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
      case PauseMenuAction.settings:
        await context.pushNamed(AppRouteNames.settings);
        if (!mounted) return;
        notifier.resume();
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
          const SingleActivator(LogicalKeyboardKey.keyP): () =>
              unawaited(_openMenu()),
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              unawaited(_openMenu()),
        },
        child: HairlineSurface(
          child: Column(
            children: [
              _GameTopBar(onPause: () => unawaited(_openMenu())),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HairlineTokens.pad,
                    HairlineTokens.gap,
                    HairlineTokens.pad,
                    HairlineTokens.pad,
                  ),
                  child: GameGrid(isPaused: _isMenuOpen),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _undo() => ref.read(gameProvider.notifier).undo();
}

/// Gemini-style single 56 dp top bar: `Pause` | compact live turn + orb pill |
/// contextual `Undo` (zero bottom chrome, reclaiming ~88 dp for the board).
class _GameTopBar extends ConsumerWidget {
  const _GameTopBar({required this.onPause});

  final VoidCallback onPause;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final theme = ref.watch(themeProvider);
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(gameProvider.notifier);
    final canUndo =
        game != null &&
        !game.isProcessing &&
        !game.isGameOver &&
        notifier.canUndo;
    final player = game?.currentPlayer;
    final seatIndex = game == null || player == null
        ? 1
        : game.players.indexOf(player) + 1;
    final showSeat =
        game != null &&
        (game.players.length >= 3 || MediaQuery.highContrastOf(context));
    final color = player == null
        ? context.hairline.line
        : theme.getPlayerColor(seatIndex);
    final orbCount = game == null || player == null
        ? 0
        : game.grid
              .expand((r) => r)
              .where((c) => c.ownerId == player.id)
              .fold<int>(0, (sum, c) => sum + c.atomCount);

    final turnLabel = switch (player) {
      null => l10n.gameBoardLabel,
      Player(isAI: true) => l10n.computerThinking,
      Player(:final name) => l10n.playerTurn(name),
    };
    final p = context.hairline;
    final badgeText = switch (player) {
      null => '—',
      Player(isAI: true) => l10n.computerThinking,
      Player(:final name) => orbCount > 0 ? '$name · $orbCount' : name,
    };

    return HairlineTopBar(
      leading: HairlineTopBarButton(
        icon: const HairlinePauseIcon(),
        label: l10n.pauseGame,
        onTap: onPause,
      ),
      center: Semantics(
        liveRegion: true,
        label: orbCount > 0 && player != null && !player.isAI
            ? '$turnLabel, $orbCount'
            : turnLabel,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(
            horizontal: HairlineTokens.pad - 2,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.controlBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 18,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: orbOutlineColor(p)),
                  ),
                  child: showSeat
                      ? Center(
                          child: Text(
                            '$seatIndex',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              height: 1,
                              color: color.computeLuminance() > 0.35
                                  ? Colors.black
                                  : Colors.white,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: HairlineTokens.gap),
              Flexible(
                child: HairlineFitText(
                  badgeText,
                  style: HairlineType.control.copyWith(
                    fontSize: context.hairlineSp(HairlineTokens.control),
                    color: game?.isProcessing ?? false ? p.dim : p.fg,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      trailing: HairlineTopBarButton(
        icon: const HairlineUndoIcon(),
        label: l10n.undoMove,
        onTap: canUndo ? notifier.undo : null,
        state: canUndo ? HairlineUiState.idle : HairlineUiState.disabled,
      ),
    );
  }
}
