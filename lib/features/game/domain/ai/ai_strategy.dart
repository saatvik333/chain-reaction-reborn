import 'dart:math';

import 'package:chain_reaction/core/errors/domain_exceptions.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';

/// Chooses a move for an AI player.
///
/// Strategies are synchronous and deterministic for a given [Random], so they
/// can run in a background isolate and be tested without timers. Every move
/// they return is legal: an empty cell or one the player already owns.
abstract class AIStrategy {
  const AIStrategy(this.rules);

  /// The rules every simulation goes through, shared with the game engine.
  final GameRules rules;

  /// The move [player] should play in [state].
  ///
  /// [player] must be the current player of [state]. Throws [AIException] when
  /// there is no legal move.
  Point<int> getMove(GameState state, Player player, Random random);

  /// All legal moves of [player], never empty.
  ///
  /// Throws [AIException] when [player] cannot move.
  List<Point<int>> requireValidMoves(GameState state, Player player) {
    assert(
      state.currentPlayer.id == player.id,
      'An AI strategy must move for the current player',
    );
    final moves = rules.getValidMoves(state, player.id);
    if (moves.isEmpty) throw const AIException('No valid moves');
    return moves;
  }
}

/// A uniformly random element of the non-empty [items].
T pickRandom<T>(List<T> items, Random random) =>
    items[random.nextInt(items.length)];

/// Tracks the highest-scoring moves offered so far.
///
/// Moves with exactly equal scores are all kept, so [pick] chooses between
/// them uniformly instead of favouring early or late moves.
class BestMoves {
  final List<Point<int>> _moves = [];
  double _score = double.negativeInfinity;

  /// The best score offered so far, negative infinity when none.
  double get score => _score;

  /// Records [move] if [score] is at least as good as the best so far.
  void offer(Point<int> move, double score) {
    if (score > _score) {
      _score = score;
      _moves
        ..clear()
        ..add(move);
    } else if (score == _score) {
      _moves.add(move);
    }
  }

  /// One of the best moves, chosen uniformly. Needs at least one offer.
  Point<int> pick(Random random) => pickRandom(_moves, random);
}
