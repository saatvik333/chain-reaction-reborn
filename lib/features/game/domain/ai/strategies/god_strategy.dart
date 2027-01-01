import 'dart:math';

import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:flutter/foundation.dart';

/// Strongest AI tier.
///
/// Uses depth-limited minimax with alpha-beta pruning and score-based move
/// ordering for high tactical strength.
class GodStrategy extends AIStrategy {
  const GodStrategy(super.rules);

  static const double _winScore = 100000;

  static const int _minDepth = 2;
  static const int _maxDepth = 3;

  /// Roughly the number of positions a search may visit before it gets too
  /// slow for a turn: 20 moves per side at depth 3.
  static const int _searchBudget = 8000;

  @override
  Point<int> getMove(GameState state, Player player, Random random) {
    final validMoves = requireValidMoves(state, player);
    if (validMoves.length == 1) return validMoves.first;

    final depth = _chooseDepth(state);
    final best = BestMoves();
    for (final candidate in _orderedMoves(state, validMoves, player.id, true)) {
      // Always take an immediate win.
      if (candidate.state.isGameOver &&
          candidate.state.winner?.id == player.id) {
        return candidate.move;
      }
      best.offer(
        candidate.move,
        _score(candidate, player.id, depth - 1, best.score, double.infinity),
      );
    }
    return best.pick(random);
  }

  /// The exact search value of every legal move of [player], without pruning
  /// across moves.
  @visibleForTesting
  Map<Point<int>, double> rootScores(GameState state, Player player) {
    final moves = requireValidMoves(state, player);
    final depth = _chooseDepth(state);
    return {
      for (final candidate in _orderedMoves(state, moves, player.id, true))
        candidate.move: _score(
          candidate,
          player.id,
          depth - 1,
          double.negativeInfinity,
          double.infinity,
        ),
    };
  }

  /// Search depth in moves: deeper when few moves are available, so the
  /// expected number of positions stays within [_searchBudget].
  ///
  /// The branching factor is the average number of legal moves per player
  /// still in the game, the empty cells plus their share of the occupied
  /// ones, not just the mover's.
  int _chooseDepth(GameState state) {
    var empty = 0;
    final occupied = <String, int>{};
    for (final row in state.grid) {
      for (final cell in row) {
        final owner = cell.ownerId;
        if (owner == null) {
          empty++;
        } else {
          occupied[owner] = (occupied[owner] ?? 0) + 1;
        }
      }
    }
    final players = max(occupied.length, 1);
    final branching =
        empty + occupied.values.fold(0, (a, b) => a + b) / players;

    var depth = _minDepth;
    while (depth < _maxDepth && pow(branching, depth + 1) <= _searchBudget) {
      depth++;
    }
    return depth;
  }

  /// Value for [aiId] of the position after [candidate] was played, with
  /// [depth] more moves to look ahead, inside the window ([alpha], [beta]).
  ///
  /// Pruning only cuts on strictly worse values, so a value inside the window,
  /// including one equal to [alpha], is exact.
  double _score(
    _Candidate candidate,
    String aiId,
    int depth,
    double alpha,
    double beta,
  ) {
    final after = candidate.state;
    if (after.isGameOver) {
      return after.winner?.id == aiId ? _winScore + depth : -_winScore - depth;
    }
    // The leaf value was already computed when the moves were ordered.
    if (depth <= 0) return candidate.score;
    if (after.cellCountForPlayer(aiId) == 0) return -_winScore - depth;

    final mover = after.currentPlayer;
    final maximizing = mover.id == aiId;
    final children = _orderedMoves(
      after,
      rules.getValidMoves(after, mover.id),
      aiId,
      maximizing,
    );

    var value = maximizing ? double.negativeInfinity : double.infinity;
    var lower = alpha;
    var upper = beta;
    for (final child in children) {
      final score = _score(child, aiId, depth - 1, lower, upper);
      if (maximizing) {
        value = max(value, score);
        lower = max(lower, value);
      } else {
        value = min(value, score);
        upper = min(upper, value);
      }
      if (lower > upper) break;
    }
    return value;
  }

  double _evaluate(GameState state, String aiId) {
    if (state.isGameOver) {
      return state.winner?.id == aiId ? _winScore : -_winScore;
    }

    var myAtoms = 0;
    var enemyAtoms = 0;
    var myCells = 0;
    var enemyCells = 0;
    var myPrimed = 0;
    var enemyPrimed = 0;
    var vulnerableCells = 0;

    for (var y = 0; y < state.rows; y++) {
      for (var x = 0; x < state.cols; x++) {
        final cell = state.grid[y][x];
        if (cell.ownerId == aiId) {
          myAtoms += cell.atomCount;
          myCells++;
          if (cell.atomCount >= cell.capacity) myPrimed++;

          for (final n in rules.getNeighbors(x, y, state.rows, state.cols)) {
            final neighbor = state.grid[n.y][n.x];
            if (neighbor.ownerId != null &&
                neighbor.ownerId != aiId &&
                neighbor.atomCount >= neighbor.capacity) {
              vulnerableCells++;
              break;
            }
          }
        } else if (cell.ownerId != null) {
          enemyAtoms += cell.atomCount;
          enemyCells++;
          if (cell.atomCount >= cell.capacity) enemyPrimed++;
        }
      }
    }
    if (myCells == 0) return -_winScore;

    return (myCells - enemyCells) * 8.0 +
        (myAtoms - enemyAtoms) * 2.0 +
        (myPrimed - enemyPrimed) * 3.0 -
        vulnerableCells * 5.0;
  }

  /// Every move of the current player in [state], simulated and scored, best
  /// first for the side that is [maximizing]. Ties fall back to board order so
  /// the search is deterministic.
  List<_Candidate> _orderedMoves(
    GameState state,
    List<Point<int>> moves,
    String aiId,
    bool maximizing,
  ) {
    return <_Candidate>[
      for (final move in moves)
        _scored(rules.simulateMove(state, move), move, aiId),
    ]..sort((a, b) {
      final byScore = maximizing
          ? b.score.compareTo(a.score)
          : a.score.compareTo(b.score);
      if (byScore != 0) return byScore;
      if (a.move.y != b.move.y) return a.move.y.compareTo(b.move.y);
      return a.move.x.compareTo(b.move.x);
    });
  }

  _Candidate _scored(GameState after, Point<int> move, String aiId) =>
      _Candidate(move: move, state: after, score: _evaluate(after, aiId));
}

class _Candidate {
  const _Candidate({
    required this.move,
    required this.state,
    required this.score,
  });

  final Point<int> move;

  /// The position after [move], with the turn already advanced.
  final GameState state;

  /// Heuristic value of [state] for the AI player.
  final double score;
}
