import 'dart:math';

import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';

/// A strategic AI that scores the board after each candidate move.
///
/// It looks one move ahead with a heuristic rather than searching deeper:
/// chain reactions make the tree explode, and the deeper tiers cover that.
class StrategicStrategy extends AIStrategy {
  const StrategicStrategy(super.rules);

  // 75% chance to play the "best" move, 25% chance to play randomly.
  // This simulates human error and prevents the AI from being perfectly ruthless.
  static const double _difficultyFactor = 0.75;

  // Random noise added to each move's score, in points. Moves scoring within
  // this range of each other are interchangeable, which keeps play organic.
  static const double _jitter = 2;

  static const double _winScore = 10000;

  @override
  Point<int> getMove(GameState state, Player player, Random random) {
    final validMoves = requireValidMoves(state, player);

    // Simulate human error.
    if (random.nextDouble() > _difficultyFactor) {
      return pickRandom(validMoves, random);
    }

    final best = BestMoves();
    for (final move in validMoves) {
      best.offer(
        move,
        _evaluateMove(state, move, player) + random.nextDouble() * _jitter,
      );
    }
    return best.pick(random);
  }

  double _evaluateMove(GameState state, Point<int> move, Player player) {
    final after = rules.simulateMove(state, move);

    // A. Win condition (highest priority).
    if (after.isGameOver) {
      return after.winner?.id == player.id ? _winScore : -_winScore;
    }

    // B. Material difference (my orbs and cells minus the enemies').
    var myAtoms = 0;
    var enemyAtoms = 0;
    var myCells = 0;
    var enemyCells = 0;

    for (final row in after.grid) {
      for (final cell in row) {
        if (cell.ownerId == player.id) {
          myAtoms += cell.atomCount;
          myCells++;
        } else if (cell.ownerId != null) {
          enemyAtoms += cell.atomCount;
          enemyCells++;
        }
      }
    }

    var score = (myAtoms - enemyAtoms) * 1.5 + (myCells - enemyCells) * 1.0;

    // C. Chain reaction bonus: cells captured by this move.
    final capturedCells = myCells - state.cellCountForPlayer(player.id);
    if (capturedCells > 0) score += capturedCells * 5.0;

    // D. Vulnerability penalty: each of our cells next to a primed enemy cell,
    // which can explode on their turn and capture ours.
    for (var y = 0; y < after.rows; y++) {
      for (var x = 0; x < after.cols; x++) {
        if (after.grid[y][x].ownerId != player.id) continue;
        for (final n in rules.getNeighbors(x, y, after.rows, after.cols)) {
          final neighbor = after.grid[n.y][n.x];
          if (neighbor.ownerId != null &&
              neighbor.ownerId != player.id &&
              neighbor.atomCount >= neighbor.capacity) {
            score -= 5.0;
          }
        }
      }
    }

    // E. Corners and edges are harder to capture (tie-breakers).
    final onVerticalEdge = move.y == 0 || move.y == state.rows - 1;
    final onHorizontalEdge = move.x == 0 || move.x == state.cols - 1;
    if (onVerticalEdge && onHorizontalEdge) {
      score += 2.0;
    } else if (onVerticalEdge || onHorizontalEdge) {
      score += 1.0;
    }

    return score;
  }
}
