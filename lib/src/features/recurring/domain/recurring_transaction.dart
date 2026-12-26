import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';

enum RecurrenceFrequency { daily, weekly, monthly, yearly }

/// A transaction that repeats: rent, salary, subscriptions...
///
/// Occurrence n is computed from [startDate] (not from the previous one), so
/// a series on the 31st falls on the 30th or the 28th in short months and
/// comes back to the 31st afterwards.
class RecurringTransaction {
  RecurringTransaction({
    required this.id,
    required this.type,
    required this.amountInAccountCurr,
    this.transactionCurrency,
    this.amountInTransactionCurr,
    required this.accountId,
    required this.accountCurrency,
    required this.categoryId,
    this.comment,
    required this.frequency,
    this.interval = 1,
    required this.startDate,
    this.endDate,
    this.nextDate,
    this.isActive = true,
  });

  final String id;
  final TransactionType type;
  final double amountInAccountCurr;
  final Currency? transactionCurrency;
  final double? amountInTransactionCurr;
  final String accountId;
  final Currency accountCurrency;
  final String categoryId;
  final String? comment;

  final RecurrenceFrequency frequency;

  /// Every [interval] days / weeks / months / years.
  final int interval;

  /// First occurrence; its day and time are kept for the next ones.
  final DateTime startDate;

  /// Last day an occurrence may fall on (included), or null for no end.
  final DateTime? endDate;

  /// The next occurrence not generated yet; [startDate] when null.
  final DateTime? nextDate;
  final bool isActive;

  DateTime get nextDue => nextDate ?? startDate;

  /// Occurrence number [index] (0 is [startDate]).
  DateTime dateAt(int index) =>
      stepFrom(startDate, frequency, index * interval);

  /// [start] moved by [steps] days / weeks / months / years, keeping its
  /// day (or the month's last: 31 Jan + 1 month is 28/29 Feb) and time.
  static DateTime stepFrom(
    DateTime start,
    RecurrenceFrequency frequency,
    int steps,
  ) {
    final s = start;
    DateTime clamped(int year, int month) => DateTime(
      year,
      month,
      s.day.clamp(1, DateUtils.getDaysInMonth(year, month)),
      s.hour,
      s.minute,
    );
    return switch (frequency) {
      RecurrenceFrequency.daily => DateTime(
        s.year,
        s.month,
        s.day + steps,
        s.hour,
        s.minute,
      ),
      RecurrenceFrequency.weekly => DateTime(
        s.year,
        s.month,
        s.day + 7 * steps,
        s.hour,
        s.minute,
      ),
      // DateTime normalises month 13 to January of the next year.
      RecurrenceFrequency.monthly => clamped(
        DateTime(s.year, s.month + steps).year,
        DateTime(s.year, s.month + steps).month,
      ),
      RecurrenceFrequency.yearly => clamped(s.year + steps, s.month),
    };
  }

  /// The first occurrence strictly after [date].
  DateTime occurrenceAfter(DateTime date) {
    for (var i = 0; ; i++) {
      final occurrence = dateAt(i);
      if (occurrence.isAfter(date)) return occurrence;
    }
  }

  /// Paused, or past its end date: nothing more will be created.
  bool get isEnded => endsBefore(nextDue);

  bool endsBefore(DateTime date) {
    final end = endDate;
    if (end == null) return false;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).isAfter(DateTime(end.year, end.month, end.day));
  }

  /// Same series and date: the same id on every device, so two phones
  /// generating the same occurrence produce one transaction once synced.
  String occurrenceId(DateTime date) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '$id-${date.year}${two(date.month)}${two(date.day)}';
  }

  Transaction transactionOn(DateTime date) => Transaction(
    id: occurrenceId(date),
    comment: comment,
    categoryId: categoryId,
    type: type,
    date: date,
    accountId: accountId,
    accountCurrency: accountCurrency,
    transactionCurrency: transactionCurrency,
    amountInAccountCurr: amountInAccountCurr,
    amountInTransactionCurr: amountInTransactionCurr,
    recurringId: id,
  );

  RecurringTransaction copyWith({
    double? amountInAccountCurr,
    double? amountInTransactionCurr,
    String? comment,
    RecurrenceFrequency? frequency,
    int? interval,
    DateTime? startDate,
    DateTime? Function()? endDate,
    DateTime? nextDate,
    bool? isActive,
  }) {
    return RecurringTransaction(
      id: id,
      type: type,
      amountInAccountCurr: amountInAccountCurr ?? this.amountInAccountCurr,
      transactionCurrency: transactionCurrency,
      amountInTransactionCurr:
          amountInTransactionCurr ?? this.amountInTransactionCurr,
      accountId: accountId,
      accountCurrency: accountCurrency,
      categoryId: categoryId,
      comment: comment ?? this.comment,
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      startDate: startDate ?? this.startDate,
      // A function so the end date can be removed (set to null).
      endDate: endDate != null ? endDate() : this.endDate,
      nextDate: nextDate ?? this.nextDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
