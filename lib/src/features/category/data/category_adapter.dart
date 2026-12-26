// How Category is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:flutter/widgets.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

class CategoryAdapter extends TypeAdapter<Category> {
  @override
  final int typeId = 1;

  @override
  Category read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Category(
      id: fields[0] as String,
      title: fields[1] as String,
      iconName: fields[2] as String,
      iconColor: fields[3] as Color,
      categoryType: fields[4] as TransactionType,
    );
  }

  @override
  void write(BinaryWriter writer, Category obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.iconName)
      ..writeByte(3)
      ..write(obj.iconColor)
      ..writeByte(4)
      ..write(obj.categoryType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
