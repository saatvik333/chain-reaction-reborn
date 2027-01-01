import 'dart:async';
import 'dart:developer';
import 'dart:math' show Point;

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/services/haptic/haptic_service.dart';
import 'package:chain_reaction/core/theme/providers/theme_provider.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_service.dart';
import 'package:chain_reaction/features/game/domain/domain.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/domain/repositories/game_repository.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'game_state_provider.g.dart';

/// Most undo steps kept per game.
const _maxUndoSteps = 50;

const _flightDuration = Duration(milliseconds: AppDimensions.flightDurationMs);

/// Whether a human may place an orb at ([x], [y]) in [state] right now: it is
/// a human's turn, no move is running and the cell is empty or theirs.
bool canHumanPlace(GameRules rules, GameState? state, int x, int y) =>
    state != null &&
    !state.isProcessing &&
    !state.currentPlayer.isAI &&
    rules.isValidMove(state, x, y);

/// Runs one game: moves, turns, the computer player, undo, pause and the save.
///
/// The save is written at every turn boundary and deleted when the game ends.
@riverpod
class GameNotifier extends _$GameNotifier {
  late final PlaceAtomUseCase _placeAtom;
  late final GameRules _gameRules;
  late final AIService _aiService;
  late final GameRepository _gameRepository;
  late final HapticService _hapticService;

  StreamSubscription<GameState>? _move;

  /// The state before each human move, newest last. Only human turns are
  /// recorded, so undo always lands on a turn someone can play.
  final List<GameState> _history = [];

  /// Identifies the current game. Bumped whenever the game is replaced and on
  /// dispose, so async work started for an earlier game is dropped.
  int _epoch = 0;

  bool _isPaused = false;

  /// The computer's finished turn, held while the game is paused.
  void Function()? _heldAITurn;

  /// Whether chain reactions resolve without flight time (the system asks to
  /// reduce motion). Set by the game screen.
  bool reduceMotion = false;

  @override
  GameState? build() {
    _placeAtom = ref.watch(placeAtomUseCaseProvider);
    _gameRules = ref.watch(gameRulesProvider);
    _aiService = ref.watch(aiServiceProvider);
    _gameRepository = ref.watch(gameRepositoryProvider);
    _hapticService = ref.watch(hapticServiceProvider);

    ref.onDispose(() {
      _epoch++;
      _cancelMove();
    });

    return null;
  }

  /// Restores the saved game; the computer moves at once if it is its turn.
  ///
  /// Returns false, leaving the state untouched, when there is nothing to
  /// resume.
  bool loadSavedGame() {
    final saved = _gameRepository.loadGame();
    if (!isResumableGame(saved)) return false;

    _startSession();
    final game = saved!.copyWith(isProcessing: false, flyingAtoms: const []);
    state = game;
    if (game.currentPlayer.isAI) unawaited(_playAITurn());
    return true;
  }

  /// Starts a new game with [players] on the [gridSize] board
  /// (a key of `AppDimensions.gridSizes`).
  void initGame(List<Player> players, {String? gridSize}) {
    _startSession();
    final game = _gameRules.initializeGame(players, gridSize: gridSize);
    state = game;
    _beginTurn(game);
  }

  /// Discards the current game and starts over with the same players and
  /// board.
  void restart() {
    final current = state;
    if (current == null) return;
    initGame(current.players, gridSize: current.gridSizeKey);
  }

  /// Places an orb for the current human player at ([x], [y]).
  ///
  /// Ignored while paused or unless [canHumanPlace] allows it.
  void placeAtom(int x, int y) {
    final current = state;
    if (_isPaused || !canHumanPlace(_gameRules, current, x, y)) return;

    _history.add(current!);
    if (_history.length > _maxUndoSteps) _history.removeAt(0);
    _haptic(_hapticService.lightImpact);
    _runMove(current, x, y, byHuman: true);
  }

  /// Takes back the last human move, and any computer move after it.
  void undo() {
    final current = state;
    if (_isPaused ||
        current == null ||
        current.isProcessing ||
        current.isGameOver ||
        _history.isEmpty) {
      return;
    }
    final previous = _history.removeLast();
    state = previous;
    unawaited(_save(previous));
  }

  bool get canUndo => _history.isNotEmpty;

  /// Freezes the game: a running chain reaction stops at its next step and a
  /// computer move that finishes meanwhile waits for [resume].
  void pause() {
    if (_isPaused) return;
    _isPaused = true;
    _move?.pause();
  }

