import 'dart:async';
import 'dart:math';

import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/domain/usecases/place_atom.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

/// `p1` places at (1,1): four waves of 1, 4, 3 and 1 exploding cells that
/// launch 4, 13, 8 and 3 orbs. `p2`'s corner is never reached.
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

/// Every state of one move, and the delays that were requested while it ran.
class _Run {
  _Run(this.states, this.delays);
  final List<GameState> states;
  final List<Duration> delays;

  GameState get last => states.last;

  /// The states in which orbs are in flight.
  List<GameState> get flying =>
      states.where((s) => s.flyingAtoms.isNotEmpty).toList();
}

void main() {
  const rules = GameRules();
  final endTime = DateTime(2025, 1, 1, 0, 7);
  final placeAtom = PlaceAtomUseCase(rules, clock: () => endTime);

  Future<_Run> run(
    GameState state,
    int x,
    int y, {
    Duration flightDuration = Duration.zero,
  }) async {
    final delays = <Duration>[];
    final states = await runZoned(
      () => placeAtom(state, x, y, flightDuration: flightDuration).toList(),
      zoneSpecification: ZoneSpecification(
        createTimer: (self, parent, zone, duration, callback) {
          delays.add(duration);
          return parent.createTimer(zone, duration, callback);
        },
      ),
    );
    return _Run(states, delays);
  }

  group('PlaceAtomUseCase', () {
    test('places an orb on an empty cell and claims it', () async {
      final state = rules.initializeGame(
        createTestPlayers(),
        gridSize: 'small',
        startTime: testStartTime,
      );

      final result = await run(state, 1, 0);

      expect(result.states, hasLength(1));
      final cell = result.last.grid[0][1];
      expect(cell.atomCount, 1);
      expect(cell.ownerId, 'p1');
      expect(result.last.isProcessing, isTrue);
      expect(result.last.totalMoves, 1);
    });

    test('adds to a cell the player already owns', () async {
      final state = boardState(['. 1a .', '. . .']);

      final result = await run(state, 1, 0);

      expect(layoutOf(result.last.grid), ['. 2a .', '. . .']);
    });

    test('emits nothing for an invalid move', () async {
      final state = boardState(['1b . .', '. . .']);

      expect((await run(state, 0, 0)).states, isEmpty, reason: 'opponent cell');
      expect((await run(state, -1, 0)).states, isEmpty, reason: 'off board');
      expect((await run(state, 0, 2)).states, isEmpty, reason: 'off board');
      expect(
        (await run(state.copyWith(isGameOver: true), 1, 0)).states,
        isEmpty,
        reason: 'game over',
      );
    });

    test('does not change the state it is given', () async {
      final state = boardState(_chainBefore);
      final before = layoutOf(state.grid);

      await run(state, 1, 1);

      expect(layoutOf(state.grid), before);
      expect(state.totalMoves, 0);
    });

    test('sends the orbs of an exploding cell to its neighbours', () async {
      final state = boardState(['1a . .', '. . .', '. . 1b']);

      final result = await run(state, 0, 0);

      // Placed, in flight, landed.
      expect(result.states, hasLength(3));
      expect(layoutOf(result.states[0].grid), ['2a . .', '. . .', '. . 1b']);

      final inFlight = result.states[1];
      expect(layoutOf(inFlight.grid), ['. . .', '. . .', '. . 1b']);
      expect(
        inFlight.flyingAtoms.map((a) => (a.fromX, a.fromY, a.toX, a.toY)),
        [(0, 0, 1, 0), (0, 0, 0, 1)],
      );
      expect(
        inFlight.flyingAtoms.map((a) => a.color).toSet(),
        {state.players.first.color},
      );

      final landed = result.states[2];
      expect(layoutOf(landed.grid), ['. 1a .', '1a . .', '. . 1b']);
      expect(landed.flyingAtoms, isEmpty);
      expect(landed.isProcessing, isTrue);
      expect(landed.isGameOver, isFalse);
    });

    test('resolves a chain in waves, every critical cell at once', () async {
      final state = boardState(_chainBefore);

      final result = await run(state, 1, 1);

      // The placed board, then an in-flight and a landed state per wave.
      expect(result.states, hasLength(1 + 2 * 4));
      expect(result.flying.map((s) => s.flyingAtoms.length), [4, 13, 8, 3]);
      for (var i = 1; i < result.states.length; i++) {
        expect(
          result.states[i].flyingAtoms.isNotEmpty,
          i.isOdd,
          reason: 'state $i',
        );
      }
      expect(layoutOf(result.last.grid), _chainAfter);
    });

    test('reaches the board the one-at-a-time algorithm reaches', () async {
      final state = boardState(_chainBefore);
      final placed = rules.placeOrb(state.grid, 1, 1, 'p1');

      final result = await run(state, 1, 1);

      expect(
        layoutOf(result.last.grid),
        layoutOf(resolveOneAtATime(placed, 'p1')),
      );
    });

    test('gives every flying orb of a move its own id', () async {
      final state = boardState(_chainBefore);

      final result = await run(state, 1, 1);

      final ids = [
        for (final s in result.flying) ...s.flyingAtoms.map((a) => a.id),
      ];
      expect(ids, hasLength(4 + 13 + 8 + 3));
      expect(ids.toSet(), hasLength(ids.length));
      // Move 1, wave 0, from (1,1), towards the first neighbour.
      expect(ids.first, 'fly_1_0_1_1_0');
    });

    test('waits one flight duration per wave', () async {
      final state = boardState(_chainBefore);
      const flight = Duration(milliseconds: 1);

      final result = await run(state, 1, 1, flightDuration: flight);

      expect(result.delays, List.filled(4, flight));
    });

    test('starts no timer when the flight duration is zero', () async {
      final state = boardState(_chainBefore);

      final instant = await run(state, 1, 1);
      final paced = await run(
        state,
        1,
        1,
        flightDuration: const Duration(milliseconds: 1),
      );

      expect(instant.delays, isEmpty);
      expect(instant.states, paced.states);
    });

    test('ends the game on the wave that leaves one owner', () async {
      final state = boardState(['1a 1b .', '. . .']);

      final result = await run(state, 0, 0);

      // The win replaces the landed state.
      expect(result.states, hasLength(3));
      expect(result.states[1].flyingAtoms, isNotEmpty);
      expect(result.last.isGameOver, isTrue);
      expect(result.last.winner?.id, 'p1');
      expect(result.last.isProcessing, isFalse);
      expect(result.last.flyingAtoms, isEmpty);
      expect(result.last.endTime, endTime);
    });

    test('stops a chain as soon as one owner remains, among three', () async {
      // Wave 1 eliminates p3; wave 2 captures p2's last cell while the cell
      // it lands on is already over capacity again.
      final state = boardState(['1a 2c 2b .', '. . . .'], playerCount: 3);

      final result = await run(state, 0, 0);

      expect(result.states, hasLength(5));
      expect(result.last.isGameOver, isTrue);
      expect(result.last.winner?.id, 'p1');
      expect(result.last.endTime, endTime);
      expect(layoutOf(result.last.grid), ['1a . 3a .', '1a 1a . .']);
      expect(result.last.grid[0][2].isAtCriticalMass, isTrue);
    });

    test('never ends the game during the opening round', () async {
      final state = boardState(
        ['1a .', '. .'],
        playerCount: 3,
        turnCount: 0,
      );

      final result = await run(state, 0, 0);

      expect(result.last.isGameOver, isFalse);
      expect(result.last.winner, isNull);
      expect(result.last.endTime, isNull);
      expect(layoutOf(result.last.grid), ['. 1a', '1a .']);
    });

    test('leaves the turn to the caller', () async {
      final state = boardState(_chainBefore);

      final result = await run(state, 1, 1);

      expect(result.last.currentPlayer.id, 'p1');
      expect(result.last.turnCount, state.turnCount);
      expect(result.last.isProcessing, isTrue);
    });

    test('resolves moves exactly like GameRules.simulateMove', () async {
      var compared = 0;
      for (final playerCount in [2, 3]) {
        for (var seed = 0; seed < 6; seed++) {
          final random = Random(seed);
          for (final position in randomGame(
            seed: seed,
            playerCount: playerCount,
          )) {
            final moves = rules.getValidMoves(
              position,
              position.currentPlayer.id,
            );
            final move = moves[random.nextInt(moves.length)];

            final streamed = (await run(position, move.x, move.y)).last;
            final simulated = rules.simulateMove(position, move);

            expect(layoutOf(streamed.grid), layoutOf(simulated.grid));
            expect(streamed.isGameOver, simulated.isGameOver);
            expect(streamed.winner?.id, simulated.winner?.id);
            compared++;
          }
        }
      }
      expect(compared, greaterThan(300));
    });
  });
}
