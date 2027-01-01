import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';

extension AIDifficultyLabel on AIDifficulty {
  String label(AppLocalizations l10n) => switch (this) {
    AIDifficulty.easy => l10n.difficultyEasy,
    AIDifficulty.medium => l10n.difficultyMedium,
    AIDifficulty.hard => l10n.difficultyHard,
    AIDifficulty.extreme => l10n.difficultyExtreme,
    AIDifficulty.god => l10n.difficultyGod,
  };
}

/// Localized name of an `AppDimensions.gridSizes` key.
String localizedGridSize(AppLocalizations l10n, String key) => switch (key) {
  'x_small' => l10n.gridSizeXSmall,
  'small' => l10n.gridSizeSmall,
  'medium' => l10n.gridSizeMedium,
  'large' => l10n.gridSizeLarge,
  'x_large' => l10n.gridSizeXLarge,
  _ => key,
};

/// One-line description of a saved game, e.g. "2 players · Medium grid".
String savedGameSummary(AppLocalizations l10n, GameState game) {
  final key = game.gridSizeKey;
  final gridSize = key == null
      ? '${game.rows}×${game.cols}'
      : localizedGridSize(l10n, key);
  final computer = game.players.where((p) => p.isAI).firstOrNull;

  if (computer == null) {
    return l10n.savedGameSummaryLocal(game.players.length, gridSize);
  }
  return l10n.savedGameSummaryComputer(
    l10n.vsComputer,
    (computer.difficulty ?? AIDifficulty.medium).label(l10n),
    gridSize,
  );
}
