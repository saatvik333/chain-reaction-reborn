import 'dart:async';

import 'package:chain_reaction/features/settings/presentation/providers/settings_providers.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Longest custom player name, in characters (grapheme clusters).
const kMaxPlayerNameLength = 16;

/// Custom player names, keyed by 1-based player index.
@immutable
class PlayerNamesState {
  const PlayerNamesState([Map<int, String>? names])
    : _names = names ?? const {};
  final Map<int, String> _names;

  /// The custom names, keyed by 1-based player index.
  Map<int, String> get names => Map.unmodifiable(_names);

  /// The name shown for player [index] (1-based): the custom name, or the
  /// localized default ("Player 2").
  String displayName(int index, AppLocalizations l10n) =>
      _names[index] ?? l10n.defaultPlayerName(index);

  /// A copy where player [index] is called [name] (see
  /// [PlayerNamesNotifier.updateName]).
  PlayerNamesState withUpdatedName(int index, String name) {
    final newNames = Map<int, String>.from(_names);
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      newNames.remove(index);
    } else {
      newNames[index] = trimmed.characters
          .take(kMaxPlayerNameLength)
          .toString()
          .trimRight();
    }
    return PlayerNamesState(newNames);
  }
}

/// Notifier for managing player names; names persist across launches.
class PlayerNamesNotifier extends Notifier<PlayerNamesState> {
  @override
  PlayerNamesState build() =>
      PlayerNamesState(ref.watch(settingsRepositoryProvider).getPlayerNames());

  /// Names player [index] (1-based). The name is trimmed and cut to
  /// [kMaxPlayerNameLength] characters; an empty name restores the default.
  void updateName(int index, String name) {
    state = state.withUpdatedName(index, name);
    _save();
  }

  /// Restores every player's default name.
  void resetNames() {
    state = const PlayerNamesState();
    _save();
  }

  void _save() => unawaited(
    ref.read(settingsRepositoryProvider).setPlayerNames(state.names),
  );
}

/// Main player names provider.
final playerNamesProvider =
    NotifierProvider<PlayerNamesNotifier, PlayerNamesState>(
      PlayerNamesNotifier.new,
    );
