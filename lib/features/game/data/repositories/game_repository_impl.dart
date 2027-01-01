import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/repositories/game_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the game as JSON in [SharedPreferences].
///
/// The stored value is `{"version": n, "state": {...}}`. Bump
/// [schemaVersion] whenever [GameState] changes incompatibly; saves from other
/// versions are discarded instead of half-loaded.
class GameRepositoryImpl implements GameRepository {
  GameRepositoryImpl(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyGameState = 'active_game_state';

  /// Version of the stored envelope and the [GameState] layout inside it.
  static const int schemaVersion = 1;

  @override
  Future<void> saveGame(GameState state) async {
    try {
      final envelope = {'version': schemaVersion, 'state': state.toJson()};
      await _prefs.setString(_keyGameState, jsonEncode(envelope));
    } on Object catch (error, stackTrace) {
      _logFailure('save', error, stackTrace);
    }
  }

  @override
  GameState? loadGame() {
    try {
      final raw = _prefs.getString(_keyGameState);
      if (raw == null) return null;
      return _decode(raw);
    } on Object catch (error, stackTrace) {
      _logFailure('load', error, stackTrace);
    }

    // Present but unusable: drop it so it is not tried again.
    unawaited(clearGame());
    return null;
  }

  @override
  Future<void> clearGame() async {
    try {
      await _prefs.remove(_keyGameState);
    } on Object catch (error, stackTrace) {
      _logFailure('clear', error, stackTrace);
    }
  }

  /// The game in [raw]. Throws if it cannot be read, is from another
  /// [schemaVersion] or has a board that does not match its players.
  GameState _decode(String raw) {
    final envelope = jsonDecode(raw) as Map<String, dynamic>;
    if (envelope['version'] != schemaVersion) {
      throw FormatException('Unsupported save version ${envelope['version']}');
    }

    final state = GameState.fromJson(envelope['state'] as Map<String, dynamic>);
    if (!_isConsistent(state)) {
      throw const FormatException('Inconsistent board');
    }
    return state;
  }

  /// Whether the board is rectangular, every cell sits where it says it does
  /// and every owner is a player: what the rules rely on to index the grid.
  bool _isConsistent(GameState state) {
    final playerIds = {for (final p in state.players) p.id};
    for (var y = 0; y < state.rows; y++) {
      final row = state.grid[y];
      if (row.length != state.cols) return false;
      for (var x = 0; x < row.length; x++) {
        final cell = row[x];
        if (cell.x != x || cell.y != y) return false;
        final owner = cell.ownerId;
        if (owner != null && !playerIds.contains(owner)) return false;
      }
    }
    return true;
  }

  void _logFailure(String action, Object error, StackTrace stackTrace) {
    log(
      'Could not $action the saved game',
      name: 'GameRepository',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
