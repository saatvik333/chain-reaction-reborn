import 'dart:math';

import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/domain/usecases/place_atom.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils/test_helpers.dart';

void main() {
  const rules = GameRules();
  final placeAtom = PlaceAtomUseCase(rules, clock: () => DateTime(2025));

  /// Plays [moves] the way the notifier does: every state of the move, then
  /// the turn advances. Returns every state seen.
  Future<List<GameState>> play(GameState start, List<Point<int>> moves) async {
    final history = <GameState>[];
    var state = start;
    for (final move in moves) {
      await for (final s in placeAtom(
        state,
        move.x,
        move.y,
        flightDuration: Duration.zero,
      )) {
        state = s;
        history.add(s);
      }
      state = rules.nextTurn(state, now: DateTime(2025));
      history.add(state);
    }
    return history;
  }

  GameState newGame() => rules.initializeGame(
    createTestPlayers(),
    rows: 5,
    cols: 5,
    startTime: testStartTime,
  );

  group('Game determinism', () {
    test('the same moves always give the same states and orb ids', () async {
      // P1 fills the corner, P2 plays elsewhere, P1 makes the corner explode.
      const moves = [Point(0, 0), Point(2, 2), Point(0, 0)];

      final first = await play(newGame(), moves);
      final second = await play(newGame(), moves);

      expect(second, first);
      final ids = [
        for (final s in first) ...s.flyingAtoms.map((a) => a.id),
      ];
      expect(ids, isNotEmpty, reason: 'the third move explodes');
      expect(
        [for (final s in second) ...s.flyingAtoms.map((a) => a.id)],
        ids,
      );
    });
  });
}
