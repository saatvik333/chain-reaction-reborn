// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_state_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Runs one game: moves, turns, the computer player, undo, pause and the save.
///
/// The save is written at every turn boundary and deleted when the game ends.

@ProviderFor(GameNotifier)
final gameProvider = GameNotifierProvider._();

/// Runs one game: moves, turns, the computer player, undo, pause and the save.
///
/// The save is written at every turn boundary and deleted when the game ends.
final class GameNotifierProvider
    extends $NotifierProvider<GameNotifier, GameState?> {
  /// Runs one game: moves, turns, the computer player, undo, pause and the save.
  ///
  /// The save is written at every turn boundary and deleted when the game ends.
  GameNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gameProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gameNotifierHash();

  @$internal
  @override
  GameNotifier create() => GameNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GameState? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GameState?>(value),
    );
  }
}

String _$gameNotifierHash() => r'3a8aa179aea23001e48827af593cf85ad115fd39';

/// Runs one game: moves, turns, the computer player, undo, pause and the save.
///
/// The save is written at every turn boundary and deleted when the game ends.

abstract class _$GameNotifier extends $Notifier<GameState?> {
  GameState? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<GameState?, GameState?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<GameState?, GameState?>,
              GameState?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
