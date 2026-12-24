import 'package:flutter/foundation.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

enum SignUpMethod { email, google }

enum ExportFormat { csv, backup }

/// Something the user did, as Google Analytics receives it: a name and a
/// few values chosen from a list. Never an amount, a name, a note or
/// anything else the user typed (plan, phase 6).
///
/// Names: lowercase with underscores, at most 40 characters (Firebase).
@immutable
class AnalyticsEvent {
  const AnalyticsEvent._(this.name, [this.parameters = const {}]);

  final String name;

  /// Text values only: Firebase takes text or numbers, not booleans.
  final Map<String, String> parameters;

  // The funnel: from sign-up to the first budget.

  factory AnalyticsEvent.signUp(SignUpMethod method) =>
      AnalyticsEvent._('sign_up', {'method': method.name});

  static const firstAccountCreated = AnalyticsEvent._('first_account_created');

  static const firstTransactionAdded = AnalyticsEvent._(
    'first_transaction_added',
  );

  static const firstBudgetCreated = AnalyticsEvent._('first_budget_created');

  // What the app is used for.

  factory AnalyticsEvent.transactionAdded({
    required TransactionType type,
    required bool withPhoto,
    required bool recurring,
  }) => AnalyticsEvent._('transaction_added', {
    'type': type.name,
    'with_photo': _yesNo(withPhoto),
    'recurring': _yesNo(recurring),
  });

  static const transferAdded = AnalyticsEvent._('transfer_added');

  factory AnalyticsEvent.budgetCreated(BudgetPeriod period) =>
      AnalyticsEvent._('budget_created', {'period': period.name});

  static const goalCreated = AnalyticsEvent._('goal_created');

  static const debtCreated = AnalyticsEvent._('debt_created');

  static const reminderCreated = AnalyticsEvent._('reminder_created');

  factory AnalyticsEvent.dataExported(ExportFormat format) =>
      AnalyticsEvent._('data_exported', {'format': format.name});

  static const dataRestored = AnalyticsEvent._('data_restored');

  static const appLockEnabled = AnalyticsEvent._('app_lock_enabled');

  /// "Add a transaction" tapped on the home screen widget.
  static const widgetAddOpened = AnalyticsEvent._('widget_add_opened');

  static String _yesNo(bool value) => value ? 'yes' : 'no';

  @override
  bool operator ==(Object other) =>
      other is AnalyticsEvent &&
      other.name == name &&
      mapEquals(other.parameters, parameters);

  @override
  int get hashCode => Object.hash(
    name,
    Object.hashAllUnordered(
      parameters.entries.map((e) => '${e.key}=${e.value}'),
    ),
  );

  @override
  String toString() => parameters.isEmpty ? name : '$name $parameters';
}

/// What each user is like, to compare groups (Firebase: at most 24 chars).
enum AnalyticsUserProperty {
  language('language'),
  theme('theme'),
  defaultCurrency('default_currency'),

  /// off, pin or biometrics.
  appLock('app_lock');

  const AnalyticsUserProperty(this.key);

  final String key;
}
