// How RecurringTransaction is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/recurring/domain/recurring_transaction.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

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
