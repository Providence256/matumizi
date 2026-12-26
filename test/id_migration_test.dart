import 'package:matumizi/src/features/account/data/account_adapter.dart';
import 'package:matumizi/src/features/category/data/category_adapter.dart';
import 'package:matumizi/src/features/currency/data/currency_adapter.dart';
import 'package:matumizi/src/features/transaction/data/transaction_adapter.dart';
import 'package:matumizi/src/features/transfer/data/transfer_adapter.dart';
import 'dart:io';

import 'package:matumizi/src/features/transaction/data/transaction_type_adapter.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/utils/local_storage/adapters/color_adapter.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

final usd = Currency(code: 'USD', name: 'US Dollar', symbol: '\$');
final eur = Currency(code: 'EUR', name: 'Euro', symbol: '€');

final account = Account(
  id: 'acc-1',
  name: 'Main',
  currency: usd,
  balance: 100,
  iconName: 'icon',
  iconColor: Colors.blue,
);
final savings = Account(
  id: 'acc-2',
  name: 'Savings',
  currency: eur,
  balance: 0,
  iconName: 'icon',
  iconColor: Colors.green,
);
const category = Category(
  id: 'cat-1',
  title: 'Food',
  iconName: 'food.svg',
  iconColor: Colors.red,
  categoryType: TransactionType.expense,
);

/// Writes exactly what the old generated TransactionAdapter wrote.
class LegacyTransactionWriter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 0;

  @override
  Transaction read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.comment)
      ..writeByte(2)
      ..write(category)
      ..writeByte(3)
      ..write(obj.images)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(account)
      ..writeByte(7)
      ..write(obj.transactionCurrency)
      ..writeByte(8)
      ..write(obj.amountInAccountCurr)
      ..writeByte(9)
      ..write(obj.amountInTransactionCurr);
  }
}

/// Writes exactly what the old generated TransferAdapter wrote.
class LegacyTransferWriter extends TypeAdapter<Transfer> {
  @override
  final int typeId = 7;

  @override
  Transfer read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, Transfer obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(account)
      ..writeByte(2)
      ..write(savings)
      ..writeByte(3)
      ..write(obj.amountFrom)
      ..writeByte(4)
      ..write(obj.amountTo)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.comment);
  }
}

void main() {
  late Directory dir;

  setUpAll(() {
    Hive.registerAdapter(AccountAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(CurrencyAdapter());
    Hive.registerAdapter(ColorAdapter());
    Hive.registerAdapter(TransactionTypeAdapter());
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('hive_migration_test');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  final date = DateTime(2026, 3, 15, 10, 30);

  test('old transactions are read with ids and frozen currency', () async {
    Hive.registerAdapter(LegacyTransactionWriter(), override: true);
    var box = await Hive.openBox<Transaction>('tx');
    await box.add(
      Transaction(
        id: 'tx-1',
        comment: 'lunch',
        categoryId: '',
        accountId: '',
        accountCurrency: usd,
        type: TransactionType.expense,
        date: date,
        amountInAccountCurr: 12.5,
      ),
    );
    await box.close();

    Hive.registerAdapter(TransactionAdapter(), override: true);
    box = await Hive.openBox<Transaction>('tx');
    final tx = box.getAt(0)!;

    expect(tx.categoryId, 'cat-1');
    expect(tx.accountId, 'acc-1');
    expect(tx.accountCurrency, usd);
    expect(tx.comment, 'lunch');
    expect(tx.amountInAccountCurr, 12.5);
    expect(tx.date, date);

    // Rewriting (what the startup migration does) keeps the same data.
    await box.putAll(box.toMap());
    await box.close();
    box = await Hive.openBox<Transaction>('tx');
    expect(box.getAt(0)!.accountId, 'acc-1');
    expect(box.getAt(0)!.categoryId, 'cat-1');
  });

  test('old transfers are read with ids and frozen currencies', () async {
    Hive.registerAdapter(LegacyTransferWriter(), override: true);
    var box = await Hive.openBox<Transfer>('transfers');
    await box.add(
      Transfer(
        id: 'tr-1',
        fromAccountId: '',
        toAccountId: '',
        fromCurrency: usd,
        toCurrency: usd,
        amountFrom: 10,
        amountTo: 9.2,
        date: date,
      ),
    );
    await box.close();

    Hive.registerAdapter(TransferAdapter(), override: true);
    box = await Hive.openBox<Transfer>('transfers');
    final transfer = box.getAt(0)!;

    expect(transfer.fromAccountId, 'acc-1');
    expect(transfer.toAccountId, 'acc-2');
    expect(transfer.fromCurrency, usd);
    expect(transfer.toCurrency, eur);
    expect(transfer.amountTo, 9.2);
  });
}
