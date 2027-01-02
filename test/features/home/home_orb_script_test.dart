import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:flutter_test/flutter_test.dart';

List<List<Cell>> _empty(GameRules rules) => [
  for (var y = 0; y < 3; y++)
    [
      for (var x = 0; x < 3; x++)
        Cell(x: x, y: y, capacity: rules.calculateCapacity(x, y, 3, 3)),
    ],
];

void main() {
  test(
    'the home mark sequence is a legal 3×3 chain with three different plays',
    () {
      const rules = GameRules();
      const moves = homeMarkLoopMoves;
      final firstPlayerCells = {
        for (final (x, y, player) in moves)
          if (player == '1') (x, y),
      };
      expect(
        firstPlayerCells,
        containsAll(<(int, int)>[(0, 0), (0, 1), (1, 1)]),
      );

      var grid = _empty(rules);
      var waves = 0;
      for (final (x, y, player) in moves) {
        final cell = grid[y][x];
        expect(
          cell.ownerId == null || cell.ownerId == player,
          isTrue,
          reason: '$player cannot play ($x,$y)',
        );
        grid = rules.placeOrb(grid, x, y, player);
        var guard = 0;
        while (true) {
          final wave = rules.explodeWave(grid, playerId: player);
          if (wave == null) break;
          waves++;
          grid = wave.landed;
          guard++;
          expect(guard, lessThan(12), reason: 'runaway chain');
        }
      }
      expect(waves, greaterThan(0));
    },
  );
}
