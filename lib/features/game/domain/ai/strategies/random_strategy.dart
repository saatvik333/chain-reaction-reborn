import 'dart:math';

import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';

/// Plays a uniformly random legal move.
class RandomStrategy extends AIStrategy {
  const RandomStrategy(super.rules);

  @override
  Point<int> getMove(GameState state, Player player, Random random) {
    return pickRandom(requireValidMoves(state, player), random);
  }
}
