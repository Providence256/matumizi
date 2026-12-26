// How Transaction is stored on the device (Hive). The type id and the
// field numbers must never change: the data already saved on users'
// phones is read with them. A new field takes the next free number, and
// must be read as optional (older records don't have it).
import 'package:hive/hive.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';
import 'package:matumizi/src/features/account/domain/account.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';

/// Hand-written (not generated) so it can still read the old format, where
/// the whole Category (field 2) and Account (field 6) were embedded.
/// New records only store ids (fields 10, 11) plus the account currency (12).
class TransactionAdapter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 0;

  @override
  Transaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    final legacyCategory = fields[2] as Category?;
    final legacyAccount = fields[6] as Account?;

    return Transaction(
      id: fields[0] as String,
      comment: fields[1] as String?,
      categoryId: fields[10] as String? ?? legacyCategory!.id,
      images: (fields[3] as List).cast<String>(),
      type: fields[4] as TransactionType,
      date: fields[5] as DateTime,
      accountId: fields[11] as String? ?? legacyAccount!.id,
      accountCurrency: fields[12] as Currency? ?? legacyAccount!.currency,
      transactionCurrency: fields[7] as Currency?,
      amountInAccountCurr: fields[8] as double,
      amountInTransactionCurr: fields[9] as double?,
      recurringId: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.comment)
      ..writeByte(3)
      ..write(obj.images)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.transactionCurrency)
      ..writeByte(8)
      ..write(obj.amountInAccountCurr)
      ..writeByte(9)
      ..write(obj.amountInTransactionCurr)
      ..writeByte(10)
      ..write(obj.categoryId)
      ..writeByte(11)
      ..write(obj.accountId)
      ..writeByte(12)
      ..write(obj.accountCurrency)
      ..writeByte(13)
      ..write(obj.recurringId);
  }
}
