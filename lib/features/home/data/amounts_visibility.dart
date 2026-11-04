import 'package:expense_tracker/persistence/hive_data_store.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive/hive.dart';

/// "Hide amounts" on the Home card (the eye icon), for checking the app in
/// public. Remembered on this phone.
class AmountsHiddenController extends StateNotifier<bool> {
  AmountsHiddenController(this._preferences)
    : super(_preferences.get(_key) == 'true');

  final Box<String> _preferences;
  static const _key = 'amountsHidden';

  Future<void> toggle() async {
    state = !state;
    await _preferences.put(_key, '$state');
  }
}

final amountsHiddenProvider =
    StateNotifierProvider<AmountsHiddenController, bool>(
      (ref) =>
          AmountsHiddenController(ref.watch(dataStoreProvider).preferences),
    );

/// What replaces an amount while hidden.
const hiddenAmount = '••••••';
