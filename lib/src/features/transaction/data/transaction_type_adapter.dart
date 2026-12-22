import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TransactionTypeAdapter extends TypeAdapter<TransactionType> {
  @override
  int get typeId => 222;

  @override
  TransactionType read(BinaryReader reader) {
    return TransactionType.values.byName(reader.readString());
  }

  @override
  void write(BinaryWriter writer, TransactionType obj) {
    writer.writeString(obj.name);
  }
}
