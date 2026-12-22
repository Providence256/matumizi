import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:hive/hive.dart';

/// Who owes whom.
enum DebtDirection {
  /// Money lent to someone: they owe the user.
  lent,

  /// Money borrowed from someone: the user owes them.
  borrowed,
}

/// Money lent to or borrowed from a person, repaid in one go or in parts.
/// A record of who owes what: account balances don't change.
class Debt {
  Debt({
    required this.id,
    required this.direction,
    required this.person,
    required this.amount,
    required this.currency,
    required this.date,
    this.dueDate,
    this.note,
    required this.createdAt,
  });

  final String id;
  final DebtDirection direction;
  final String person;
  final double amount;
  final Currency currency;

  /// When the money was lent or borrowed.
  final DateTime date;

  /// When it should be paid back, if agreed.
  final DateTime? dueDate;
  final String? note;
  final DateTime createdAt;

  Debt copyWith({
    DebtDirection? direction,
    String? person,
    double? amount,
    Currency? currency,
    DateTime? date,
    DateTime? Function()? dueDate,
    String? Function()? note,
  }) {
    return Debt(
      id: id,
      direction: direction ?? this.direction,
      person: person ?? this.person,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      // Functions so they can be removed (set to null).
      dueDate: dueDate != null ? dueDate() : this.dueDate,
      note: note != null ? note() : this.note,
      createdAt: createdAt,
    );
  }
}

/// Part of a debt paid back. Separate records rather than a running total,
/// so repayments recorded on two phones at once both survive the sync.
class DebtPayment {
  DebtPayment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.date,
    this.note,
  });

  final String id;
  final String debtId;
  final double amount;
  final DateTime date;
  final String? note;
}

/// A debt and where it stands.
class DebtProgress {
  DebtProgress(this.debt, Iterable<DebtPayment> payments)
    : payments = [
        for (final p in payments)
          if (p.debtId == debt.id) p,
      ]..sort((a, b) => b.date.compareTo(a.date)),
      paid = _round(
        payments
            .where((p) => p.debtId == debt.id)
            .fold<double>(0, (sum, p) => sum + p.amount),
      );

  final Debt debt;

  /// Newest first.
  final List<DebtPayment> payments;
  final double paid;

  double get remaining =>
      debt.amount - paid < 0 ? 0 : _round(debt.amount - paid);

  /// 0..1 for the progress bar.
  double get ratio => debt.amount <= 0 ? 0 : (paid / debt.amount).clamp(0, 1);

  bool get isSettled => remaining <= 0;

  /// Not paid back and the due date has passed.
  bool isOverdue(DateTime now) {
    final due = dueDate;
    if (due == null || isSettled) return false;
    return DateTime(now.year, now.month, now.day).isAfter(due);
  }

  DateTime? get dueDate => debt.dueDate;

  static double _round(double value) => (value * 100).roundToDouble() / 100;
}

/// What is still owed, by currency: amounts in different currencies are not
/// added up.
Map<String, double> remainingByCurrency(
  Iterable<DebtProgress> debts,
  DebtDirection direction,
) {
  final totals = <String, double>{};
  for (final d in debts) {
    if (d.debt.direction != direction || d.isSettled) continue;
    final code = d.debt.currency.code;
    totals[code] = (totals[code] ?? 0) + d.remaining;
  }
  return totals;
}

class DebtAdapter extends TypeAdapter<Debt> {
  @override
  final int typeId = 12;

  @override
  Debt read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return Debt(
      id: f[0] as String,
      direction: DebtDirection.values.byName(f[1] as String),
      person: f[2] as String,
      amount: f[3] as double,
      currency: f[4] as Currency,
      date: f[5] as DateTime,
      dueDate: f[6] as DateTime?,
      note: f[7] as String?,
      createdAt: f[8] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Debt obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.direction.name)
      ..writeByte(2)
      ..write(obj.person)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.currency)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.note)
      ..writeByte(8)
      ..write(obj.createdAt);
  }
}

class DebtPaymentAdapter extends TypeAdapter<DebtPayment> {
  @override
  final int typeId = 13;

  @override
  DebtPayment read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return DebtPayment(
      id: f[0] as String,
      debtId: f[1] as String,
      amount: f[2] as double,
      date: f[3] as DateTime,
      note: f[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DebtPayment obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.debtId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.note);
  }
}
