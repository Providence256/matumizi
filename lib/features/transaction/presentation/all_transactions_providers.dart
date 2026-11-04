import 'package:expense_tracker/core/application/exchange_rate_service.dart';
import 'package:expense_tracker/core/utils/convert_currency_helper.dart';
import 'package:expense_tracker/features/category/data/category_repository.dart';
import 'package:expense_tracker/features/category/domain/category_title.dart';
import 'package:expense_tracker/features/transaction/data/transaction_repository.dart';
import 'package:expense_tracker/features/transaction/domain/transaction_filter.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/service/currency_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final transactionFilterProvider = StateProvider.autoDispose<TransactionFilter>(
  (ref) => const TransactionFilter(),
);

/// Transactions matching the current search and filters, newest first.
final filteredTransactionsProvider =
    Provider.autoDispose<AsyncValue<List<Transaction>>>((ref) {
      final filter = ref.watch(transactionFilterProvider);
      final categories = ref.watch(categoriesListProvider).value ?? const [];
      final titles = {for (final c in categories) c.id: c.searchableTitle()};

      return ref
          .watch(transactionListProvider)
          .whenData(
            (transactions) => filter.apply(
              transactions,
              now: DateTime.now(),
              categoryTitle: (id) => titles[id] ?? '',
            ),
          );
    });

/// Income and expense totals of the filtered list, in the default currency.
final filteredTotalsProvider =
    Provider.autoDispose<({double income, double expense, int unconverted})?>((
      ref,
    ) {
      final transactions = ref.watch(filteredTransactionsProvider).value;
      if (transactions == null) return null;

      final currency = ref.watch(defaultCurrencyProvider);
      final rates =
          ref.watch(exchangeRatesProvider(currency.code)).value?.rates ??
          const <String, double>{};

      var income = 0.0;
      var expense = 0.0;
      var unconverted = 0;
      for (final t in transactions) {
        final amount = CurrencyConverter.convert(
          amount: t.amountInAccountCurr,
          rates: rates,
          from: t.accountCurrency.code,
          to: currency.code,
        );
        if (amount == null) {
          unconverted++;
        } else if (t.type == TransactionType.income) {
          income += amount;
        } else {
          expense += amount;
        }
      }
      return (income: income, expense: expense, unconverted: unconverted);
    });
