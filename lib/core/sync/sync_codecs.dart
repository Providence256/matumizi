import 'dart:convert';

import 'package:expense_tracker/features/budget/domain/budget.dart';
import 'package:expense_tracker/features/debts/domain/debt.dart';
import 'package:expense_tracker/features/goals/domain/savings_goal.dart';
import 'package:expense_tracker/features/recurring/domain/recurring_transaction.dart';
import 'package:expense_tracker/features/reminder/domain/reminder.dart';
import 'package:expense_tracker/features/reminder/presentation/widgets/reminder_frequency_chips.dart';
import 'package:expense_tracker/features/transfer/domain/transfer.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/category.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:flutter/material.dart';

typedef Json = Map<String, Object?>;

/// How one model goes to and from the cloud.
///
/// Methods, not public function fields: codecs are used through
/// `SyncCodec<dynamic>` (a list of collections of different types), and
/// reading a `(Account) => String` field through that type fails at
/// runtime, while calling a method is checked correctly.
class SyncCodec<T> {
  const SyncCodec({
    required String Function(T) idOf,
    required Json Function(T) encode,
    required T Function(Json) decode,
    T Function(T remote, T local)? keepLocal,
  }) : _idOf = idOf,
       _encode = encode,
       _decode = decode,
       _keepLocal = keepLocal;

  final String Function(T) _idOf;
  final Json Function(T) _encode;
  final T Function(Json) _decode;
  final T Function(T remote, T local)? _keepLocal;

  String idOf(T value) => _idOf(value);

  Json encode(T value) => _encode(value);

  T decode(Json json) => _decode(json);

  /// [remote] with what isn't synced put back from [local] (a computed
  /// balance, attachments that only exist on this device).
  T keepLocal(T remote, T local) =>
      _keepLocal == null ? remote : _keepLocal(remote, local);
}

/// Same content gives the same text, whatever the key order or number type
/// Firestore hands back: used to tell real changes from echoes.
String canonicalJson(Object? value) => jsonEncode(_canonical(value));

Object? _canonical(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => '$k').toList()..sort();
    return {for (final k in keys) k: _canonical(value[k])};
  }
  if (value is List) return value.map(_canonical).toList();
  if (value is double && value == value.roundToDouble()) return value.toInt();
  return value;
}

double _double(Object? value) => (value as num).toDouble();
double? _doubleOrNull(Object? value) => (value as num?)?.toDouble();
DateTime _date(Object? value) =>
    DateTime.fromMillisecondsSinceEpoch((value as num).toInt());

Json _currency(Currency c) => {
  'code': c.code,
  'name': c.name,
  'symbol': c.symbol,
  'flag': c.flag,
};

Currency _decodeCurrency(Object? value) {
  final json = value as Map;
  return Currency(
    code: json['code'] as String,
    name: json['name'] as String,
    symbol: json['symbol'] as String?,
    flag: json['flag'] as String?,
  );
}

Currency? _decodeCurrencyOrNull(Object? value) =>
    value == null ? null : _decodeCurrency(value);

final accountCodec = SyncCodec<Account>(
  idOf: (a) => a.id,
  // The balance is not synced: each device rebuilds it from the opening
  // balance and the transactions, so concurrent edits can't overwrite it.
  encode: (a) => {
    'id': a.id,
    'name': a.name,
    'currency': _currency(a.currency),
    'openingBalance': a.openingBalance,
    'iconName': a.iconName,
    'iconColor': a.iconColor.toARGB32(),
    'isDefault': a.isDefault,
  },
  decode: (json) {
    final opening = _double(json['openingBalance']);
    return Account(
      id: json['id'] as String,
      name: json['name'] as String,
      currency: _decodeCurrency(json['currency']),
      balance: opening,
      openingBalance: opening,
      iconName: json['iconName'] as String,
      iconColor: Color((json['iconColor'] as num).toInt()),
      isDefault: json['isDefault'] as bool? ?? false,
    );
  },
  keepLocal: (remote, local) => remote.copyWith(balance: local.balance),
);

final categoryCodec = SyncCodec<Category>(
  idOf: (c) => c.id,
  encode: (c) => {
    'id': c.id,
    'title': c.title,
    'iconName': c.iconName,
    'iconColor': c.iconColor.toARGB32(),
    'categoryType': c.categoryType.name,
  },
  decode: (json) => Category(
    id: json['id'] as String,
    title: json['title'] as String,
    iconName: json['iconName'] as String,
    iconColor: Color((json['iconColor'] as num).toInt()),
    categoryType: TransactionType.values.byName(json['categoryType'] as String),
  ),
);

