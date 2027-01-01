import 'dart:math';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/cell.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';

/// The rules of Chain Reaction: capacity, legal moves, explosions and turns.
///
/// The game engine and every AI simulation resolve chains through this class,
/// so they cannot disagree. No method mutates its arguments.
class GameRules {
  const GameRules();

  /// Maximum number of orbs a cell holds stably: corners 1, edges 2,
  /// centre 3 (one fewer than its neighbours). A cell explodes as soon as it
  /// holds more than that, sending one orb to each neighbour.
  int calculateCapacity(int x, int y, int rows, int cols) {
    final isCornerX = x == 0 || x == cols - 1;
    final isCornerY = y == 0 || y == rows - 1;

    if (isCornerX && isCornerY) return 1;
    if (isCornerX || isCornerY) return 2;
    return 3;
  }

  /// Whether the current player may place an orb at ([x], [y]): the cell is on
  /// the board and is empty or already theirs.
  bool isValidMove(GameState state, int x, int y) {
    if (state.isGameOver) return false;
    if (y < 0 || y >= state.rows || x < 0 || x >= state.cols) return false;
    return _canPlay(state.grid[y][x], state.currentPlayer.id);
  }

  /// Every cell [playerId] may play on, in row-major order.
  List<Point<int>> getValidMoves(GameState state, String playerId) {
    final moves = <Point<int>>[];
    for (var y = 0; y < state.rows; y++) {
      for (var x = 0; x < state.cols; x++) {
        if (_canPlay(state.grid[y][x], playerId)) moves.add(Point(x, y));
      }
    }
    return moves;
  }

  /// Orthogonal neighbours of a cell, clockwise from the top.
  List<Point<int>> getNeighbors(int x, int y, int rows, int cols) {
    final neighbors = <Point<int>>[];
    if (y > 0) neighbors.add(Point(x, y - 1)); // Top
    if (x < cols - 1) neighbors.add(Point(x + 1, y)); // Right
    if (y < rows - 1) neighbors.add(Point(x, y + 1)); // Bottom
    if (x > 0) neighbors.add(Point(x - 1, y)); // Left
    return neighbors;
  }

  /// The id owning every occupied cell of [grid], or null when the board is
  /// empty or has several owners.
  String? soleOwnerId(List<List<Cell>> grid) {
    String? owner;
    for (final row in grid) {
      for (final cell in row) {
        final id = cell.ownerId;
        if (id == null) continue;
        if (owner == null) {
          owner = id;
        } else if (owner != id) {
          return null;
        }
      }
    }
    return owner;
  }

  /// Copy of [grid] with one more orb owned by [playerId] at ([x], [y]).
  List<List<Cell>> placeOrb(
    List<List<Cell>> grid,
    int x,
    int y,
    String playerId,
  ) {
    final placed = _copyGrid(grid);
    final cell = placed[y][x];
    placed[y][x] = cell.copyWith(
      atomCount: cell.atomCount + 1,
      ownerId: playerId,
    );
    return placed;
  }

  /// Explodes every critical cell of [grid] at once, or returns null when the
  /// board is stable. Each exploding cell sends one orb to each neighbour,
  /// which [playerId] conquers.
  ExplosionWave? explodeWave(
    List<List<Cell>> grid, {
    required String playerId,
  }) {
    final sources = _criticalCells(grid);
    if (sources.isEmpty) return null;

    final targets = _targetsOf(sources, grid);
    final departed = _copyGrid(grid);
    _depart(departed, sources, targets);
    final landed = _copyGrid(departed);
    _land(landed, targets, playerId);
    return ExplosionWave(
      sources: sources,
      targets: targets,
      departed: departed,
      landed: landed,
    );
  }

  /// Explodes wave after wave, with orbs conquered for [playerId], until
  /// [grid] is stable, and returns the result.
  ///
  /// With [stopWhenSoleOwner] the chain also stops after the first wave that
  /// leaves a single owner on the board: the game is decided and the remaining
  /// explosions are irrelevant. Pass it whenever a win is possible (after the
  /// opening round). Without it the chain runs until the board is stable,
  /// which never happens if the orbs outnumber the board's total capacity.
  List<List<Cell>> resolveChain(
    List<List<Cell>> grid, {
    required String playerId,
    required bool stopWhenSoleOwner,
  }) {
    final working = _copyGrid(grid);
    while (true) {
      final sources = _criticalCells(working);
      if (sources.isEmpty) break;

      final targets = _targetsOf(sources, working);
      _depart(working, sources, targets);
      _land(working, targets, playerId);
      if (stopWhenSoleOwner && soleOwnerId(working) != null) break;
    }
    return working;
  }

  /// Plays [move] for the current player of [state], resolves the whole chain
  /// instantly and advances the turn. For AI look-ahead: no animation states,
  /// no flying orbs. Never mutates [state].
  ///
  /// A win is only possible once the opening round is over, so a lone first
  /// orb on an empty board is not a win.
  GameState simulateMove(GameState state, Point<int> move) {
    final player = state.currentPlayer;
    final placed = placeOrb(state.grid, move.x, move.y, player.id);
    final grid = resolveChain(
      placed,
      playerId: player.id,
      stopWhenSoleOwner: !state.isOpeningRound,
    );
    return nextTurn(
      state.copyWith(grid: grid, totalMoves: state.totalMoves + 1),
      now: state.startTime,
    );
  }

