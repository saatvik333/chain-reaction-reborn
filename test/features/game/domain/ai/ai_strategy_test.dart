import 'dart:math';

import 'package:chain_reaction/core/errors/domain_exceptions.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/extreme_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/god_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/greedy_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/random_strategy.dart';
import 'package:chain_reaction/features/game/domain/ai/strategies/strategic_strategy.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

void main() {
  const rules = GameRules();

  final strategies = <String, AIStrategy>{
    'random': const RandomStrategy(rules),
    'greedy': const GreedyStrategy(rules),
    'strategic': const StrategicStrategy(rules),
    'extreme': const ExtremeStrategy(rules),
    'god': const GodStrategy(rules),
  };

  /// Positions from random games, every [step]th one from [from] on.
  List<GameState> positions({
    required int playerCount,
    required int seeds,
    int from = 0,
    int step = 1,
  }) {
    return [
      for (var seed = 0; seed < seeds; seed++)
        for (final (i, p) in randomGame(
          seed: seed,
          playerCount: playerCount,
        ).indexed)
          if (i >= from && (i - from) % step == 0) p,
    ];
  }

  Point<int> move(AIStrategy strategy, GameState state, [int seed = 0]) =>
      strategy.getMove(state, state.currentPlayer, Random(seed));

  for (final MapEntry(key: name, value: strategy) in strategies.entries) {
    group('$name strategy', () {
      test('plays a legal move from an empty board', () {
        for (final playerCount in [2, 3]) {
          final state = rules.initializeGame(
            createTestPlayers(playerCount),
            gridSize: 'x_small',
            startTime: testStartTime,
          );
          final chosen = move(strategy, state);
          expect(rules.isValidMove(state, chosen.x, chosen.y), isTrue);
        }
      });

      test('only ever plays legal moves', () {
        final sample = [
          ...positions(playerCount: 2, seeds: 3, from: 3, step: 9),
          ...positions(playerCount: 3, seeds: 3, from: 3, step: 9),
        ];
        expect(sample.length, greaterThan(6));

        for (final state in sample) {
          final chosen = move(strategy, state, state.totalMoves);
          expect(
            rules.getValidMoves(state, state.currentPlayer.id),
            contains(chosen),
            reason: 'turn ${state.turnCount}: $chosen',
          );
        }
      });

      test('throws when the player has no legal move', () {
        final state = boardState(['1b 1b', '1b 1b']);

        expect(() => move(strategy, state), throwsA(isA<AIException>()));
      });

      test('takes the only legal move', () {
        final state = boardState(['1b 1b', '1b .']);

        expect(move(strategy, state), const Point(1, 1));
      });

      test('plays the same move for the same seed', () {
        final state = randomGame(seed: 4, playerCount: 2)[12];

        expect(move(strategy, state, 99), move(strategy, state, 99));
      });

      test('does not change the state it is given', () {
        final state = randomGame(seed: 4, playerCount: 2)[12];
        final before = layoutOf(state.grid);

        move(strategy, state);

        expect(layoutOf(state.grid), before);
      });
    });
  }

  group('strategies that look for explosions', () {
    // Placing at (0,0) explodes into p2's only cell and wins the game.
    final winning = boardState(['1a 1b .', '. . .']);

    for (final name in ['greedy', 'extreme', 'god']) {
      test('$name takes an immediate win', () {
        for (var seed = 0; seed < 10; seed++) {
          expect(move(strategies[name]!, winning, seed), const Point(0, 0));
        }
      });
    }
  });

  group('extreme strategy', () {
    const extreme = ExtremeStrategy(rules);

    test('avoids a move the next player punishes, whatever the tie-break', () {
      // Regression: pruning on `<=` treated a partly searched reply as a
      // tie, and a coin flip then swapped a worse move in. The move chosen
      // must always have the best exact value.
      final sample = positions(playerCount: 2, seeds: 12, from: 4, step: 3);
      expect(sample.length, greaterThan(40));

      for (final state in sample) {
        final player = state.currentPlayer;
        final scores = {
          for (final m in rules.getValidMoves(state, player.id))
            m: extreme.scoreMove(state, m, player),
        };
        final best = scores.values.reduce(max);

        for (var seed = 0; seed < 3; seed++) {
          final chosen = move(extreme, state, seed);
          expect(
            scores[chosen],
            best,
            reason: 'turn ${state.turnCount}, seed $seed picked $chosen',
          );
        }
      }
    });

    test('chooses uniformly between equally good moves', () {
      // All four corners of a 2 by 2 board are the same by symmetry.
      final state = createTestState(rows: 2, cols: 2);
      final counts = <Point<int>, int>{};

      for (var seed = 0; seed < 400; seed++) {
        counts.update(
          move(extreme, state, seed),
          (n) => n + 1,
          ifAbsent: () => 1,
        );
      }

      expect(counts.keys, hasLength(4));
      for (final count in counts.values) {
        expect(count, inInclusiveRange(70, 130));
      }
    });
  });

  group('god strategy', () {
    const god = GodStrategy(rules);

    test('plays one of the moves with the best exact search value', () {
      final sample = positions(playerCount: 2, seeds: 8, from: 14, step: 5);
      expect(sample.length, greaterThan(8));

      for (final state in sample) {
        final player = state.currentPlayer;
        final scores = god.rootScores(state, player);
        final best = scores.values.reduce(max);

        for (var seed = 0; seed < 3; seed++) {
          final chosen = move(god, state, seed);
          expect(
            scores[chosen],
            best,
            reason: 'turn ${state.turnCount}, seed $seed picked $chosen',
          );
        }
      }
    });

    test('chooses uniformly between equally good moves', () {
      final state = createTestState(rows: 2, cols: 2);
      final counts = <Point<int>, int>{};

      for (var seed = 0; seed < 400; seed++) {
        counts.update(move(god, state, seed), (n) => n + 1, ifAbsent: () => 1);
      }

      expect(counts.keys, hasLength(4));
      for (final count in counts.values) {
        expect(count, inInclusiveRange(70, 130));
      }
    });
  });

  group('BestMoves', () {
    test('keeps only the highest scoring moves', () {
      final best = BestMoves()
        ..offer(const Point(0, 0), 1)
        ..offer(const Point(1, 0), 3)
        ..offer(const Point(2, 0), 2);

      expect(best.score, 3);
      expect(best.pick(Random(0)), const Point(1, 0));
    });

    test('picks between equal moves uniformly', () {
      final best = BestMoves()
        ..offer(const Point(0, 0), 5)
        ..offer(const Point(1, 0), 5)
        ..offer(const Point(2, 0), 5)
        ..offer(const Point(3, 0), 5);
      final random = Random(1);
      final counts = <Point<int>, int>{};

      for (var i = 0; i < 4000; i++) {
        counts.update(best.pick(random), (n) => n + 1, ifAbsent: () => 1);
      }

      // A coin flip per tie would give the last move half of all picks.
      expect(counts.keys, hasLength(4));
      for (final count in counts.values) {
        expect(count, inInclusiveRange(850, 1150));
      }
    });

    test('keeps moves tied at negative infinity', () {
      final best = BestMoves()
        ..offer(const Point(0, 0), double.negativeInfinity)
        ..offer(const Point(1, 0), double.negativeInfinity);

      expect(best.pick(Random(0)), anyOf(const Point(0, 0), const Point(1, 0)));
    });
  });
}
