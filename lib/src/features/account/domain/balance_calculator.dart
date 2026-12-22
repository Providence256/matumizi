import 'package:matumizi/src/features/transfer/domain/transfer.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

/// Account balances from the facts: opening balance + income - expenses
/// - money transferred out + money transferred in.
///
/// Stored balances are updated step by step as things are saved; after a
/// sync merges changes made on several devices, they are rebuilt from here
/// so they can't drift.
class BalanceCalculator {
  /// Net effect of [transactions] and [transfers] on each account id.
  static Map<String, double> effects(
    Iterable<Transaction> transactions,
    Iterable<Transfer> transfers,
  ) {
    final net = <String, double>{};
    void add(String accountId, double amount) =>
        net.update(accountId, (v) => v + amount, ifAbsent: () => amount);

    for (final t in transactions) {
      add(
        t.accountId,
        t.type == TransactionType.income
            ? t.amountInAccountCurr
            : -t.amountInAccountCurr,
      );
    }
    for (final t in transfers) {
      add(t.fromAccountId, -t.amountFrom);
      add(t.toAccountId, t.amountTo);
    }
    return net;
  }

  static double balanceOf(Account account, Map<String, double> effects) =>
      _round(account.openingBalance + (effects[account.id] ?? 0));

  /// The opening balance that explains [account]'s current balance.
  static double openingOf(Account account, Map<String, double> effects) =>
      _round(account.balance - (effects[account.id] ?? 0));

  /// Sums of doubles pick up tiny errors (0.1 + 0.2): money has cents.
  static double _round(double value) => (value * 100).roundToDouble() / 100;
}
