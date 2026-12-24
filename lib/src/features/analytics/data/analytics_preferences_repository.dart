import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';

/// The "Usage statistics" switch, on by default. Stored in the phone's
/// `preferences` box: a choice for this phone, not the account. Without the
/// box (tests) it reads the default and saves nothing.
class AnalyticsPreferencesRepository {
  AnalyticsPreferencesRepository(this._preferences);

  static const enabledKey = 'analyticsEnabled';

  final Box<String>? _preferences;

  bool get enabled => _preferences?.get(enabledKey) != 'false';

  Future<void> saveEnabled(bool enabled) async =>
      _preferences?.put(enabledKey, '$enabled');
}

final analyticsPreferencesRepositoryProvider =
    Provider<AnalyticsPreferencesRepository>(
      (ref) => AnalyticsPreferencesRepository(
        Hive.isBoxOpen(HiveDataStore.preferencesBoxName)
            ? Hive.box<String>(HiveDataStore.preferencesBoxName)
            : null,
      ),
    );
