// Reading StateNotifier.state from outside the class is fine in tests.
// ignore_for_file: invalid_use_of_protected_member
import 'dart:io';

import 'package:expense_tracker/features/account/data/account_repository.dart';
import 'package:expense_tracker/features/transfer/data/transfer_repository.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/features/transfer/domain/transfer_form_data.dart';
import 'package:expense_tracker/features/transfer/presentation/transfer_save_notifier.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/color_adapter.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

Account account(String id, double balance, Currency currency) => Account(
  id: id,
  name: id,
  currency: currency,
  balance: balance,
  iconName: 'icon',
  iconColor: Colors.blue,
);

void main() {
  late Directory dir;
  late Box<Account> accountBox;
  late Box<Transfer> transferBox;
  late AccountRepository accountRepo;
  late TransferRepository transferRepo;
  late TransferSaveNotifier notifier;
  var nextId = 0;

  setUpAll(() {
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CurrencyAdapter());
    Hive.registerAdapter(ColorAdapter());
    Hive.registerAdapter(TransferAdapter());
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(dir.path);
    accountBox = await Hive.openBox<Account>('accounts');
    transferBox = await Hive.openBox<Transfer>('transfers');
    accountRepo = AccountRepository(accountBox);
    transferRepo = TransferRepository(transferBox);
    notifier = TransferSaveNotifier(
      repository: transferRepo,
      accountRepo: accountRepo,
      generatedId: () => 'id${nextId++}',
    );

    await accountBox.add(account('a', 100, usd));
    await accountBox.add(account('b', 50, usd));
    await accountBox.add(account('c', 0, eur));
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  double balanceOf(String id) =>
      accountBox.values.firstWhere((a) => a.id == id).balance;

  Account stored(String id) => accountBox.values.firstWhere((a) => a.id == id);

  group('TransferFormData validation', () {
    test('same currency does not need amountTo (used to crash)', () {
      final form = TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 10,
      );
      expect(form.validationError, isNull);
      expect(form.toTransfer('x').amountTo, 10);
    });

    test('different currency requires amountTo', () {
      final form = TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('c'),
        amountFrom: 10,
      );
      expect(form.validationError, isNotNull);
    });
  });

  test('new transfer moves money and is recorded', () async {
    await notifier.createTransfer(
      TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 30,
      ),
    );

    expect(notifier.state.hasError, isFalse);
    expect(balanceOf('a'), 70);
    expect(balanceOf('b'), 80);
    expect(transferBox.length, 1);
  });

  test('insufficient balance leaves no record and no balance change', () async {
    await notifier.createTransfer(
      TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 500,
      ),
    );

    expect(notifier.state.hasError, isTrue);
    expect(balanceOf('a'), 100);
    expect(balanceOf('b'), 50);
    expect(transferBox.length, 0);
  });

  test('editing a transfer replaces it instead of applying it twice', () async {
    await notifier.createTransfer(
      TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 30,
      ),
    );
    final saved = transferBox.values.single;

    await notifier.createTransfer(
      TransferFormData(
        id: saved.id,
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 40,
      ),
    );

    expect(notifier.state.hasError, isFalse);
    expect(balanceOf('a'), 60);
    expect(balanceOf('b'), 90);
    expect(transferBox.length, 1);
    expect(transferBox.values.single.amountFrom, 40);
  });

  test('failed edit restores the original transfer', () async {
    await notifier.createTransfer(
      TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 30,
      ),
    );
    final saved = transferBox.values.single;

    await notifier.createTransfer(
      TransferFormData(
        id: saved.id,
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 1000,
      ),
    );

    expect(notifier.state.hasError, isTrue);
    expect(balanceOf('a'), 70);
    expect(balanceOf('b'), 80);
    expect(transferBox.values.single.amountFrom, 30);
  });

  test('deleting a transfer moves the money back', () async {
    await notifier.createTransfer(
      TransferFormData(
        transferFrom: stored('a'),
        transferTo: stored('b'),
        amountFrom: 30,
      ),
    );

    await notifier.deleteTransfer(transferBox.values.single);

    expect(balanceOf('a'), 100);
    expect(balanceOf('b'), 50);
    expect(transferBox.isEmpty, isTrue);
  });
}
