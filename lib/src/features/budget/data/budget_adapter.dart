// How Budget is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/budget/domain/budget.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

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
