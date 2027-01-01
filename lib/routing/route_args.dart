import 'package:chain_reaction/features/game/domain/entities/player.dart';

/// Arguments for the game route: start a new game or resume the saved one.
sealed class GameRouteArgs {
  const GameRouteArgs();
}

/// Starts a new game with the given configuration.
final class NewGameArgs extends GameRouteArgs {
  const NewGameArgs({
    required this.playerCount,
    required this.gridSize,
    this.aiDifficulty,
  });

  final int playerCount;

  /// Key into `AppDimensions.gridSizes` (e.g. `'medium'`).
  final String gridSize;

  /// Non-null when player 2 is the computer.
  final AIDifficulty? aiDifficulty;
}

/// Resumes the game saved by `GameRepository`.
final class ResumeGameArgs extends GameRouteArgs {
  const ResumeGameArgs();
}

class WinnerRouteArgs {
  const WinnerRouteArgs({
    required this.winnerPlayerIndex,
    required this.winnerName,
    required this.totalMoves,
    required this.gameDuration,
    required this.territoryPercentage,
    required this.playAgain,
  });

  final int winnerPlayerIndex;
  final String winnerName;
  final int totalMoves;
  final String gameDuration;
  final int territoryPercentage;

  /// Configuration "Play again" starts.
  final NewGameArgs playAgain;
}
