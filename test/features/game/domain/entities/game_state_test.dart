import 'dart:convert';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/entities.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils/test_helpers.dart';

void main() {
  group('GameState', () {
    group('formattedDuration', () {
      GameState endedAfter(Duration duration) => createTestState(
        rows: 2,
        cols: 2,
      ).copyWith(endTime: testStartTime.add(duration));

      test('is MM:SS under an hour', () {
        expect(endedAfter(Duration.zero).formattedDuration, '00:00');
        expect(
          endedAfter(const Duration(minutes: 5, seconds: 7)).formattedDuration,
          '05:07',
        );
        expect(
          endedAfter(
            const Duration(minutes: 59, seconds: 59),
          ).formattedDuration,
          '59:59',
        );
      });

      test('is H:MM:SS from one hour on', () {
        expect(
          endedAfter(const Duration(hours: 1)).formattedDuration,
          '1:00:00',
        );
        expect(
          endedAfter(const Duration(hours: 1, minutes: 5)).formattedDuration,
          '1:05:00',
        );
        expect(
          endedAfter(
            const Duration(hours: 12, minutes: 3, seconds: 9),
          ).formattedDuration,
          '12:03:09',
        );
      });
    });

    group('gridSizeKey', () {
      test('names every standard board', () {
        for (final entry in AppDimensions.gridSizes.entries) {
          final (rows, cols) = entry.value;
          expect(
            createTestState(rows: rows, cols: cols).gridSizeKey,
            entry.key,
          );
        }
      });

      test('is null for a custom board', () {
        expect(createTestState(rows: 3, cols: 3).gridSizeKey, isNull);
        // Rows and columns are not interchangeable.
        expect(createTestState(rows: 4, cols: 6).gridSizeKey, isNull);
      });
    });

    group('isOpeningRound', () {
      test('lasts until every player has had a turn', () {
        final state = createTestState(rows: 2, cols: 2, playerCount: 3);

        expect(state.copyWith(turnCount: 0).isOpeningRound, isTrue);
        expect(state.copyWith(turnCount: 2).isOpeningRound, isTrue);
        expect(state.copyWith(turnCount: 3).isOpeningRound, isFalse);
      });
    });

    group('JSON', () {
      test('round-trips without going through jsonEncode', () {
        final state = boardState(['1a 2b', '. 1a']).copyWith(
          flyingAtoms: [
            const FlyingAtom(
              id: 'fly_1_0_0_0_0',
              fromX: 0,
              fromY: 0,
              toX: 1,
              toY: 0,
              color: 0xFF2196F3,
            ),
          ],
          totalMoves: 4,
          isGameOver: true,
          winner: createTestPlayers().first,
          endTime: DateTime(2025, 1, 1, 0, 3),
        );

        expect(GameState.fromJson(state.toJson()), state);
      });

      test('round-trips through encoded JSON text', () {
        final players = [
          Player(id: 'p1', name: 'P1', color: 0xFF2196F3),
          Player(
            id: 'p2',
            name: 'Bot',
            color: 0xFFF44336,
            type: PlayerType.ai,
            difficulty: AIDifficulty.god,
          ),
        ];
        final state = const GameRules().initializeGame(
          players,
          gridSize: 'x_small',
          startTime: testStartTime,
        );

        final decoded = jsonDecode(jsonEncode(state.toJson()));

        expect(GameState.fromJson(decoded as Map<String, dynamic>), state);
      });
    });
  });
}
