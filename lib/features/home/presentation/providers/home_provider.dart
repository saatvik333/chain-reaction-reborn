import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_provider.freezed.dart';
part 'home_provider.g.dart';

enum GameMode { localMultiplayer, vsComputer }

/// What Home would start: the mode, the settings of each mode and the board.
///
/// The settings of the mode that is not selected are kept, so switching back
/// finds them as they were.
@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    required GameMode selectedMode,
    required int playerCount,
    required AIDifficulty aiDifficulty,
    required int gridSizeIndex,
  }) = _HomeState;
  const HomeState._();

  factory HomeState.initial() {
    return const HomeState(
      selectedMode: GameMode.localMultiplayer,
      playerCount: minPlayers,
      aiDifficulty: AIDifficulty.medium,
      gridSizeIndex: 2,
    );
  }

  static const int minPlayers = 2;
  static const int maxPlayers = 8;

  /// Grid size keys in display order: the keys of [AppDimensions.gridSizes],
  /// which is also what the game route expects.
  static final List<String> gridSizeKeys = AppDimensions.gridSizes.keys.toList(
    growable: false,
  );

  String get currentGridSize => gridSizeKeys[gridSizeIndex];
}

@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  HomeState build() {
    return HomeState.initial();
  }

  void setMode(GameMode mode) {
    state = state.copyWith(selectedMode: mode);
  }

  /// Selects [count] players, kept within [HomeState.minPlayers] and
  /// [HomeState.maxPlayers].
  void setPlayerCount(int count) {
    state = state.copyWith(
      playerCount: count.clamp(HomeState.minPlayers, HomeState.maxPlayers),
    );
  }

  void setDifficulty(AIDifficulty difficulty) {
    state = state.copyWith(aiDifficulty: difficulty);
  }

  /// Selects the grid size at [index] of [HomeState.gridSizeKeys], kept in
  /// range.
  void setGridSizeIndex(int index) {
    state = state.copyWith(
      gridSizeIndex: index.clamp(0, HomeState.gridSizeKeys.length - 1),
    );
  }
}
