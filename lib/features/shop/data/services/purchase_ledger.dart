import 'dart:convert';
import 'dart:developer';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// On-device record of the theme packs the store confirmed, kept in secure
/// storage so owned themes stay unlocked offline.
///
/// The store stays the source of truth: every purchase sync records again
/// whatever the store reports, so a lost or unreadable ledger rebuilds itself.
class PurchaseLedger {
  PurchaseLedger({this._storage = const FlutterSecureStorage()});

  static const String _key = 'theme_entitlements';

  final FlutterSecureStorage _storage;

  /// Product IDs with at least one recorded purchase.
  ///
  /// Throws when secure storage itself fails.
  Future<Set<String>> ownedProductIds() async =>
      (await _readEntries()).values.toSet();

  /// Records that the purchase identified by [purchaseKey] unlocked
  /// [productId]. Recording the same purchase again is a no-op.
  ///
  /// Throws when secure storage fails; the caller must then not complete the
  /// purchase with the store.
  Future<void> record({
    required String purchaseKey,
    required String productId,
  }) async {
    final entries = await _readEntries();
    if (entries[purchaseKey] == productId) return;
    entries[purchaseKey] = productId;
    await _storage.write(key: _key, value: jsonEncode(entries));
  }

  /// Purchase key → product ID. Entries that don't parse are skipped; an
  /// unreadable ledger reads as empty and the next store sync rebuilds it.
  Future<Map<String, String>> _readEntries() async {
    final raw = await _storage.read(key: _key);
    if (raw == null) return {};

    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException catch (e) {
      log('Purchase ledger is not valid JSON; starting over: $e');
      return {};
    }
    if (decoded is! Map<String, dynamic>) {
      log('Purchase ledger has an unexpected shape; starting over');
      return {};
    }
    return {
      for (final entry in decoded.entries)
        if (entry.value case final String productId) entry.key: productId,
    };
  }
}
