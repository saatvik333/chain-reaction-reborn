import 'dart:convert';

import 'package:chain_reaction/features/shop/data/services/purchase_ledger.dart';
import 'package:flutter_test/flutter_test.dart';

import '../shop_fakes.dart';

void main() {
  late FakeSecureStorage storage;
  late PurchaseLedger ledger;

  setUp(() {
    storage = FakeSecureStorage();
    ledger = PurchaseLedger(storage: storage);
  });

  test('records purchases by key and reports owned products', () async {
    await ledger.record(purchaseKey: 'a', productId: 'theme_earthy');
    await ledger.record(purchaseKey: 'b', productId: 'theme_pastel');
    await ledger.record(purchaseKey: 'a', productId: 'theme_earthy');

    expect(await ledger.ownedProductIds(), {'theme_earthy', 'theme_pastel'});
    expect(jsonDecode(storage.values[ledgerKey]!), {
      'a': 'theme_earthy',
      'b': 'theme_pastel',
    });
  });

  test('skips malformed entries but keeps the valid ones', () async {
    storage.values[ledgerKey] = jsonEncode({'a': 'theme_earthy', 'b': 42});

    expect(await ledger.ownedProductIds(), {'theme_earthy'});
  });

  test('reads unreadable data as empty', () async {
    storage.values[ledgerKey] = 'not json';

    expect(await ledger.ownedProductIds(), isEmpty);
  });

  test('surfaces storage failures instead of reporting nothing owned', () {
    storage.failReads = true;

    expect(ledger.ownedProductIds, throwsStateError);
  });
}
