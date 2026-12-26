// The data already saved on users' phones must stay readable. Hive reads
// it with the adapters (`<feature>/data/*_adapter*.dart`): their type ids
// and field numbers must never change.
//
// fixtures/hive_records.json holds the exact bytes the adapters wrote on
// 26 December 2026 for the demo data (every kind of saved data), before
// they moved out of domain/ (plan, task 1.1 bis). Each record must still
// be read as the same kind of data, and written back byte for byte.
//
// ignore_for_file: implementation_imports
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive/src/binary/binary_reader_impl.dart';
import 'package:hive/src/binary/binary_writer_impl.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('hive_compatibility');
    // Registers every adapter, as the app does at start.
    await HiveDataStore().init(path: dir.path);
  });

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  final records =
      (jsonDecode(File('test/fixtures/hive_records.json').readAsStringSync())
              as Map<String, dynamic>)
          .cast<String, List<dynamic>>();

  test('every kind of saved data is in the records', () {
    expect(records.keys, {
      'Account',
      'Category',
      'Transaction',
      'Transfer',
      'Budget',
      'Reminder',
      'RecurringTransaction',
      'SavingsGoal',
      'GoalContribution',
      'Debt',
      'DebtPayment',
      'Currency',
      'ExchangeRates',
    });
  });

  for (final MapEntry(key: type, value: saved) in records.entries) {
    test('$type: read as before and written back identically', () {
      for (final record in saved.cast<String>()) {
        final bytes = base64Decode(record);
        final value = BinaryReaderImpl(bytes, Hive as dynamic).read();
        expect(value.runtimeType.toString(), type);

        final writer = BinaryWriterImpl(Hive as dynamic)..write(value);
        expect(base64Encode(writer.toBytes()), record);
      }
    });
  }
}
