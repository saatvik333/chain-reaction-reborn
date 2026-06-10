import 'package:chain_reaction/features/game/domain/entities/player.dart';

class GameRouteArgs {
  const GameRouteArgs({
    required this.playerCount,
    required this.gridSize,
    this.aiDifficulty,
    this.isResuming = false,
  });

  final int playerCount;
  final String gridSize;
  final AIDifficulty? aiDifficulty;
  final bool isResuming;
}

class WinnerRouteArgs {
  const WinnerRouteArgs({
    required this.winnerPlayerIndex,
    required this.winnerName,
    required this.totalMoves,
    required this.gameDuration,
    required this.territoryPercentage,
    required this.playerCount,
    required this.gridSize,
    this.aiDifficulty,
  });

  final int winnerPlayerIndex;
  final String winnerName;
  final int totalMoves;
  final String gameDuration;
  final int territoryPercentage;
  final int playerCount;
  final String gridSize;
  final AIDifficulty? aiDifficulty;
}
