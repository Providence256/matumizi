import 'package:matumizi/src/utils/local_storage/hive_data_store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Whether amounts are hidden, remembered on this phone (`preferences`
/// box).
class AmountsVisibilityRepository {
  AmountsVisibilityRepository(this._preferences);

  static const _key = 'amountsHidden';

  final Box<String> _preferences;

  bool loadHidden() => _preferences.get(_key) == 'true';

  Future<void> saveHidden(bool hidden) => _preferences.put(_key, '$hidden');
}

final amountsVisibilityRepositoryProvider =
    Provider<AmountsVisibilityRepository>(
      (ref) =>
          AmountsVisibilityRepository(ref.watch(dataStoreProvider).preferences),
    );
