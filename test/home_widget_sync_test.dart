import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/currency/domain/exchange_rates.dart';
import 'package:matumizi/src/features/home_widget/application/home_widget_updater.dart';
import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/features/sync/application/settings_sync.dart';
import 'package:matumizi/src/features/sync/application/user_sync.dart';
import 'package:matumizi/src/features/sync/data/money_codecs.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/utils/money_format.dart';

import 'helpers/fake_remote_store.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
final cdf = Currency(code: 'CDF', name: 'Congolese Franc', symbol: 'FC');

Account account(String id, double balance) => Account(
  id: id,
  name: id,
  currency: eur,
  balance: balance,
  iconName: 'wallet.svg',
  iconColor: Colors.blue,
);

const food = Category(
  id: 'food',
  title: 'Food',
  iconName: 'food.svg',
  iconColor: Colors.green,
  categoryType: TransactionType.expense,
);

class _MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Waits, in real time, until [done] is true (at most 2 s): the sync writes
/// to disk.
Future<void> eventually(bool Function() done) async {
  for (var i = 0; i < 200 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

void main() {
  late Directory dir;
  late HiveDataStore store;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('home_widget_sync_test');
    store = HiveDataStore();
    await store.init(path: dir.path);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  // Another phone changes the default currency and adds an account: the
  // widget shows the new total in the new currency without a restart.
  test('the widget follows what the sync brings', () async {
    final server = FakeServer();
    final otherPhone = FakeDevice(server);
    await store.openSession('alice');
    await store
        .box<Account>(HiveDataStore.accountBoxName)
        .add(account('main', 100));
    await store.setDefaultCurrency(eur);
    final sync = UserSync(
      dataStore: store,
      remoteFor: (_) => FakeDevice(server),
      defaultCategories: () => [food],
    );
    await sync.open('alice');

    final container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => SessionController.fixed('alice')),
        dataStoreProvider.overrideWithValue(store),
        appLocalizationsProvider.overrideWithValue(
          lookupAppLocalizations(const Locale('en')),
        ),
        appLockRepositoryProvider.overrideWithValue(
          AppLockRepository(_MemoryStore()),
        ),
        exchangeRatesProvider.overrideWith(
          (ref, base) async => ExchangeRates(
            base: 'EUR',
            rates: {'EUR': 1, 'CDF': 3000},
            nextUpdateUnix: 4102444800,
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final sent = <HomeWidgetContent>[];
    container.listen(
      homeWidgetContentProvider,
      (_, content) => sent.add(content),
      fireImmediately: true,
    );
    final before = MoneyFormat.format(100, eur);
    await eventually(() => sent.lastOrNull?.balance == before);
    expect(sent.last.balance, before);

    await otherPhone.put(SettingsSync.collection, SettingsSync.docId, {
      'defaultCurrency': encodeCurrency(cdf),
      'didAddFirstAccount': true,
    });
    await otherPhone.put(
      UserSync.accounts,
      'savings',
      accountCodec.encode(account('savings', 50)),
    );

    final after = MoneyFormat.format(150 * 3000, cdf);
    await eventually(() => sent.last.balance == after);
    expect(container.read(defaultCurrencyProvider), cdf);
    expect(sent.last.balance, after);

    await sync.close();
  });
}
