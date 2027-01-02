import 'package:chain_reaction/core/services/haptic/haptic_service.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_service.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/domain/repositories/game_repository.dart';
import 'package:chain_reaction/features/game/domain/usecases/usecases.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- Logic Providers ---

final gameRulesProvider = Provider<GameRules>((ref) {
  return const GameRules();
});

// --- Repository Providers ---

/// Provider for the GameRepository.
///
/// This provider throws an [UnimplementedError] by default.
/// It MUST be overridden in the root [ProviderScope] with a valid implementation.
final gameRepositoryProvider = Provider<GameRepository>((ref) {
  throw UnimplementedError('gameRepositoryProvider must be overridden');
});

/// Whether [game] can be resumed: it exists, is not finished, has at least one
/// move played, and is on one of the preset boards (so "Play again" can
/// recreate it).
bool isResumableGame(GameState? game) =>
    game != null &&
    !game.isGameOver &&
    game.totalMoves > 0 &&
    game.gridSizeKey != null;

/// The saved game that can be resumed (see [isResumableGame]), or null. Read
/// synchronously, so the first frame that needs it has it.
///
/// `GameNotifier` invalidates this after every save and every clear.
final Provider<GameState?> savedGameProvider = Provider.autoDispose((ref) {
  final saved = ref.watch(gameRepositoryProvider).loadGame();
  return isResumableGame(saved) ? saved : null;
});

// --- Service Providers ---

/// Provider for the AIService.
final aiServiceProvider = Provider<AIService>((ref) {
  final rules = ref.watch(gameRulesProvider);
  return AIService(rules);
});

/// Provider for the HapticService.
final hapticServiceProvider = Provider<HapticService>((ref) {
  return HapticService();
});

// --- UseCase Providers ---

/// Provider for the PlaceAtomUseCase.
final placeAtomUseCaseProvider = Provider<PlaceAtomUseCase>((ref) {
  final rules = ref.watch(gameRulesProvider);
  return PlaceAtomUseCase(rules);
});
