import 'package:clock/clock.dart';
import 'package:matumizi/src/features/currency/application/exchange_rate_service.dart';
import 'package:matumizi/src/utils/convert_currency_helper.dart';
import 'package:matumizi/src/features/overview/domain/month_summary.dart';
import 'package:matumizi/src/features/overview/domain/period_report.dart';
import 'package:matumizi/src/features/overview/domain/reports.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/transaction/data/transaction_repository.dart';
import 'package:matumizi/src/features/currency/application/currency_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First day of the current month.
DateTime currentMonth() {
  final now = clock.now();
  return DateTime(now.year, now.month);
}

/// The transactions, with how to convert each to the default currency.
/// Shared by every report so they all use the same rates.
final _convertibleTransactionsProvider =
    Provider.autoDispose<
      AsyncValue<
        ({
          List<Transaction> transactions,
          double? Function(Transaction) convert,
        })
      >
    >((ref) {
      final transactionsAsync = ref.watch(transactionListProvider);
      final defaultCurrency = ref.watch(defaultCurrencyProvider);
      final ratesAsync = ref.watch(exchangeRatesProvider(defaultCurrency.code));

      if (transactionsAsync.hasError) {
        return AsyncError(
          transactionsAsync.error!,
          transactionsAsync.stackTrace ?? StackTrace.current,
        );
      }
      final transactions = transactionsAsync.value;
      if (transactions == null) return const AsyncLoading();

      // Wait for the rates rather than briefly showing wrong totals. If they
      // fail (offline, no cache), foreign amounts are reported as unconverted.
      final needsRates = transactions.any(
        (t) => t.accountCurrency.code != defaultCurrency.code,
      );
      if (needsRates && ratesAsync.isLoading) return const AsyncLoading();

      final rates = ratesAsync.value?.rates ?? const <String, double>{};
      return AsyncData((
        transactions: transactions,
        convert: (t) => CurrencyConverter.convert(
          amount: t.amountInAccountCurr,
          rates: rates,
          from: t.accountCurrency.code,
          to: defaultCurrency.code,
        ),
      ));
    });

/// Totals of [month] converted to the default currency.
final monthSummaryProvider = Provider.autoDispose
    .family<AsyncValue<MonthSummary>, DateTime>((ref, month) {
      return ref
          .watch(_convertibleTransactionsProvider)
          .whenData(
            (data) => MonthSummary.compute(
              transactions: data.transactions,
              month: month,
              toDefaultCurrency: data.convert,
            ),
          );
    });

/// Totals of the [months] months ending with [lastMonth].
final periodReportProvider = Provider.autoDispose
    .family<AsyncValue<PeriodReport>, ({DateTime lastMonth, int months})>((
      ref,
      period,
    ) {
      return ref
          .watch(_convertibleTransactionsProvider)
          .whenData(
            (data) => PeriodReport([
              for (final month in monthsEndingAt(
                period.lastMonth,
                count: period.months,
              ))
                MonthSummary.compute(
                  transactions: data.transactions,
                  month: month,
                  toDefaultCurrency: data.convert,
                ),
            ]),
          );
    });

/// Totals of the current month, for the Home screen.
final currentMonthSummaryProvider =
    Provider.autoDispose<AsyncValue<MonthSummary>>(
      (ref) => ref.watch(monthSummaryProvider(currentMonth())),
    );