  /// The winner of [state] once its turn counter is past the opening round, if
  /// a single player owns the whole board.
  Player? checkWinner(GameState state) {
    if (state.isGameOver) return state.winner;
    if (state.turnCount <= state.players.length) return null;

    final ownerId = soleOwnerId(state.grid);
    if (ownerId == null) return null;
    return state.players.firstWhere((p) => p.id == ownerId);
  }

  /// Advances to the next player who still owns a cell, or ends the game when
  /// the opening round is over and a single owner remains.
  GameState nextTurn(GameState state, {DateTime? now}) {
    final nextTurnCount = state.turnCount + 1;
    final owners = state.activeOwnerIds;

    if (!state.isOpeningRound && owners.length == 1) {
      final winnerId = owners.first;
      return state.copyWith(
        winner: state.players.firstWhere((p) => p.id == winnerId),
        isGameOver: true,
        isProcessing: false,
        turnCount: nextTurnCount,
        endTime: now ?? DateTime.now(),
      );
    }

    // Everyone plays in the opening round; afterwards only players who still
    // own a cell do.
    final count = state.players.length;
    for (var step = 1; step <= count; step++) {
      final index = (state.currentPlayerIndex + step) % count;
      if (state.isOpeningRound || owners.contains(state.players[index].id)) {
        return state.copyWith(
          currentPlayerIndex: index,
          turnCount: nextTurnCount,
          isProcessing: false,
        );
      }
    }

    // Nobody owns a cell: the player who just moved wins by default.
    return state.copyWith(
      isGameOver: true,
      winner: state.currentPlayer,
      isProcessing: false,
      endTime: now ?? DateTime.now(),
    );
  }

  /// Creates a new game on an empty grid.
  ///
  /// [gridSize] is a key of `AppDimensions.gridSizes` and overrides [rows] and
  /// [cols]; an unknown key throws an [ArgumentError]. Without either, the
  /// board is 10 by 6.
  GameState initializeGame(
    List<Player> players, {
    String? gridSize,
    int? rows,
    int? cols,
    DateTime? startTime,
  }) {
    var r = rows ?? 10;
    var c = cols ?? 6;

    if (gridSize != null) {
      final size = AppDimensions.gridSizes[gridSize];
      if (size == null) {
        throw ArgumentError.value(
          gridSize,
          'gridSize',
          'Unknown grid size, expected one of '
              '${AppDimensions.gridSizes.keys.join(', ')}',
        );
      }
      r = size.$1;
      c = size.$2;
    }

    return GameState(
      grid: _createGrid(r, c),
      players: players,
      startTime: startTime ?? DateTime.now(),
    );
  }

  bool _canPlay(Cell cell, String playerId) =>
      cell.ownerId == null || cell.ownerId == playerId;

  /// Cells over capacity, in row-major order.
  List<Point<int>> _criticalCells(List<List<Cell>> grid) {
    final cells = <Point<int>>[];
    for (var y = 0; y < grid.length; y++) {
      final row = grid[y];
      for (var x = 0; x < row.length; x++) {
        if (row[x].isAtCriticalMass) cells.add(Point(x, y));
      }
    }
    return cells;
  }

  /// Neighbours of each of [sources], index-aligned.
  List<List<Point<int>>> _targetsOf(
    List<Point<int>> sources,
    List<List<Cell>> grid,
  ) {
    final rows = grid.length;
    final cols = grid[0].length;
    return [for (final s in sources) getNeighbors(s.x, s.y, rows, cols)];
  }

  /// Takes from each source the orbs it sends out, one per neighbour.
  void _depart(
    List<List<Cell>> grid,
    List<Point<int>> sources,
    List<List<Point<int>>> targets,
  ) {
    for (var i = 0; i < sources.length; i++) {
      final s = sources[i];
      final cell = grid[s.y][s.x];
      final left = cell.atomCount - targets[i].length;
      grid[s.y][s.x] = cell.copyWith(
        atomCount: left,
        ownerId: left > 0 ? cell.ownerId : null,
      );
    }
  }

  /// Drops one orb of [playerId] on every target, conquering it.
  void _land(
    List<List<Cell>> grid,
    List<List<Point<int>>> targets,
    String playerId,
  ) {
    for (final cellTargets in targets) {
      for (final t in cellTargets) {
        final cell = grid[t.y][t.x];
        grid[t.y][t.x] = cell.copyWith(
          atomCount: cell.atomCount + 1,
          ownerId: playerId,
        );
      }
    }
  }

  List<List<Cell>> _copyGrid(List<List<Cell>> grid) => [
    for (final row in grid) List<Cell>.of(row),
  ];

  List<List<Cell>> _createGrid(int rows, int cols) {
    return List.generate(rows, (y) {
      return List.generate(cols, (x) {
        return Cell(x: x, y: y, capacity: calculateCapacity(x, y, rows, cols));
      });
    });
  }
}

/// One simultaneous explosion of every critical cell on a board.
class ExplosionWave {
  const ExplosionWave({
    required this.sources,
    required this.targets,
    required this.departed,
    required this.landed,
  });

  /// The cells that exploded, in row-major order.
  final List<Point<int>> sources;

  /// Where each source's orbs go, index-aligned with [sources].
  final List<List<Point<int>>> targets;

  /// The board while the orbs are in flight: sources emptied, nothing landed.
  final List<List<Cell>> departed;

  /// The board once every orb has landed.
  final List<List<Cell>> landed;
}
