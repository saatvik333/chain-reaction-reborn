import 'dart:math';

import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';

/// Takes explosions when it can, otherwise plays safe and reinforces itself.
class GreedyStrategy extends AIStrategy {
  const GreedyStrategy(super.rules);

  @override
  Point<int> getMove(GameState state, Player player, Random random) {
    final validMoves = requireValidMoves(state, player);

    // 1. Critical attack: a move that explodes immediately.
    final explodingMoves = validMoves.where((move) {
      final cell = state.grid[move.y][move.x];
      return cell.atomCount == cell.capacity;
    }).toList();
    if (explodingMoves.isNotEmpty) return pickRandom(explodingMoves, random);

    // 2. Safe moves: not next to an enemy cell about to explode, which would
    // capture the new orb. If every move is dangerous, any will do.
    final safeMoves = validMoves
        .where((move) => !_isNextToPrimedEnemy(state, move, player))
        .toList();
    final candidateMoves = safeMoves.isNotEmpty ? safeMoves : validMoves;

    // 3. Reinforcement: add to our own cells to reach critical mass sooner.
    final reinforcementMoves = candidateMoves
        .where((m) => state.grid[m.y][m.x].ownerId == player.id)
        .toList();
    if (reinforcementMoves.isNotEmpty) {
      return pickRandom(reinforcementMoves, random);
    }

    // 4. Otherwise a random candidate.
    return pickRandom(candidateMoves, random);
  }

  bool _isNextToPrimedEnemy(GameState state, Point<int> move, Player player) {
    for (final n in rules.getNeighbors(
      move.x,
      move.y,
      state.rows,
      state.cols,
    )) {
      final cell = state.grid[n.y][n.x];
      // A primed enemy cell explodes on its owner's next move.
      if (cell.ownerId != null &&
          cell.ownerId != player.id &&
          cell.atomCount >= cell.capacity) {
        return true;
      }
    }
    return false;
  }
}
