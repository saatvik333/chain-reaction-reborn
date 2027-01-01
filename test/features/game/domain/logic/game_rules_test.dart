import 'dart:math';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

/// `p1` places at (1,1). Wave 1 fires (1,1); wave 2 fires the four cells
/// around it; wave 3 fires three cells; wave 4 fires (0,1). `p2`'s corner is
/// never reached, so nobody wins.
const _chainBefore = [
  '. 2a . . .',
  '2a 3a 3a . .',
  '. 2a . . 1b',
];

const _chainAfter = [
  '1a 2a 2a . .',
  '. 1a 1a 1a .',
  '1a 2a 2a . 1b',
];

void main() {
  const rules = GameRules();

  group('calculateCapacity', () {
    test('is 1 in corners, 2 on edges and 3 inside', () {
      // A tall board, so swapped rows and columns would show.
      expect(rules.calculateCapacity(0, 0, 6, 4), 1);
      expect(rules.calculateCapacity(3, 0, 6, 4), 1);
      expect(rules.calculateCapacity(0, 5, 6, 4), 1);
      expect(rules.calculateCapacity(3, 5, 6, 4), 1);
      expect(rules.calculateCapacity(1, 0, 6, 4), 2);
      expect(rules.calculateCapacity(0, 3, 6, 4), 2);
      expect(rules.calculateCapacity(3, 2, 6, 4), 2);
      expect(rules.calculateCapacity(2, 5, 6, 4), 2);
      expect(rules.calculateCapacity(1, 1, 6, 4), 3);
      expect(rules.calculateCapacity(2, 4, 6, 4), 3);
    });

    test('equals the number of neighbours minus one', () {
      for (var y = 0; y < 6; y++) {
        for (var x = 0; x < 4; x++) {
          expect(
            rules.calculateCapacity(x, y, 6, 4),
            rules.getNeighbors(x, y, 6, 4).length - 1,
          );
        }
      }
    });
  });

  group('isValidMove', () {
    test('valid when cell is empty', () {
      final state = createTestState(rows: 5, cols: 5);
      expect(rules.isValidMove(state, 0, 0), isTrue);
    });

    test('valid when cell is owned by the current player', () {
      final state = boardState(['1a .', '. .']);
      expect(rules.isValidMove(state, 0, 0), isTrue);
    });

    test('invalid when cell is owned by an opponent', () {
      final state = boardState(['1b .', '. .']);
      expect(rules.isValidMove(state, 0, 0), isFalse);
    });

    test('invalid when out of bounds', () {
      final state = createTestState(rows: 5, cols: 4);
      expect(rules.isValidMove(state, -1, 0), isFalse);
      expect(rules.isValidMove(state, 0, -1), isFalse);
      expect(rules.isValidMove(state, 4, 0), isFalse);
      expect(rules.isValidMove(state, 0, 5), isFalse);
      expect(rules.isValidMove(state, 3, 4), isTrue);
    });

    test('invalid once the game is over', () {
      final state = createTestState(rows: 5, cols: 5, isGameOver: true);
      expect(rules.isValidMove(state, 0, 0), isFalse);
    });
  });

  group('getValidMoves', () {
    test("lists empty cells and the player's own, not the opponent's", () {
      final state = boardState(['1a 1b', '. 2a']);

      expect(rules.getValidMoves(state, 'p1'), [
        const Point(0, 0),
        const Point(0, 1),
        const Point(1, 1),
      ]);
      expect(rules.getValidMoves(state, 'p2'), [
        const Point(1, 0),
        const Point(0, 1),
      ]);
    });
  });

  group('getNeighbors', () {
    test('lists neighbours clockwise from the top', () {
      expect(rules.getNeighbors(2, 2, 5, 5), [
        const Point(2, 1),
        const Point(3, 2),
        const Point(2, 3),
        const Point(1, 2),
      ]);
    });

    test('corners have two neighbours', () {
      expect(rules.getNeighbors(0, 0, 5, 5), [
        const Point(1, 0),
        const Point(0, 1),
      ]);
      expect(rules.getNeighbors(4, 4, 5, 5), [
        const Point(4, 3),
        const Point(3, 4),
      ]);
    });

    test('edges have three neighbours', () {
      expect(rules.getNeighbors(2, 0, 5, 5), hasLength(3));
      expect(rules.getNeighbors(0, 2, 5, 5), hasLength(3));
    });

    test('respects rows and columns separately on a tall board', () {
      // x = 3 is the last of 4 columns, y = 5 the last of 6 rows.
      expect(rules.getNeighbors(3, 5, 6, 4), [
        const Point(3, 4),
        const Point(2, 5),
      ]);
    });
  });

  group('initializeGame', () {
    final players = createTestPlayers();

    test('builds every named grid size with correct capacities', () {
      for (final entry in AppDimensions.gridSizes.entries) {
        final (rows, cols) = entry.value;
        final state = rules.initializeGame(
          players,
          gridSize: entry.key,
          startTime: testStartTime,
        );

        expect(state.rows, rows, reason: entry.key);
        expect(state.cols, cols, reason: entry.key);
        expect(state.gridSizeKey, entry.key);
        expect(state.grid[0][0].capacity, 1);
        expect(state.grid[0][1].capacity, 2);
        expect(state.grid[1][1].capacity, 3);
        expect(state.activeOwnerIds, isEmpty);
      }
    });

    test('throws for an unknown grid size', () {
      expect(
        () => rules.initializeGame(players, gridSize: 'Small'),
        throwsArgumentError,
      );
      expect(
        () => rules.initializeGame(players, gridSize: ''),
        throwsArgumentError,
      );
    });

    test('uses rows and columns without a grid size', () {
      final state = rules.initializeGame(players, rows: 3, cols: 7);
      expect(state.rows, 3);
      expect(state.cols, 7);
      expect(state.gridSizeKey, isNull);
    });

    test('starts at the given time with the first player to move', () {
      final state = rules.initializeGame(
        players,
        gridSize: 'small',
        startTime: testStartTime,
      );
      expect(state.startTime, testStartTime);
      expect(state.currentPlayer, players.first);
      expect(state.turnCount, 0);
    });
  });

  group('soleOwnerId', () {
    test('is null for an empty board', () {
      expect(rules.soleOwnerId(boardState(['. .']).grid), isNull);
    });

    test('is the owner when only one player has orbs', () {
      expect(rules.soleOwnerId(boardState(['1a . 1a']).grid), 'p1');
    });

    test('is null when several players have orbs', () {
      expect(rules.soleOwnerId(boardState(['1a . 1b']).grid), isNull);
    });
  });

  group('placeOrb', () {
    test('adds an orb for the player and leaves the original alone', () {
      final state = boardState(['1a .', '. .']);
      final before = layoutOf(state.grid);

      final placed = rules.placeOrb(state.grid, 0, 0, 'p1');

      expect(layoutOf(placed), ['2a .', '. .']);
      expect(layoutOf(state.grid), before);
    });

    test('claims an empty cell', () {
      final state = boardState(['. .', '. .']);
      expect(layoutOf(rules.placeOrb(state.grid, 1, 1, 'p2')), [
        '. .',
        '. 1b',
      ]);
    });
  });

  group('explodeWave', () {
    test('returns null on a stable board', () {
      final state = boardState(['1a 1b', '. .']);
      expect(rules.explodeWave(state.grid, playerId: 'p1'), isNull);
    });

    test('explodes every critical cell together', () {
      // Both corners are over capacity.
      final state = boardState(['2a . 2a', '. . .', '. . .']);

      final wave = rules.explodeWave(state.grid, playerId: 'p1')!;

      expect(wave.sources, [const Point(0, 0), const Point(2, 0)]);
      expect(wave.targets, [
        [const Point(1, 0), const Point(0, 1)],
        [const Point(2, 1), const Point(1, 0)],
      ]);
      expect(layoutOf(wave.departed), ['. . .', '. . .', '. . .']);
      expect(layoutOf(wave.landed), ['. 2a .', '1a . 1a', '. . .']);
    });

    test('conquers the cells the orbs land on', () {
      final state = boardState(['2a 1b', '. .']);

      final wave = rules.explodeWave(state.grid, playerId: 'p1')!;

      expect(layoutOf(wave.landed), ['. 2a', '1a .']);
    });

    test('does not change the board it is given', () {
      final state = boardState(_chainBefore);
      final grid = rules.placeOrb(state.grid, 1, 1, 'p1');
      final before = layoutOf(grid);

      rules.explodeWave(grid, playerId: 'p1');

      expect(layoutOf(grid), before);
    });
  });

  group('resolveChain', () {
    test('reaches the same board as one explosion at a time', () {
      final state = boardState(_chainBefore);
      final placed = rules.placeOrb(state.grid, 1, 1, 'p1');

      final resolved = rules.resolveChain(
        placed,
        playerId: 'p1',
        stopWhenSoleOwner: true,
      );

      expect(layoutOf(resolved), _chainAfter);
      expect(layoutOf(resolved), layoutOf(resolveOneAtATime(placed, 'p1')));
    });

    test('matches one explosion at a time on random boards', () {
      final random = Random(5);
      var chains = 0;
      for (var i = 0; i < 200; i++) {
        final grid = _randomStableGrid(random, rows: 5, cols: 4);
        final moves = [
          for (var y = 0; y < 5; y++)
            for (var x = 0; x < 4; x++)
              if (grid[y][x].ownerId != 'p2') Point(x, y),
        ];
        final move = moves[random.nextInt(moves.length)];
        final placed = rules.placeOrb(grid, move.x, move.y, 'p1');
        if (rules.explodeWave(placed, playerId: 'p1') != null) chains++;

        final resolved = rules.resolveChain(
          placed,
          playerId: 'p1',
          stopWhenSoleOwner: false,
        );

        expect(
          layoutOf(resolved),
          layoutOf(resolveOneAtATime(placed, 'p1')),
          reason: 'board $i',
        );
      }
      expect(chains, greaterThan(30), reason: 'many boards should explode');
    });

    test('does not change the board it is given', () {
      final state = boardState(_chainBefore);
      final placed = rules.placeOrb(state.grid, 1, 1, 'p1');
      final before = layoutOf(placed);

      rules.resolveChain(placed, playerId: 'p1', stopWhenSoleOwner: false);

      expect(layoutOf(placed), before);
    });

    test('stops after the wave that leaves one owner', () {
      // Wave 1 captures p2's cell; (1,0) then still holds 3 orbs.
      final state = boardState(['1a 2b .', '. . .']);
      final placed = rules.placeOrb(state.grid, 0, 0, 'p1');

      final stopped = rules.resolveChain(
        placed,
        playerId: 'p1',
        stopWhenSoleOwner: true,
      );
      final full = rules.resolveChain(
        placed,
        playerId: 'p1',
        stopWhenSoleOwner: false,
      );

      expect(layoutOf(stopped), ['. 3a .', '1a . .']);
      expect(stopped[0][1].isAtCriticalMass, isTrue);
      expect(layoutOf(full), ['1a . 1a', '1a 1a .']);
    });
  });

  group('simulateMove', () {
    test('plays the move, resolves the chain and passes the turn', () {
      final state = boardState(_chainBefore);

      final next = rules.simulateMove(state, const Point(1, 1));

      expect(layoutOf(next.grid), _chainAfter);
      expect(next.currentPlayer.id, 'p2');
      expect(next.turnCount, state.turnCount + 1);
      expect(next.totalMoves, state.totalMoves + 1);
      expect(next.isGameOver, isFalse);
    });

    test('does not change the state it is given', () {
      final state = boardState(_chainBefore);
      final before = layoutOf(state.grid);

      rules.simulateMove(state, const Point(1, 1));

      expect(layoutOf(state.grid), before);
      expect(state.currentPlayer.id, 'p1');
    });

    test('declares the winner once the opening round is over', () {
      final state = boardState(['1a 1b .', '. . .']);

      final next = rules.simulateMove(state, const Point(0, 0));

      expect(next.isGameOver, isTrue);
      expect(next.winner?.id, 'p1');
    });

    test('never calls a lone first orb a win', () {
      final state = createTestState(rows: 3, cols: 3);

      final next = rules.simulateMove(state, const Point(1, 1));

      expect(next.isGameOver, isFalse);
      expect(next.winner, isNull);
      expect(next.currentPlayer.id, 'p2');
    });
  });
}

/// A random board in which no cell is over capacity, with orbs of `p1`..`p3`.
List<List<Cell>> _randomStableGrid(
  Random random, {
  required int rows,
  required int cols,
}) {
  const rules = GameRules();

  Cell randomCell(int x, int y) {
    final capacity = rules.calculateCapacity(x, y, rows, cols);
    if (random.nextBool()) return Cell(x: x, y: y, capacity: capacity);
    return Cell(
      x: x,
      y: y,
      capacity: capacity,
      atomCount: 1 + random.nextInt(capacity),
      ownerId: 'p${1 + random.nextInt(3)}',
    );
  }

  return [
    for (var y = 0; y < rows; y++)
      [for (var x = 0; x < cols; x++) randomCell(x, y)],
  ];
}
