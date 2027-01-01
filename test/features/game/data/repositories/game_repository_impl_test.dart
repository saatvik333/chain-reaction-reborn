import 'dart:convert';

import 'package:chain_reaction/features/game/data/repositories/game_repository_impl.dart';
import 'package:chain_reaction/features/game/domain/entities/game_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils/test_helpers.dart';

const _key = 'active_game_state';

/// Preferences whose storage is broken.
class _FailingPrefs implements SharedPreferences {
  @override
  String? getString(String key) => throw StateError('read failed');

  @override
  Future<bool> setString(String key, String value) =>
      Future.error(StateError('write failed'));

  @override
  Future<bool> remove(String key) => Future.error(StateError('remove failed'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late SharedPreferences prefs;
  late GameRepositoryImpl repository;
  late GameState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repository = GameRepositoryImpl(prefs);
    state = boardState(['1a 2b .', '. . 1a'], turnCount: 4);
  });

  /// The saved value with its envelope replaced by [envelope].
  Future<void> store(Object envelope) =>
      prefs.setString(_key, jsonEncode(envelope));

  group('GameRepositoryImpl', () {
    test('loads what was saved', () async {
      await repository.saveGame(state);

      expect(repository.loadGame(), state);
    });

    test('keeps only the latest save', () async {
      await repository.saveGame(state);
      final later = state.copyWith(turnCount: 5, currentPlayerIndex: 1);
      await repository.saveGame(later);

      expect(repository.loadGame(), later);
    });

    test('writes a versioned envelope', () async {
      await repository.saveGame(state);

      final stored = jsonDecode(prefs.getString(_key)!) as Map<String, dynamic>;
      expect(stored['version'], GameRepositoryImpl.schemaVersion);
      expect(
        GameState.fromJson(stored['state'] as Map<String, dynamic>),
        state,
      );
    });

    test('loads nothing when there is no save', () {
      expect(repository.loadGame(), isNull);
    });

    test('clearGame removes the save', () async {
      await repository.saveGame(state);

      await repository.clearGame();

      expect(prefs.containsKey(_key), isFalse);
      expect(repository.loadGame(), isNull);
    });

    group('unreadable saves are dropped', () {
      test('text that is not JSON', () async {
        await prefs.setString(_key, '{not json');

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a value of the wrong type', () async {
        await prefs.setInt(_key, 3);

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a save from before the envelope existed', () async {
        await prefs.setString(_key, jsonEncode(state.toJson()));

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a save from another schema version', () async {
        await store({
          'version': GameRepositoryImpl.schemaVersion + 1,
          'state': state.toJson(),
        });

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a state with missing fields', () async {
        await store({
          'version': GameRepositoryImpl.schemaVersion,
          'state': {'grid': <dynamic>[]},
        });

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a board whose rows differ in length', () async {
        final json =
            jsonDecode(jsonEncode(state.toJson())) as Map<String, dynamic>;
        (json['grid'] as List<dynamic>)[0] = [
          ((json['grid'] as List<dynamic>)[0] as List<dynamic>).first,
        ];
        await store({
          'version': GameRepositoryImpl.schemaVersion,
          'state': json,
        });

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });

      test('a cell owned by someone who is not playing', () async {
        final stranger = boardState(['1c .', '. .']);
        await store({
          'version': GameRepositoryImpl.schemaVersion,
          'state': stranger.toJson(),
        });

        expect(repository.loadGame(), isNull);
        expect(prefs.containsKey(_key), isFalse);
      });
    });

    group('storage errors', () {
      final broken = GameRepositoryImpl(_FailingPrefs());

      test('saving does not throw', () async {
        await expectLater(broken.saveGame(state), completes);
      });

      test('loading returns null', () {
        expect(broken.loadGame(), isNull);
      });

      test('clearing does not throw', () async {
        await expectLater(broken.clearGame(), completes);
      });
    });
  });
}
