import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/application/accounts_service.dart';
import 'package:matumizi/src/features/account/application/default_account_name.dart';
import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/demo/data/demo_seed.dart';
import 'package:matumizi/src/features/settings/application/app_locale.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

final en = lookupAppLocalizations(const Locale('en'));
final fr = lookupAppLocalizations(const Locale('fr'));

Account account(String name, {bool isDefault = true}) => Account(
  id: name,
  name: name,
  currency: DemoSeed.usd,
  iconName: 'money_bag',
  iconColor: const Color(0xFF7C3AED),
  isDefault: isDefault,
);

void main() {
  test('the name the app gave follows the language', () {
    expect(withLocalizedName(account('Main account'), fr).name, fr.mainAccount);
    expect(
      withLocalizedName(account('Compte principal'), en).name,
      'Main account',
    );
    expect(withLocalizedName(account('Main account'), en).name, 'Main account');
    expect(
      defaultAccountNames,
      containsAll(['Main account', 'Compte principal']),
    );
  });

  test('a name chosen by the user stays', () {
    expect(withLocalizedName(account('Equity Bank'), fr).name, 'Equity Bank');
  });

  test('only the default account is renamed', () {
    final other = account('Main account', isDefault: false);
    expect(withLocalizedName(other, fr).name, 'Main account');
  });

  test(
    'the accounts list shows it in the app language; Hive keeps it',
    () async {
      final dir = await Directory.systemTemp.createTemp('default_name');
      final store = HiveDataStore();
      await store.init(path: dir.path);
      await store.openSession('user');
      final box = store.box<Account>(HiveDataStore.accountBoxName);
      addTearDown(() async {
        await Hive.close();
        await dir.delete(recursive: true);
      });
      await box.add(account('Main account'));

      final container = ProviderContainer(
        overrides: [
          accountsRepositoryProvider.overrideWithValue(AccountRepository(box)),
          appLocalizationsProvider.overrideWithValue(fr),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(accountsProvider).single.name, 'Compte principal');
      expect(box.values.single.name, 'Main account');
    },
  );
}
