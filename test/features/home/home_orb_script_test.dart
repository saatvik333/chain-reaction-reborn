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

String _signature(List<List<Cell>> grid) => [
  for (final row in grid)
    for (final cell in row) '${cell.ownerId ?? '.'}${cell.atomCount}',
].join(' ');

void main() {
  test(
    'the home mark plays three legal games with different chains and boards',
    () {
      const rules = GameRules();
      expect(homeMarkLoopVariations, hasLength(3));

      final firstCells = {
        for (final variation in homeMarkLoopVariations)
          (variation.first.$1, variation.first.$2),
      };
      expect(firstCells, hasLength(3));

      final endings = <String>{};
      final openings = <String>{};
      var totalWaves = 0;

      for (final moves in homeMarkLoopVariations) {
        var grid = _empty(rules);
        var waves = 0;
        openings.add('${moves.first.$1},${moves.first.$2}');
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
        expect(waves, greaterThan(0), reason: 'each game should chain');
        totalWaves += waves;
        endings.add(_signature(grid));
        final occupied = grid
            .expand((row) => row)
            .where((cell) => cell.atomCount > 0)
            .length;
        expect(occupied, greaterThanOrEqualTo(4));
      }

      expect(openings, hasLength(3));
      expect(endings, hasLength(3));
      expect(totalWaves, greaterThanOrEqualTo(3));
    },
  );
}