final transactionCodec = SyncCodec<Transaction>(
  idOf: (t) => t.id,
  // Attachments are files on this device only: their paths aren't synced.
  encode: (t) => {
    'id': t.id,
    'comment': t.comment,
    'categoryId': t.categoryId,
    'type': t.type.name,
    'date': t.date.millisecondsSinceEpoch,
    'accountId': t.accountId,
    'accountCurrency': _currency(t.accountCurrency),
    'transactionCurrency': t.transactionCurrency == null
        ? null
        : _currency(t.transactionCurrency!),
    'amountInAccountCurr': t.amountInAccountCurr,
    'amountInTransactionCurr': t.amountInTransactionCurr,
    'recurringId': t.recurringId,
  },
  decode: (json) => Transaction(
    id: json['id'] as String,
    comment: json['comment'] as String?,
    categoryId: json['categoryId'] as String,
    type: TransactionType.values.byName(json['type'] as String),
    date: _date(json['date']),
    accountId: json['accountId'] as String,
    accountCurrency: _decodeCurrency(json['accountCurrency']),
    transactionCurrency: _decodeCurrencyOrNull(json['transactionCurrency']),
    amountInAccountCurr: _double(json['amountInAccountCurr']),
    amountInTransactionCurr: _doubleOrNull(json['amountInTransactionCurr']),
    recurringId: json['recurringId'] as String?,
  ),
  keepLocal: (remote, local) => Transaction(
    id: remote.id,
    comment: remote.comment,
    categoryId: remote.categoryId,
    images: local.images,
    type: remote.type,
    date: remote.date,
    accountId: remote.accountId,
    accountCurrency: remote.accountCurrency,
    transactionCurrency: remote.transactionCurrency,
    amountInAccountCurr: remote.amountInAccountCurr,
    amountInTransactionCurr: remote.amountInTransactionCurr,
    recurringId: remote.recurringId,
  ),
);

final transferCodec = SyncCodec<Transfer>(
  idOf: (t) => t.id,
  encode: (t) => {
    'id': t.id,
    'fromAccountId': t.fromAccountId,
    'toAccountId': t.toAccountId,
    'fromCurrency': _currency(t.fromCurrency),
    'toCurrency': _currency(t.toCurrency),
    'amountFrom': t.amountFrom,
    'amountTo': t.amountTo,
    'date': t.date.millisecondsSinceEpoch,
    'comment': t.comment,
  },
  decode: (json) => Transfer(
    id: json['id'] as String,
    fromAccountId: json['fromAccountId'] as String,
    toAccountId: json['toAccountId'] as String,
    fromCurrency: _decodeCurrency(json['fromCurrency']),
    toCurrency: _decodeCurrency(json['toCurrency']),
    amountFrom: _double(json['amountFrom']),
    amountTo: _double(json['amountTo']),
    date: _date(json['date']),
    comment: json['comment'] as String?,
  ),
);

