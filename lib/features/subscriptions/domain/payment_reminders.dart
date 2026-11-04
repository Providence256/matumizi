import 'package:expense_tracker/core/utils/money_format.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/subscriptions/domain/subscription_costs.dart';
import 'package:expense_tracker/l10n/app_localizations.dart';

enum PaymentReminderKind { subscription, debt }

/// A notification to schedule: the day before a subscription is charged,
/// or the day a debt should be paid back.
class PaymentReminder {
  const PaymentReminder({
    required this.key,
    required this.kind,
    required this.at,
    required this.title,
    required this.body,
  });

  /// Same reminder, same key: gives it a stable notification id.
  final String key;
  final PaymentReminderKind kind;
  final DateTime at;
  final String title;
  final String body;
}

/// Hour of the evening reminder before a charge, and of the morning one on
/// a debt's due date.
const subscriptionReminderHour = 18;
const debtReminderHour = 9;

/// iOS keeps at most 64 pending notifications for the whole app.
const maxPaymentReminders = 40;

/// The reminders to schedule from [now], soonest first.
List<PaymentReminder> plannedPaymentReminders({
  required Iterable<RecurringTransaction> series,
  required Iterable<DebtProgress> debts,
  required String Function(RecurringTransaction series) nameOf,
  required AppLocalizations l10n,
  required DateTime now,
}) {
  final horizon = now.add(const Duration(days: 60));
  final reminders = <PaymentReminder>[];

  for (final s in upcomingSubscriptions(series)) {
    // The next charges of this series within the horizon.
    var charge = s.nextDue;
    for (var i = 0; i < 12 && !charge.isAfter(horizon); i++) {
      if (s.endsBefore(charge)) break;
      final eve = DateTime(
        charge.year,
        charge.month,
        charge.day - 1,
        subscriptionReminderHour,
      );
      if (eve.isAfter(now)) {
        reminders.add(
          PaymentReminder(
            key: 'subscription-${s.occurrenceId(charge)}',
            kind: PaymentReminderKind.subscription,
            at: eve,
            title: l10n.subscriptionReminderTitle(nameOf(s)),
            body: l10n.subscriptionReminderBody(
              MoneyFormat.format(s.amountInAccountCurr, s.accountCurrency),
            ),
          ),
        );
      }
      charge = s.occurrenceAfter(charge);
    }
  }

  for (final d in debts) {
    final due = d.dueDate;
    if (due == null || d.isSettled) continue;
    final at = DateTime(due.year, due.month, due.day, debtReminderHour);
    if (!at.isAfter(now) || at.isAfter(horizon)) continue;
    final amount = MoneyFormat.format(d.remaining, d.debt.currency);
    reminders.add(
      PaymentReminder(
        key: 'debt-${d.debt.id}',
        kind: PaymentReminderKind.debt,
        at: at,
        title: l10n.debtDueReminderTitle,
        body: d.debt.direction == DebtDirection.lent
            ? l10n.debtDueLentBody(d.debt.person, amount)
            : l10n.debtDueBorrowedBody(d.debt.person, amount),
      ),
    );
  }

  reminders.sort((a, b) => a.at.compareTo(b.at));
  return reminders.take(maxPaymentReminders).toList();
}
