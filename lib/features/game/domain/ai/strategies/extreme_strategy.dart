import 'dart:math';

import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:flutter/foundation.dart';

/// An "Extreme" AI that uses minimax (depth 2) with alpha-beta pruning.
///
/// It simulates its own move, then anticipates the next player's best reply.
class ExtremeStrategy extends AIStrategy {
  const ExtremeStrategy(super.rules);

  static const double _winScore = 10000;

  @override
  Point<int> getMove(GameState state, Player player, Random random) {
    final validMoves = requireValidMoves(state, player);
    if (validMoves.length == 1) return validMoves.first;

    final best = BestMoves();
    for (final move in validMoves) {
      final score = scoreMove(state, move, player, alpha: best.score);
      // An immediate win cannot be beaten.
      if (score == double.infinity) return move;
      best.offer(move, score);
    }
    return best.pick(random);
  }

  /// The minimax value of [move] for [player]: the worst board they can be
  /// left with after the next player's best reply. Positive infinity means the
  /// move wins on the spot.
  ///
  /// [alpha] is the value of the best move found so far. A reply that proves
  /// [move] is strictly worse stops the search early and the returned value
  /// is then only an upper bound below [alpha]. Moves equal to [alpha] are
  /// always scored exactly, so equal moves are real ties. With the default
  /// there is no pruning and the value is exact.
  @visibleForTesting
  double scoreMove(
    GameState state,
    Point<int> move,
    Player player, {
    double alpha = double.negativeInfinity,
  }) {
    final afterMove = rules.simulateMove(state, move);
    if (afterMove.isGameOver) {
      return afterMove.winner?.id == player.id
          ? double.infinity
          : double.negativeInfinity;
    }

    final opponent = afterMove.currentPlayer;
    var worst = double.infinity;
    for (final reply in rules.getValidMoves(afterMove, opponent.id)) {
      final score = _evaluate(rules.simulateMove(afterMove, reply), player);
      if (score < worst) worst = score;

      // Cannot get worse, or strictly worse than a move already known.
      if (worst == double.negativeInfinity || worst < alpha) break;
    }
    return worst;
  }

  double _evaluate(GameState state, Player player) {
    if (state.isGameOver) {
      return state.winner?.id == player.id
          ? _winScore
          : double.negativeInfinity;
    }

    var myAtoms = 0;
    var enemyAtoms = 0;
    var myCells = 0;
    var enemyCells = 0;
    var myThreats = 0;

    for (final row in state.grid) {
      for (final cell in row) {
        if (cell.ownerId == player.id) {
          myAtoms += cell.atomCount;
          myCells++;
          if (cell.atomCount == cell.capacity) myThreats++;
        } else if (cell.ownerId != null) {
          enemyAtoms += cell.atomCount;
          enemyCells++;
        }
      }
    }
    if (myCells == 0) return double.negativeInfinity;

    return (myAtoms - enemyAtoms) * 2.0 +
        (myCells - enemyCells) * 5.0 +
        myThreats * 1.0;
  }
}
