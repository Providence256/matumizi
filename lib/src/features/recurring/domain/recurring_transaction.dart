import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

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

class RecurringTransactionAdapter extends TypeAdapter<RecurringTransaction> {
  @override
  final int typeId = 9;

  @override
  RecurringTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecurringTransaction(
      id: fields[0] as String,
      type: fields[1] as TransactionType,
      amountInAccountCurr: fields[2] as double,
      transactionCurrency: fields[3] as Currency?,
      amountInTransactionCurr: fields[4] as double?,
      accountId: fields[5] as String,
      accountCurrency: fields[6] as Currency,
      categoryId: fields[7] as String,
      comment: fields[8] as String?,
      // Stored by name so reordering the enum can't corrupt data.
      frequency: RecurrenceFrequency.values.byName(fields[9] as String),
      interval: fields[10] as int,
      startDate: fields[11] as DateTime,
      endDate: fields[12] as DateTime?,
      nextDate: fields[13] as DateTime?,
      isActive: fields[14] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, RecurringTransaction obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.type)
      ..writeByte(2)
      ..write(obj.amountInAccountCurr)
      ..writeByte(3)
      ..write(obj.transactionCurrency)
      ..writeByte(4)
      ..write(obj.amountInTransactionCurr)
      ..writeByte(5)
      ..write(obj.accountId)
      ..writeByte(6)
      ..write(obj.accountCurrency)
      ..writeByte(7)
      ..write(obj.categoryId)
      ..writeByte(8)
      ..write(obj.comment)
      ..writeByte(9)
      ..write(obj.frequency.name)
      ..writeByte(10)
      ..write(obj.interval)
      ..writeByte(11)
      ..write(obj.startDate)
      ..writeByte(12)
      ..write(obj.endDate)
      ..writeByte(13)
      ..write(obj.nextDate)
      ..writeByte(14)
      ..write(obj.isActive);
  }
}
