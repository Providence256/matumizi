import 'package:matumizi/src/features/debts/domain/debt.dart';
import 'package:matumizi/src/features/goals/domain/savings_goal.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/reminder/domain/reminder.dart';
import 'package:matumizi/src/features/reminder/domain/frequency_options.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';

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
    date: jsonDate(json['date']),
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
        : currencyJson(r.transactionCurrency!),
    'amountInTransactionCurr': r.amountInTransactionCurr,
    'accountId': r.accountId,
    'accountCurrency': currencyJson(r.accountCurrency),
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
    amountInAccountCurr: jsonDouble(json['amountInAccountCurr']),
    transactionCurrency: currencyFromJsonOrNull(json['transactionCurrency']),
    amountInTransactionCurr: jsonDoubleOrNull(json['amountInTransactionCurr']),
    accountId: json['accountId'] as String,
    accountCurrency: currencyFromJson(json['accountCurrency']),
    categoryId: json['categoryId'] as String,
    comment: json['comment'] as String?,
    frequency: RecurrenceFrequency.values.byName(json['frequency'] as String),
    interval: (json['interval'] as num).toInt(),
    startDate: jsonDate(json['startDate']),
    endDate: json['endDate'] == null ? null : jsonDate(json['endDate']),
    nextDate: json['nextDate'] == null ? null : jsonDate(json['nextDate']),
    isActive: json['isActive'] as bool? ?? true,
  ),
);

final goalCodec = SyncCodec<SavingsGoal>(
  idOf: (g) => g.id,
  encode: (g) => {
    'id': g.id,
    'name': g.name,
    'target': g.target,
    'currency': currencyJson(g.currency),
    'deadline': g.deadline?.millisecondsSinceEpoch,
    'color': g.color.toARGB32(),
    'createdAt': g.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => SavingsGoal(
    id: json['id'] as String,
    name: json['name'] as String,
    target: jsonDouble(json['target']),
    currency: currencyFromJson(json['currency']),
    deadline: json['deadline'] == null ? null : jsonDate(json['deadline']),
    color: Color((json['color'] as num).toInt()),
    createdAt: jsonDate(json['createdAt']),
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
    amount: jsonDouble(json['amount']),
    date: jsonDate(json['date']),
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
    'currency': currencyJson(d.currency),
    'date': d.date.millisecondsSinceEpoch,
    'dueDate': d.dueDate?.millisecondsSinceEpoch,
    'note': d.note,
    'createdAt': d.createdAt.millisecondsSinceEpoch,
  },
  decode: (json) => Debt(
    id: json['id'] as String,
    direction: DebtDirection.values.byName(json['direction'] as String),
    person: json['person'] as String,
    amount: jsonDouble(json['amount']),
    currency: currencyFromJson(json['currency']),
    date: jsonDate(json['date']),
    dueDate: json['dueDate'] == null ? null : jsonDate(json['dueDate']),
    note: json['note'] as String?,
    createdAt: jsonDate(json['createdAt']),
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
    amount: jsonDouble(json['amount']),
    date: jsonDate(json['date']),
    note: json['note'] as String?,
  ),
);
