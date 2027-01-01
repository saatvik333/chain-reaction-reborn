import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

void main() {
  const rules = GameRules();

  group('GameRules.nextTurn', () {
    test('rotates through players', () {
      var state = createTestState(rows: 1, cols: 2);

      state = rules.nextTurn(state);
      expect(state.currentPlayer.id, 'p2');
      expect(state.turnCount, 1);

      state = rules.nextTurn(state);
      expect(state.currentPlayer.id, 'p1');
      expect(state.turnCount, 2);
    });

    test('skips eliminated players', () {
      // p3 owns nothing and the opening round is long over.
      final state = boardState(
        ['1a 1b'],
        playerCount: 3,
        currentPlayerId: 'p2',
      );

      expect(rules.nextTurn(state).currentPlayer.id, 'p1');
    });

    test('gives every player a turn in the opening round', () {
      // p1 alone has an orb, but p2 and p3 have yet to place theirs.
      final state = boardState(
        ['1a . .'],
        playerCount: 3,
        turnCount: 0,
      );

      final second = rules.nextTurn(state);
      expect(second.currentPlayer.id, 'p2');
      expect(second.isGameOver, isFalse);

      final third = rules.nextTurn(second);
      expect(third.currentPlayer.id, 'p3');
      expect(third.isGameOver, isFalse);
    });

    test('ends the game when one owner remains after the opening round', () {
      final end = DateTime(2025, 1, 1, 0, 5);
      final state = boardState(['1a 1a'], turnCount: 5);

      final next = rules.nextTurn(state, now: end);

      expect(next.isGameOver, isTrue);
      expect(next.winner?.id, 'p1');
      expect(next.endTime, end);
      expect(next.turnCount, 6);
      expect(next.isProcessing, isFalse);
    });

    test('does not end the game on a sole owner in the opening round', () {
      final state = boardState(['1a 1a'], turnCount: 1);

      final next = rules.nextTurn(state, now: testStartTime);

      expect(next.isGameOver, isFalse);
      expect(next.winner, isNull);
      expect(next.currentPlayer.id, 'p2');
    });

    test('ends the game with the mover as winner when nobody owns a cell', () {
      final state = boardState(['. .']);

      final next = rules.nextTurn(state, now: testStartTime);

      expect(next.isGameOver, isTrue);
      expect(next.winner?.id, 'p1');
      expect(next.endTime, testStartTime);
    });
  });

  group('GameRules.checkWinner', () {
    test('returns null while several players have orbs', () {
      final state = boardState(['1a 1b']);
      expect(rules.checkWinner(state), isNull);
    });

    test('returns the only player with orbs after the opening round', () {
      final state = boardState(['1b 2b'], turnCount: 3);
      expect(rules.checkWinner(state)?.id, 'p2');
    });

    test('returns null while the opening round is still running', () {
      final state = boardState(['1a 1a'], turnCount: 2);
      expect(rules.checkWinner(state), isNull);
    });

    test('returns null on an empty board', () {
      expect(rules.checkWinner(boardState(['. .'])), isNull);
    });

    test('returns the recorded winner of a finished game', () {
      final state = boardState(['1a 1b']);
      final finished = state.copyWith(
        isGameOver: true,
        winner: state.players.last,
      );
      expect(rules.checkWinner(finished)?.id, 'p2');
    });
  });
}
