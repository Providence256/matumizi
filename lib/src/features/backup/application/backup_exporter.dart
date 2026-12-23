import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/backup/domain/backup_format.dart';
import 'package:matumizi/src/features/currency/domain/currency.dart';
import 'package:matumizi/src/features/sync/application/sync_service.dart';
import 'package:matumizi/src/features/sync/application/user_collections.dart';
import 'package:matumizi/src/features/sync/data/sync_codecs.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// Builds the full export of the open user's data (see [BackupFormat]).
class BackupExporter {
  BackupExporter({
    required List<SyncCollection<dynamic>> Function() collections,
    required Currency? Function() defaultCurrency,
    DateTime Function()? now,
  }) : _collections = collections,
       _defaultCurrency = defaultCurrency,
       _now = now ?? DateTime.now;

  final List<SyncCollection<dynamic>> Function() _collections;
  final Currency? Function() _defaultCurrency;
  final DateTime Function() _now;

  /// The file's text. [appVersion]: e.g. "1.0.0".
  String export({required String appVersion}) {
    final currency = _defaultCurrency();
    return BackupFormat.encode(
      BackupFormat.build(
        exportedAt: _now(),
        appVersion: appVersion,
        defaultCurrency: currency == null ? null : currencyJson(currency),
        data: {
          for (final collection in _collections())
            collection.name: collection.encodeAll(),
        },
      ),
    );
  }
}

final backupExporterProvider = Provider<BackupExporter>((ref) {
  final dataStore = ref.watch(dataStoreProvider);
  return BackupExporter(
    collections: () => userCollections(dataStore),
    defaultCurrency: () =>
        dataStore
                .box<dynamic>(HiveDataStore.defaultCurrencyBoxName)
                .get(HiveDataStore.defaultCurrencyKey)
            as Currency?,
  );
});
