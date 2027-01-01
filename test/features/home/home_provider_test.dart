import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/features/game/domain/entities/player.dart';
import 'package:chain_reaction/features/home/presentation/providers/home_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;
  late HomeNotifier notifier;

  HomeState state() => container.read(homeProvider);

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    notifier = container.read(homeProvider.notifier);
  });

  test('starts as a 2-player local game on a medium grid', () {
    expect(state().selectedMode, GameMode.localMultiplayer);
    expect(state().playerCount, 2);
    expect(state().aiDifficulty, AIDifficulty.medium);
    expect(state().currentGridSize, 'medium');
  });

  test('grid size keys are exactly the keys the game accepts', () {
    expect(HomeState.gridSizeKeys, AppDimensions.gridSizes.keys.toList());
  });

  test('player count is kept within its limits', () {
    notifier.setPlayerCount(HomeState.minPlayers - 5);
    expect(state().playerCount, HomeState.minPlayers);

    notifier.setPlayerCount(5);
    expect(state().playerCount, 5);

    notifier.setPlayerCount(HomeState.maxPlayers + 5);
    expect(state().playerCount, HomeState.maxPlayers);
  });

  test('grid size index is kept inside the known sizes', () {
    notifier.setGridSizeIndex(99);
    expect(state().currentGridSize, 'x_large');

    notifier.setGridSizeIndex(-4);
    expect(state().currentGridSize, 'x_small');
  });

  test('each mode keeps its own settings while the other is selected', () {
    notifier
      ..setPlayerCount(6)
      ..setDifficulty(AIDifficulty.god)
      ..setMode(GameMode.vsComputer);
    expect(state().selectedMode, GameMode.vsComputer);
    expect(state().aiDifficulty, AIDifficulty.god);

    notifier.setMode(GameMode.localMultiplayer);
    expect(state().playerCount, 6);
    expect(state().aiDifficulty, AIDifficulty.god);
  });
}
