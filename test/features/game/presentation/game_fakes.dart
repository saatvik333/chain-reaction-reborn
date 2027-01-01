import 'dart:async';
import 'dart:math';

import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/errors/domain_exceptions.dart';
import 'package:chain_reaction/core/services/haptic/haptic_service.dart';
import 'package:chain_reaction/features/game/domain/ai/ai_service.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/game/domain/logic/game_rules.dart';
import 'package:chain_reaction/features/game/domain/repositories/game_repository.dart';
import 'package:chain_reaction/features/game/domain/usecases/place_atom.dart';
import 'package:chain_reaction/features/game/presentation/providers/game_providers.dart';
import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:flutter_riverpod/misc.dart';

import '../../settings/fake_settings_repository.dart';

/// In-memory [GameRepository].
class FakeGameRepository implements GameRepository {
  FakeGameRepository([this.savedState]);

  GameState? savedState;
  int saveCount = 0;

  @override
  Future<void> saveGame(GameState state) async {
    saveCount++;
    savedState = state;
  }

  @override
  GameState? loadGame() => savedState;

  @override
  Future<void> clearGame() async => savedState = null;
}

/// Computer player whose moves the test controls.
class FakeAIService implements AIService {
  /// Picks the move; may throw. Defaults to [lastEmptyCell], which keeps the
  /// computer away from a human playing from the top.
  Point<int> Function(GameState state)? chooseMove;

  /// When set, every move waits for it to complete.
  Completer<void>? gate;

  int calls = 0;

  @override
  Future<Point<int>> getMove(GameState state, Player player) async {
    calls++;
    final gate = this.gate;
    if (gate != null) await gate.future;
    return (chooseMove ?? lastEmptyCell)(state);
  }
}

/// Throws the way `AIService` does when it has no move.
Never failAIMove(GameState _) => throw const AIException('Simulated failure');

/// The first empty cell in row-major order.
Point<int> firstEmptyCell(GameState state) => _emptyCells(state).first;

/// The last empty cell in row-major order.
Point<int> lastEmptyCell(GameState state) => _emptyCells(state).last;

Iterable<Point<int>> _emptyCells(GameState state) sync* {
  for (var y = 0; y < state.rows; y++) {
    for (var x = 0; x < state.cols; x++) {
      if (state.grid[y][x].ownerId == null) yield Point(x, y);
    }
  }
}

/// Records which vibration patterns were played.
class FakeHapticService implements HapticService {
  final calls = <String>[];

  @override
  Future<void> lightImpact() async => calls.add('light');

  @override
  Future<void> mediumImpact() async => calls.add('medium');

  @override
  Future<void> heavyImpact() async => calls.add('heavy');

  @override
  Future<void> explosionPattern() async => calls.add('explosion');
}

/// The real use case, recording the flight duration of every move and
/// failing the moves [failWhen] selects.
class RecordingPlaceAtomUseCase extends PlaceAtomUseCase {
  RecordingPlaceAtomUseCase() : super(const GameRules());

  final flightDurations = <Duration>[];
  bool Function(GameState before)? failWhen;

  @override
  Stream<GameState> call(
    GameState state,
    int x,
    int y, {
    Duration flightDuration = const Duration(
      milliseconds: AppDimensions.flightDurationMs,
    ),
  }) {
    flightDurations.add(flightDuration);
    if (failWhen?.call(state) ?? false) {
      return Stream.error(StateError('Simulated move failure'));
    }
    return super.call(state, x, y, flightDuration: flightDuration);
  }
}

/// Provider overrides for a game backed by the given fakes.
List<Override> gameOverrides({
  required FakeGameRepository repository,
  FakeAIService? ai,
  FakeHapticService? haptics,
  PlaceAtomUseCase? placeAtom,
  FakeSettingsRepository? settings,
}) => [
  gameRepositoryProvider.overrideWithValue(repository),
  aiServiceProvider.overrideWithValue(ai ?? FakeAIService()),
  hapticServiceProvider.overrideWithValue(haptics ?? FakeHapticService()),
  settingsRepositoryProvider.overrideWithValue(
    settings ?? FakeSettingsRepository(),
  ),
  if (placeAtom != null) placeAtomUseCaseProvider.overrideWithValue(placeAtom),
];

Player human(int number) => Player(
  id: 'player_$number',
  name: 'P$number',
  color: 0xFF000000 + number,
);

Player computer(int number) => Player(
  id: 'player_$number',
  name: 'Computer',
  color: 0xFF000000 + number,
  type: PlayerType.ai,
  difficulty: AIDifficulty.easy,
);

/// Lets every pending microtask run (stream events, fake AI replies, saves).
Future<void> settle() => Future<void>.delayed(Duration.zero);
