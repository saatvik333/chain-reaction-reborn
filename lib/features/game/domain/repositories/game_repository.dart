import 'package:chain_reaction/features/game/domain/entities/game_state.dart';

/// Persists the game in progress so it can be resumed later.
///
/// Storage failures never reach the caller: they are logged and the game
/// carries on.
abstract class GameRepository {
  /// Stores [state], replacing any earlier save.
  Future<void> saveGame(GameState state);

  /// The saved game, or null if there is none or it cannot be read. Read
  /// synchronously, so the first frame that needs it has it. Data that
  /// cannot be read (corrupt, or written by an incompatible version) is
  /// deleted in the background.
  GameState? loadGame();

  /// Deletes the saved game, if any.
  Future<void> clearGame();
}