final budgetCodec = SyncCodec<Budget>(
  idOf: (b) => b.id,
  encode: (b) => {
    'id': b.id,
    'name': b.name,
    'amount': b.amount,
    'currency': _currency(b.currency),
    'period': b.period.name,
    'categoryIds': b.categoryIds,
    'createdAt': b.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => Budget(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: _double(json['amount']),
    currency: _decodeCurrency(json['currency']),
    period: BudgetPeriod.values.byName(json['period'] as String),
    categoryIds: (json['categoryIds'] as List).cast<String>(),
    createdAt: _date(json['createdAt']),
  ),
);

final reminderCodec = SyncCodec<Reminder>(
  idOf: (r) => r.id,
  encode: (r) => {
    'id': r.id,
    'name': r.name,
    'option': r.option.name,
    'date': r.date.millisecondsSinceEpoch,
    'hour': r.time.hour,
    'minute': r.time.minute,
    'comment': r.comment,
    'isActive': r.isActive,
  },
  decode: (json) => Reminder(
    id: json['id'] as String,
    name: json['name'] as String,
    option: FrequencyOptions.values.byName(json['option'] as String),
    date: _date(json['date']),
    time: TimeOfDay(
      hour: (json['hour'] as num).toInt(),
      minute: (json['minute'] as num).toInt(),
    ),
    comment: json['comment'] as String,
    isActive: json['isActive'] as bool? ?? false,
  ),
);

final recurringCodec = SyncCodec<RecurringTransaction>(
  idOf: (r) => r.id,
  encode: (r) => {
    'id': r.id,
    'type': r.type.name,
    'amountInAccountCurr': r.amountInAccountCurr,
    'transactionCurrency': r.transactionCurrency == null
        ? null
        : _currency(r.transactionCurrency!),
    'amountInTransactionCurr': r.amountInTransactionCurr,
    'accountId': r.accountId,
    'accountCurrency': _currency(r.accountCurrency),
    'categoryId': r.categoryId,
    'comment': r.comment,
    'frequency': r.frequency.name,
    'interval': r.interval,
    'startDate': r.startDate.millisecondsSinceEpoch,
    'endDate': r.endDate?.millisecondsSinceEpoch,
    'nextDate': r.nextDate?.millisecondsSinceEpoch,
    'isActive': r.isActive,
  },
  decode: (json) => RecurringTransaction(
    id: json['id'] as String,
    type: TransactionType.values.byName(json['type'] as String),
    amountInAccountCurr: _double(json['amountInAccountCurr']),
    transactionCurrency: _decodeCurrencyOrNull(json['transactionCurrency']),
    amountInTransactionCurr: _doubleOrNull(json['amountInTransactionCurr']),
    accountId: json['accountId'] as String,
    accountCurrency: _decodeCurrency(json['accountCurrency']),
    categoryId: json['categoryId'] as String,
    comment: json['comment'] as String?,
    frequency: RecurrenceFrequency.values.byName(json['frequency'] as String),
    interval: (json['interval'] as num).toInt(),
    startDate: _date(json['startDate']),
    endDate: json['endDate'] == null ? null : _date(json['endDate']),
    nextDate: json['nextDate'] == null ? null : _date(json['nextDate']),
    isActive: json['isActive'] as bool? ?? true,
  ),
);

final goalCodec = SyncCodec<SavingsGoal>(
  idOf: (g) => g.id,
  encode: (g) => {
    'id': g.id,
    'name': g.name,
    'target': g.target,
    'currency': _currency(g.currency),
    'deadline': g.deadline?.millisecondsSinceEpoch,
    'color': g.color.toARGB32(),
    'createdAt': g.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => SavingsGoal(
    id: json['id'] as String,
    name: json['name'] as String,
    target: _double(json['target']),
    currency: _decodeCurrency(json['currency']),
    deadline: json['deadline'] == null ? null : _date(json['deadline']),
    color: Color((json['color'] as num).toInt()),
    createdAt: _date(json['createdAt']),
  ),
);

final goalContributionCodec = SyncCodec<GoalContribution>(
  idOf: (c) => c.id,
  encode: (c) => {
    'id': c.id,
    'goalId': c.goalId,
    'amount': c.amount,
    'date': c.date.millisecondsSinceEpoch,
    'note': c.note,
  },
  decode: (json) => GoalContribution(
    id: json['id'] as String,
    goalId: json['goalId'] as String,
    amount: _double(json['amount']),
    date: _date(json['date']),
    note: json['note'] as String?,
  ),
);

final debtCodec = SyncCodec<Debt>(
  idOf: (d) => d.id,
  encode: (d) => {
    'id': d.id,
    'direction': d.direction.name,
    'person': d.person,
    'amount': d.amount,
    'currency': _currency(d.currency),
    'date': d.date.millisecondsSinceEpoch,
    'dueDate': d.dueDate?.millisecondsSinceEpoch,
    'note': d.note,
    'createdAt': d.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => Debt(
    id: json['id'] as String,
    direction: DebtDirection.values.byName(json['direction'] as String),
    person: json['person'] as String,
    amount: _double(json['amount']),
    currency: _decodeCurrency(json['currency']),
    date: _date(json['date']),
    dueDate: json['dueDate'] == null ? null : _date(json['dueDate']),
    note: json['note'] as String?,
    createdAt: _date(json['createdAt']),
  ),
);

final debtPaymentCodec = SyncCodec<DebtPayment>(
  idOf: (p) => p.id,
  encode: (p) => {
    'id': p.id,
    'debtId': p.debtId,
    'amount': p.amount,
    'date': p.date.millisecondsSinceEpoch,
    'note': p.note,
  },
  decode: (json) => DebtPayment(
    id: json['id'] as String,
    debtId: json['debtId'] as String,
    amount: _double(json['amount']),
    date: _date(json['date']),
    note: json['note'] as String?,
  ),
);

/// The default currency, as stored in the user's settings document.
Json encodeCurrency(Currency c) => _currency(c);
Currency decodeCurrency(Object? json) => _decodeCurrency(json);
