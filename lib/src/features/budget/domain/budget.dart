import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:hive/hive.dart';

enum BudgetPeriod {
  daily,
  weekly,
  monthly,
  yearly;

  /// The period containing [now], as [start, end) — `end` is exclusive.
  /// Weeks start on Monday.
  ({DateTime start, DateTime end}) rangeFor(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return switch (this) {
      daily => (start: today, end: DateTime(now.year, now.month, now.day + 1)),
      weekly => (
        start: DateTime(now.year, now.month, now.day - (now.weekday - 1)),
        end: DateTime(now.year, now.month, now.day - (now.weekday - 1) + 7),
      ),
      monthly => (
        start: DateTime(now.year, now.month),
        end: DateTime(now.year, now.month + 1),
      ),
      yearly => (start: DateTime(now.year), end: DateTime(now.year + 1)),
    };
  }
}

/// A spending limit that renews every [period].
class Budget {
  Budget({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.period,
    this.categoryIds = const [],
    required this.createdAt,
  });

  final String id;
  final String name;

  /// Limit for one period, in [currency].
  final double amount;
  final Currency currency;
  final BudgetPeriod period;

  /// Expense categories counted by this budget. Empty means all expenses.
  final List<String> categoryIds;
  final DateTime createdAt;

  bool get coversAllExpenses => categoryIds.isEmpty;
}

class BudgetAdapter extends TypeAdapter<Budget> {
  @override
  final int typeId = 8;

  @override
  Budget read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Budget(
      id: fields[0] as String,
      name: fields[1] as String,
      amount: fields[2] as double,
      currency: fields[3] as Currency,
      // Stored by name so reordering the enum can't corrupt data.
      period: BudgetPeriod.values.byName(fields[4] as String),
      categoryIds: (fields[5] as List).cast<String>(),
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Budget obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.currency)
      ..writeByte(4)
      ..write(obj.period.name)
      ..writeByte(5)
      ..write(obj.categoryIds)
      ..writeByte(6)
      ..write(obj.createdAt);
  }
}
