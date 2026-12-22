import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:matumizi/src/features/authentication/domain/app_user.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/routing/go_router_refresh_listenable_stream.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');
Account cash(double balance) => Account(
  id: 'cash',
  name: 'Cash',
  currency: eur,
  balance: balance,
  iconName: 'wallet',
  iconColor: Colors.green,
);

Future<void> settle() async {
  for (var i = 0; i < 10; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late Directory dir;
  late HiveDataStore store;
  late ProviderContainer container;
  late int refreshes;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('router_refresh_test');
    store = HiveDataStore();
    await store.init(path: dir.path);
    await store.openSession('u1');
    container = ProviderContainer(
      overrides: [
        sessionProvider.overrideWith(() => SessionController.fixed('u1')),
      ],
    );
    final provider = Provider(
      (ref) => RouterRefresh(ref, const Stream<AppUser?>.empty()),
    );
    refreshes = 0;
    container.read(provider).addListener(() => refreshes++);
    await settle();
    refreshes = 0;
  });

  tearDown(() async {
    container.dispose();
    await Hive.close();
    await dir.delete(recursive: true);
  });

  Box<Account> accounts() => store.box<Account>(HiveDataStore.accountBoxName);

  test('the first account ends the setup: the router refreshes', () async {
    await accounts().put('cash', cash(10));
    await settle();

    expect(refreshes, 1);
  });

  test('a balance change does not refresh the router', () async {
    await accounts().put('cash', cash(10));
    await settle();
    refreshes = 0;

    // Saving a transaction rewrites the account's balance.
    await accounts().put('cash', cash(25));
    await accounts().put('cash', cash(40));
    await settle();

    expect(refreshes, 0);
  });

  test('the setup flag from the cloud refreshes the router once', () async {
    final flags = store.box<bool>(HiveDataStore.flagBoxName);
    await flags.put(HiveDataStore.didAddFirstAccountKey, true);
    await flags.put(HiveDataStore.didAddFirstAccountKey, true);
    await settle();

    expect(refreshes, 1);
  });
}