  /// Continues a game frozen by [pause].
  void resume() {
    if (!_isPaused) return;
    _isPaused = false;
    _move?.resume();
    final held = _heldAITurn;
    _heldAITurn = null;
    held?.call();
  }

  /// Drops everything tied to the current game and returns the new epoch.
  int _startSession() {
    _epoch++;
    _cancelMove();
    _history.clear();
    _isPaused = false;
    _heldAITurn = null;
    return _epoch;
  }

  void _runMove(GameState before, int x, int y, {required bool byHuman}) {
    _cancelMove();
    // Block input now: the stream delivers its first state asynchronously.
    state = before.copyWith(isProcessing: true);

    GameState? last;
    _move =
        _placeAtom(
          before,
          x,
          y,
          flightDuration: reduceMotion ? Duration.zero : _flightDuration,
        ).listen(
          (next) {
            final startsExplosion =
                next.flyingAtoms.isNotEmpty &&
                (last?.flyingAtoms.isEmpty ?? true);
            if (byHuman && startsExplosion) {
              _haptic(_hapticService.explosionPattern);
            }
            last = next;
            state = next;
          },
          onDone: () {
            _move = null;
            final end = last;
            if (end == null) {
              log('Move at ($x, $y) was rejected', name: 'GameNotifier');
              _abandonMove(before, byHuman: byHuman);
            } else if (end.isGameOver) {
              _endGame(byHuman: byHuman);
            } else {
              _advanceTurn(byHuman: byHuman);
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            _move = null;
            log(
              'Move at ($x, $y) failed',
              name: 'GameNotifier',
              error: error,
              stackTrace: stackTrace,
            );
            _abandonMove(before, byHuman: byHuman);
          },
          cancelOnError: true,
        );
  }

  /// Undoes a move that did not complete. A human gets their turn back; the
  /// computer's turn is skipped so the game cannot stall.
  void _abandonMove(GameState before, {required bool byHuman}) {
    if (byHuman) {
      if (_history.isNotEmpty && identical(_history.last, before)) {
        _history.removeLast();
      }
      state = before;
    } else {
      _skipAITurn(before);
    }
  }

  void _advanceTurn({required bool byHuman}) {
    final current = state;
    if (current == null || current.isGameOver) return;

    final next = _gameRules.nextTurn(current, now: DateTime.now());
    state = next;
    if (next.isGameOver) {
      _endGame(byHuman: byHuman);
    } else {
      _beginTurn(next);
    }
  }

  /// Saves [turn], a turn boundary, and lets the computer play if it is its
  /// turn.
  void _beginTurn(GameState turn) {
    unawaited(_save(turn));
    if (turn.currentPlayer.isAI) unawaited(_playAITurn());
  }

  void _endGame({required bool byHuman}) {
    unawaited(_clearSave());
    if (byHuman) _haptic(_hapticService.heavyImpact);
  }

  Future<void> _playAITurn() async {
    final turn = state;
    if (turn == null || turn.isGameOver || !turn.currentPlayer.isAI) return;

    final epoch = _epoch;
    state = turn.copyWith(isProcessing: true);

    void Function() finish;
    try {
      final move = await _aiService.getMove(turn, turn.currentPlayer);
      finish = () => _playAIMove(turn, move);
    } on Object catch (error, stackTrace) {
      log(
        'Computer move failed; skipping its turn',
        name: 'GameNotifier',
        error: error,
        stackTrace: stackTrace,
      );
      finish = () => _skipAITurn(turn);
    }

    if (!ref.mounted || epoch != _epoch) return;
    if (_isPaused) {
      _heldAITurn = finish;
    } else {
      finish();
    }
  }

  void _playAIMove(GameState turn, Point<int> move) {
    if (_gameRules.isValidMove(turn, move.x, move.y)) {
      _runMove(turn, move.x, move.y, byHuman: false);
    } else {
      log('Computer chose an invalid cell $move', name: 'GameNotifier');
      _skipAITurn(turn);
    }
  }

  void _skipAITurn(GameState turn) {
    state = turn;
    _advanceTurn(byHuman: false);
  }

  Future<void> _save(GameState turn) async {
    await _gameRepository.saveGame(turn);
    if (ref.mounted) ref.invalidate(savedGameProvider);
  }

  Future<void> _clearSave() async {
    await _gameRepository.clearGame();
    if (ref.mounted) ref.invalidate(savedGameProvider);
  }

  void _haptic(Future<void> Function() pattern) {
    if (ref.read(isHapticOnProvider)) unawaited(pattern());
  }

  void _cancelMove() {
    unawaited(_move?.cancel());
    _move = null;
  }
}
