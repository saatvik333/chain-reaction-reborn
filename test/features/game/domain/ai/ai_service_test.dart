import 'dart:math';

import 'package:chain_reaction/core/errors/domain_exceptions.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_service.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/extreme_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/god_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/greedy_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/random_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/strategic_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

/// A strategy that breaks in a way nobody planned for.
class _BrokenStrategy extends AIStrategy {
  const _BrokenStrategy(super.rules);

  @override
  Point<int> getMove(GameState state, Player player, Random random) =>
      throw StateError('boom');
}

/// A strategy that reports that there is nothing to play.
class _NoMoveStrategy extends AIStrategy {
  const _NoMoveStrategy(super.rules);

  @override
  Point<int> getMove(GameState state, Player player, Random random) =>
      throw const AIException('No valid moves');
}

/// [state] with its current player replaced by an AI of [difficulty].
GameState withAI(GameState state, AIDifficulty? difficulty) {
  final players = [...state.players];
  final current = state.currentPlayer;
  players[state.currentPlayerIndex] = Player(
    id: current.id,
    name: current.name,
    color: current.color,
    type: PlayerType.ai,
    difficulty: difficulty,
  );
  return state.copyWith(players: players);
}

void main() {
  const rules = GameRules();

  group('strategyFor', () {
    test('maps each difficulty to its strategy', () {
      expect(strategyFor(AIDifficulty.easy, rules), isA<RandomStrategy>());
      expect(strategyFor(AIDifficulty.medium, rules), isA<GreedyStrategy>());
      expect(strategyFor(AIDifficulty.hard, rules), isA<StrategicStrategy>());
      expect(strategyFor(AIDifficulty.extreme, rules), isA<ExtremeStrategy>());
      expect(strategyFor(AIDifficulty.god, rules), isA<GodStrategy>());
    });

    test('plays greedy without a difficulty', () {
      expect(strategyFor(null, rules), isA<GreedyStrategy>());
    });
  });

  group('moveWithFallback', () {
    final state = boardState(['1a 1b', '. .']);
    final player = state.currentPlayer;

    test('plays a random legal move when the strategy fails', () {
      for (var seed = 0; seed < 20; seed++) {
        final move = moveWithFallback(
          const _BrokenStrategy(rules),
          state,
          player,
          Random(seed),
        );
        expect(rules.getValidMoves(state, player.id), contains(move));
      }
    });

    test('does not hide that there is no move to make', () {
      expect(
        () => moveWithFallback(
          const _NoMoveStrategy(rules),
          state,
          player,
          Random(0),
        ),
        throwsA(isA<AIException>()),
      );
    });

    test('still throws AIException when the fallback has no move either', () {
      final stuck = boardState(['1b 1b', '1b 1b']);

      expect(
        () => moveWithFallback(
          const _BrokenStrategy(rules),
          stuck,
          stuck.currentPlayer,
          Random(0),
        ),
        throwsA(isA<AIException>()),
      );
    });

    test('uses the strategy when it works', () {
      final winning = boardState(['1a 1b .', '. . .']);

      final move = moveWithFallback(
        const ExtremeStrategy(rules),
        winning,
        winning.currentPlayer,
        Random(0),
      );

      expect(move, const Point(0, 0));
    });
  });

  group('stableHash', () {
    test('has the same value on every platform', () {
      // Spelled out so a platform-dependent hash cannot pass: 'p' is 112 and
      // '1' is 49, so 112 * 31 + 49.
      expect(stableHash('p1'), 3521);
      expect(stableHash(''), 0);
    });

    test('tells ids apart', () {
      expect(stableHash('p1'), isNot(stableHash('p2')));
    });
  });

  group('AIService', () {
    final service = AIService(rules);
    final midGame = randomGame(seed: 3, playerCount: 2)[9];

    test('plays a legal move for every difficulty', () async {
      for (final difficulty in [...AIDifficulty.values, null]) {
        final state = withAI(midGame, difficulty);

        final move = await service.getMove(state, state.currentPlayer);

        expect(
          rules.getValidMoves(state, state.currentPlayer.id),
          contains(move),
          reason: '$difficulty',
        );
      }
    });

    test('plays the same move for the same position', () async {
      final state = withAI(midGame, AIDifficulty.medium);

      final first = await service.getMove(state, state.currentPlayer);
      final second = await service.getMove(state, state.currentPlayer);

      expect(second, first);
    });

    test('throws AIException when the game is over', () async {
      final state = withAI(midGame, AIDifficulty.easy).copyWith(
        isGameOver: true,
      );

      await expectLater(
        service.getMove(state, state.currentPlayer),
        throwsA(isA<AIException>()),
      );
    });

    test('throws AIException when the player has no legal move', () async {
      final state = withAI(boardState(['1b 1b', '1b 1b']), AIDifficulty.god);

      await expectLater(
        service.getMove(state, state.currentPlayer),
        throwsA(isA<AIException>()),
      );
    });
  });
}
