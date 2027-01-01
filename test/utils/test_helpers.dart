import 'dart:collection';
import 'dart:math';

import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';

const _rules = GameRules();

/// Fixed clock for every test, per the repo convention.
final testStartTime = DateTime(2025);

/// Players `p1`..`pN` named `P1`..`PN`.
List<Player> createTestPlayers([int count = 2]) {
  const colors = [
    0xFF2196F3,
    0xFFF44336,
    0xFF4CAF50,
    0xFFFFC107,
    0xFF9C27B0,
    0xFF00BCD4,
    0xFFFF5722,
    0xFF795548,
  ];
  return [
    for (var i = 0; i < count; i++)
      Player(id: 'p${i + 1}', name: 'P${i + 1}', color: colors[i]),
  ];
}

/// An empty board with the real capacity of every cell.
GameState createTestState({
  required int rows,
  required int cols,
  String? currentPlayerId,
  bool isGameOver = false,
  List<List<Cell>>? grid,
  int playerCount = 2,
  int turnCount = 0,
}) {
  final players = createTestPlayers(playerCount);
  final playerIndex = players.indexWhere(
    (p) => p.id == (currentPlayerId ?? 'p1'),
  );

  return GameState(
    grid: grid ?? _emptyGrid(rows, cols),
    players: players,
    currentPlayerIndex: playerIndex == -1 ? 0 : playerIndex,
    isGameOver: isGameOver,
    turnCount: turnCount,
    startTime: testStartTime,
  );
}

/// A board drawn as text, one string per row, cells separated by a space.
///
/// `.` is an empty cell; anything else is the orb count followed by the owner
/// as a letter: `a` is `p1`, `b` is `p2` and so on. So `2a` is two orbs of
/// `p1`. Capacities follow the real rules. By default the game is past its
/// opening round with `p1` to move.
GameState boardState(
  List<String> layout, {
  int playerCount = 2,
  String currentPlayerId = 'p1',
  int turnCount = 10,
}) {
  final tokens = [for (final row in layout) row.split(' ')];
  final rows = tokens.length;
  final cols = tokens.first.length;

  final grid = [
    for (var y = 0; y < rows; y++)
      [
        for (var x = 0; x < cols; x++)
          _parseCell(tokens[y][x], x, y, rows, cols),
      ],
  ];
  return createTestState(
    rows: rows,
    cols: cols,
    grid: grid,
    currentPlayerId: currentPlayerId,
    playerCount: playerCount,
    turnCount: turnCount,
  );
}

/// The inverse of [boardState]: the board as readable text.
List<String> layoutOf(List<List<Cell>> grid) {
  return [
    for (final row in grid)
      [
        for (final cell in row)
          cell.atomCount == 0
              ? '.'
              : '${cell.atomCount}${_letterOf(cell.ownerId!)}',
      ].join(' '),
  ];
}

/// Resolves a chain one explosion at a time, the way the game did before
/// explosions were batched into waves. The oracle for the wave
/// implementation: stable boards do not depend on the order of explosions.
List<List<Cell>> resolveOneAtATime(List<List<Cell>> grid, String playerId) {
  final board = [for (final row in grid) List<Cell>.of(row)];
  final rows = board.length;
  final cols = board.first.length;

  final queue = Queue<Point<int>>();
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      if (board[y][x].isAtCriticalMass) queue.add(Point(x, y));
    }
  }

  while (queue.isNotEmpty) {
    final p = queue.removeFirst();
    final cell = board[p.y][p.x];
    if (!cell.isAtCriticalMass) continue;

    final neighbors = _rules.getNeighbors(p.x, p.y, rows, cols);
    final left = cell.atomCount - neighbors.length;
    board[p.y][p.x] = cell.copyWith(
      atomCount: left,
      ownerId: left > 0 ? cell.ownerId : null,
    );
    for (final n in neighbors) {
      final target = board[n.y][n.x];
      board[n.y][n.x] = target.copyWith(
        atomCount: target.atomCount + 1,
        ownerId: playerId,
      );
      if (board[n.y][n.x].isAtCriticalMass) queue.add(n);
    }
  }
  return board;
}

/// Plays random legal moves with `GameRules.simulateMove` and returns every
/// position reached in which the game is still running, starting with the
/// empty [rows] by [cols] board.
List<GameState> randomGame({
  required int seed,
  required int playerCount,
  int rows = 6,
  int cols = 4,
  int maxMoves = 60,
}) {
  final random = Random(seed);
  var state = _rules.initializeGame(
    createTestPlayers(playerCount),
    rows: rows,
    cols: cols,
    startTime: testStartTime,
  );

  final positions = [state];
  while (positions.length <= maxMoves) {
    final moves = _rules.getValidMoves(state, state.currentPlayer.id);
    state = _rules.simulateMove(state, moves[random.nextInt(moves.length)]);
    if (state.isGameOver) break;
    positions.add(state);
  }
  return positions;
}

List<List<Cell>> _emptyGrid(int rows, int cols) {
  return List.generate(
    rows,
    (y) => List.generate(
      cols,
      (x) => Cell(
        x: x,
        y: y,
        capacity: _rules.calculateCapacity(x, y, rows, cols),
      ),
    ),
  );
}

Cell _parseCell(String token, int x, int y, int rows, int cols) {
  final capacity = _rules.calculateCapacity(x, y, rows, cols);
  if (token == '.') return Cell(x: x, y: y, capacity: capacity);

  final owner = token.substring(token.length - 1);
  return Cell(
    x: x,
    y: y,
    capacity: capacity,
    atomCount: int.parse(token.substring(0, token.length - 1)),
    ownerId: 'p${owner.codeUnitAt(0) - 'a'.codeUnitAt(0) + 1}',
  );
}

String _letterOf(String ownerId) => String.fromCharCode(
  'a'.codeUnitAt(0) + int.parse(ownerId.substring(1)) - 1,
);
