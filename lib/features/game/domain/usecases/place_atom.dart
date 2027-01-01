import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/entities.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';

/// Use case for placing an orb on the grid.
///
/// Returns a Stream of GameState updates to animate chain reactions.
class PlaceAtomUseCase {
  const PlaceAtomUseCase(
    this._rules, {
    this._clock = DateTime.now,
  });

  final GameRules _rules;

  /// Source of the end time stamped on a finished game.
  final DateTime Function() _clock;

  /// Places an orb for the current player at ([x], [y]).
  ///
  /// Emits the board with the orb placed, then for every explosion wave a state
  /// with the exploded cells emptied and their orbs in `flyingAtoms`, waits
  /// [flightDuration] (no timer at all when it is zero), and emits the board
  /// with the orbs landed. The chain stops as soon as one player owns the
  /// board; that last state has `isGameOver` and `winner` set.
  ///
  /// The stream is empty if the move is invalid.
  Stream<GameState> call(
    GameState state,
    int x,
    int y, {
    Duration flightDuration = const Duration(
      milliseconds: AppDimensions.flightDurationMs,
    ),
  }) async* {
    if (!_rules.isValidMove(state, x, y)) return;

    final player = state.currentPlayer;
    final working = state.copyWith(
      grid: _rules.placeOrb(state.grid, x, y, player.id),
      isProcessing: true,
      totalMoves: state.totalMoves + 1,
    );
    yield working;

    var grid = working.grid;
    for (var waveIndex = 0; ; waveIndex++) {
      final wave = _rules.explodeWave(grid, playerId: player.id);
      if (wave == null) return;

      yield working.copyWith(
        grid: wave.departed,
        flyingAtoms: _flyingAtoms(working, wave, waveIndex),
      );
      if (flightDuration > Duration.zero) {
        await Future<void>.delayed(flightDuration);
      }

      grid = wave.landed;
      final landed = working.copyWith(grid: grid, flyingAtoms: const []);

      // A win ends the chain; the opening round cannot produce one.
      final winnerId = state.isOpeningRound ? null : _rules.soleOwnerId(grid);
      if (winnerId != null) {
        yield landed.copyWith(
          winner: state.players.firstWhere((p) => p.id == winnerId),
          isGameOver: true,
          isProcessing: false,
          endTime: _clock(),
        );
        return;
      }

      yield landed;
    }
  }

  /// The orbs launched by [wave]; ids are unique within a move because they
  /// carry the wave index.
  List<FlyingAtom> _flyingAtoms(
    GameState state,
    ExplosionWave wave,
    int waveIndex,
  ) {
    final color = state.currentPlayer.color;
    return [
      for (var i = 0; i < wave.sources.length; i++)
        for (var k = 0; k < wave.targets[i].length; k++)
          FlyingAtom(
            id:
                'fly_${state.totalMoves}_${waveIndex}_'
                '${wave.sources[i].x}_${wave.sources[i].y}_$k',
            fromX: wave.sources[i].x,
            fromY: wave.sources[i].y,
            toX: wave.targets[i][k].x,
            toY: wave.targets[i][k].y,
            color: color,
          ),
    ];
  }
}
