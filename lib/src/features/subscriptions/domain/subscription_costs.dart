import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

/// How many times a series charges per month, on average.
double chargesPerMonth(RecurringTransaction series) {
  final perMonth = switch (series.frequency) {
    RecurrenceFrequency.daily => 365 / 12,
    RecurrenceFrequency.weekly => 52 / 12,
    RecurrenceFrequency.monthly => 1.0,
    RecurrenceFrequency.yearly => 1 / 12,
  };
  return perMonth / (series.interval < 1 ? 1 : series.interval);
}

/// What a series costs per month, in its account's currency.
double monthlyCost(RecurringTransaction series) =>
    _round(series.amountInAccountCurr * chargesPerMonth(series));

/// Subscriptions and bills: recurring expenses still running.
bool isSubscription(RecurringTransaction series) =>
    series.type == TransactionType.expense && !series.isEnded;

/// Running subscriptions, the next charge first.
List<RecurringTransaction> upcomingSubscriptions(
  Iterable<RecurringTransaction> series,
) => [
  for (final s in series)
    if (isSubscription(s) && s.isActive) s,
]..sort((a, b) => a.nextDue.compareTo(b.nextDue));

/// Days from [now] to the next charge: 0 today, 1 tomorrow; negative when it
/// is late (the app has not been opened since).
int daysUntil(RecurringTransaction series, DateTime now) {
  final next = series.nextDue;
  return DateTime(
    next.year,
    next.month,
    next.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
}

/// Monthly total of the running subscriptions in one currency, with
/// [convert] (null when there is no rate: that series is not counted).
({double monthly, int unconverted}) monthlyTotal(
  Iterable<RecurringTransaction> subscriptions,
  double? Function(RecurringTransaction series, double amount) convert,
) {
  var total = 0.0;
  var unconverted = 0;
  for (final s in subscriptions) {
    final converted = convert(s, monthlyCost(s));
    if (converted == null) {
      unconverted++;
    } else {
      total += converted;
    }
  }
  return (monthly: _round(total), unconverted: unconverted);
}

double _round(double value) => (value * 100).roundToDouble() / 100;
