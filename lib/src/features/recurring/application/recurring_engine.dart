import 'package:matumizi/src/features/account/data/account_repository.dart';
import 'package:matumizi/src/features/recurring/data/recurring_repository.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/authentication/data/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Creates the transactions of recurring series that have fallen due, and
/// updates the balances. Run when the app opens and comes back to the
/// foreground: an app not opened for three months catches up three rents.
class RecurringEngine {
  RecurringEngine({
    required this.recurring,
    required this.transactions,
    required this.accounts,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final RecurringRepository recurring;
  final TransactionRepository transactions;
  final AccountRepository accounts;
  final DateTime Function() _clock;

  /// Safety net for a daily series left for years: the rest comes next run.
  static const maxPerRun = 1000;

  bool _running = false;

  /// Returns how many transactions were created.
  Future<int> run() async {
    // The app can trigger it twice in a row (open + resume).
    if (_running) return 0;
    _running = true;
    try {
      final now = _clock();
      var created = 0;

      for (final series in recurring.getAll()) {
        if (!series.isActive) continue;
        if (accounts.getById(series.accountId) == null) continue;

        var due = series.nextDue;
        while (!due.isAfter(now) &&
            !series.endsBefore(due) &&
            created < maxPerRun) {
          final transaction = series.transactionOn(due);
          // Already there: generated on another device and synced.
          if (transactions.getById(transaction.id) == null) {
            await accounts.updateAccountBalance(
              transaction.accountId,
              transaction.amountInAccountCurr,
              transaction.type,
            );
            await transactions.saveTransaction(transaction);
            created++;
          }
          due = series.occurrenceAfter(due);
        }

        if (due != series.nextDue) {
          await recurring.save(series.copyWith(nextDate: due));
        }
      }
      return created;
    } finally {
      _running = false;
    }
  }
}

/// Null when signed out.
final recurringEngineProvider = Provider<RecurringEngine?>((ref) {
  if (ref.watch(sessionProvider) == null) return null;
  return RecurringEngine(
    recurring: ref.watch(recurringRepositoryProvider),
    transactions: ref.watch(transactionRepositoryProvider),
    accounts: ref.watch(accountsRepositoryProvider),
  );
});
