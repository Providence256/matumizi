import 'dart:io';

import 'package:flutter/material.dart' show Color;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/application/first_account_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

import 'helpers/fake_analytics.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

Account account(String id, double balance) => Account(
  id: id,
  name: 'Main account',
  currency: eur,
  balance: balance,
  iconName: 'wallet',
  iconColor: const Color(0xFF8635F2),
  isDefault: true,
);

void main() {
  late Directory dir;
  late HiveDataStore store;
  late AccountRepository accounts;
  late FirstAccountService service;
  late FakeAnalyticsClient analytics;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('first_account');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('alice');
    accounts = AccountRepository(
      store.box<Account>(HiveDataStore.accountBoxName),
    );
    analytics = FakeAnalyticsClient();
    service = FirstAccountService(
      accounts: accounts,
      dataStore: store,
      analytics: fakeAnalytics(analytics),
    );
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('saves the account, its balance as the opening one, and marks the '
      'setup done', () async {
    expect(store.didAddFirstAccount(), isFalse);

    await service.create(account('main', 250));

    final saved = accounts.getAll().single;
    expect(saved.id, 'main');
    expect(saved.balance, 250);
    expect(saved.openingBalance, 250);
    expect(store.didAddFirstAccount(), isTrue);
    expect(analytics.events, [AnalyticsEvent.firstAccountCreated]);
  });

  test('accounts already synced from another phone: no second one', () async {
    await accounts.addEditAccount(account('synced', 90));

    await service.create(account('main', 250));

    expect(accounts.getAll().map((a) => a.id), ['synced']);
    expect(store.didAddFirstAccount(), isTrue);
    // Not this user's first account: no event.
    expect(analytics.events, isEmpty);
  });
}
