import 'package:matumizi/src/exceptions/app_exception.dart';
import 'package:matumizi/src/features/account/domain/balance_calculator.dart';
import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/adapters.dart';

class AccountRepository {
  AccountRepository(this._box);
  final Box<Account> _box;

  List<Account> getAll() => _box.values.toList();

  Account? getById(String id) {
    for (final account in _box.values) {
      if (account.id == id) return account;
    }
    return null;
  }

  Stream<List<Account>> watchAll() =>
      _box.watch().map((_) => _box.values.toList());

  ValueListenable<Box<Account>> listenable() => _box.listenable();

  Future<void> addEditAccount(Account account) async {
    final index = getAll().indexWhere((a) => a.id == account.id);

    if (index >= 0) {
      // Editing the balance by hand moves the opening balance by the same
      // amount: transactions keep explaining the rest.
      final stored = _box.getAt(index)!;
      await _box.putAt(
        index,
        account.copyWith(
          openingBalance:
              stored.openingBalance + (account.balance - stored.balance),
        ),
      );
    } else {
      await _box.add(account.copyWith(openingBalance: account.balance));
    }
  }

  /// Rebuilds every balance from its opening balance and [transactions] /
  /// [transfers]; only accounts whose balance changes are written.
  Future<void> recomputeBalances(
    Iterable<Transaction> transactions,
    Iterable<Transfer> transfers,
  ) async {
    final effects = BalanceCalculator.effects(transactions, transfers);
    for (var i = 0; i < _box.length; i++) {
      final account = _box.getAt(i)!;
      final balance = BalanceCalculator.balanceOf(account, effects);
      if ((balance - account.balance).abs() > 0.004) {
        await _box.putAt(i, account.copyWith(balance: balance));
      }
    }
  }

  Future<void> deleteAccount(Account account) async {
    final index = getAll().indexWhere((a) => a.id == account.id);

    if (index >= 0) {
      await _box.deleteAt(index);
    }
  }

  /// Moves money between the two accounts of [transfer], using the balances
  /// currently stored in Hive (not the snapshots held by the transfer).
  /// Throws an [AppException] before writing anything if it can't apply.
  Future<void> transfer(Transfer transfer) async {
    if (transfer.fromAccountId == transfer.toAccountId) {
      throw AppException.sameAccounts;
    }

    final accounts = getAll();

    final fromIndex = accounts.indexWhere(
      (a) => a.id == transfer.fromAccountId,
    );

    final toIndex = accounts.indexWhere((a) => a.id == transfer.toAccountId);

    if (fromIndex < 0 || toIndex < 0) {
      throw AppException.accountNotFound;
    }

    final from = accounts[fromIndex];
    final to = accounts[toIndex];

    if (from.balance < transfer.amountFrom) {
      throw AppException.insufficientBalance;
    }

    final updateFrom = from.copyWith(
      balance: from.balance - transfer.amountFrom,
    );

    final updateTo = to.copyWith(balance: to.balance + transfer.amountTo);

    await _box.putAt(fromIndex, updateFrom);
    await _box.putAt(toIndex, updateTo);
  }

  /// Undoes the balance changes made by a previously applied [transfer].
  Future<void> revertTransfer(Transfer transfer) async {
    final accounts = getAll();

    final fromIndex = accounts.indexWhere(
      (a) => a.id == transfer.fromAccountId,
    );
    final toIndex = accounts.indexWhere((a) => a.id == transfer.toAccountId);

    if (fromIndex >= 0) {
      final from = accounts[fromIndex];
      await _box.putAt(
        fromIndex,
        from.copyWith(balance: from.balance + transfer.amountFrom),
      );
    }

    if (toIndex >= 0) {
      final to = accounts[toIndex];
      await _box.putAt(
        toIndex,
        to.copyWith(balance: to.balance - transfer.amountTo),
      );
    }
  }

  Future<void> updateAccountBalance(
    String accountId,
    double amount,
    TransactionType type,
  ) async {
    final index = getAll().indexWhere((a) => a.id == accountId);
    if (index < 0) {
      throw AppException.accountNotFound;
    }

    // Start from the stored account, never from a form snapshot that may be
    // stale.
    final stored = _box.getAt(index)!;
    final newBalance = type == TransactionType.expense
        ? stored.balance - amount
        : stored.balance + amount;

    await _box.putAt(index, stored.copyWith(balance: newBalance));
  }
}

final accountsRepositoryProvider = Provider<AccountRepository>((ref) {
  final box = userBox<Account>(ref, HiveDataStore.accountBoxName);

  return AccountRepository(box);
});
