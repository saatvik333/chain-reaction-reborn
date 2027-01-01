import 'dart:developer';
import 'dart:math' hide log;

import 'package:chain_reaction/core/errors/domain_exceptions.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/extreme_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/god_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/greedy_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/random_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/strategic_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter/foundation.dart';

/// Everything a background isolate needs to choose a move. Plain data only:
/// no closures, no providers.
class AIComputeParams {
  AIComputeParams(this.state, this.player, this.rules, this.seed);
  final GameState state;
  final Player player;
  final GameRules rules;
  final int seed;
}

/// The strategy playing [difficulty]; a player without one plays greedy.
AIStrategy strategyFor(AIDifficulty? difficulty, GameRules rules) {
  return switch (difficulty) {
    AIDifficulty.easy => RandomStrategy(rules),
    AIDifficulty.medium || null => GreedyStrategy(rules),
    AIDifficulty.hard => StrategicStrategy(rules),
    AIDifficulty.extreme => ExtremeStrategy(rules),
    AIDifficulty.god => GodStrategy(rules),
  };
}

/// The move [strategy] picks for [player].
///
/// If the strategy fails unexpectedly the AI still plays: a random legal move
/// replaces it. When there is no legal move at all the [AIException] is
/// rethrown, since no fallback can help.
Point<int> moveWithFallback(
  AIStrategy strategy,
  GameState state,
  Player player,
  Random random,
) {
  try {
    return strategy.getMove(state, player, random);
  } on AIException {
    rethrow;
  } on Object catch (error, stackTrace) {
    log(
      '${strategy.runtimeType} failed, playing a random move',
      name: 'AIService',
      error: error,
      stackTrace: stackTrace,
    );
    return RandomStrategy(strategy.rules).getMove(state, player, random);
  }
}

/// Seed component for a player id that is the same on every platform.
///
/// `String.hashCode` is not: the Dart VM and the web compilers disagree. The
/// 31-multiplier polynomial stays below 2^36 before it is masked, so it is
/// exact in JavaScript doubles as well.
@visibleForTesting
int stableHash(String text) {
  var hash = 0;
  for (final unit in text.codeUnits) {
    hash = (hash * 31 + unit) & 0x7fffffff;
  }
  return hash;
}

Future<Point<int>> _computeMove(AIComputeParams params) async {
  final random = Random(params.seed);

  // Answer after a varying pause so the AI does not reply instantly.
  await Future<void>.delayed(Duration(milliseconds: 300 + random.nextInt(401)));

  return moveWithFallback(
    strategyFor(params.player.difficulty, params.rules),
    params.state,
    params.player,
    random,
  );
}

class AIService {
  AIService(this._rules);
  final GameRules _rules;

  /// The move [player], the current player of [state], should play.
  ///
  /// Throws [AIException] if the game is over or [player] has no legal move.
  /// The same state and player always give the same move.
  Future<Point<int>> getMove(GameState state, Player player) async {
    if (state.isGameOver) throw const AIException('Game is already over');

    // Each move of a game gets a different but reproducible seed.
    final seed =
        state.totalMoves * 31 + state.turnCount * 17 + stableHash(player.id);

    try {
      // Offload the search to a background isolate.
      return await compute(
        _computeMove,
        AIComputeParams(state, player, _rules, seed),
      );
    } on AIException {
      rethrow;
    } on Object catch (error, stackTrace) {
      Error.throwWithStackTrace(
        AIException('AI computation failed: $error'),
        stackTrace,
      );
    }
  }
}
