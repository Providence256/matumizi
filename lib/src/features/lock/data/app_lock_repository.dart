import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matumizi/src/features/lock/data/secure_store.dart';
import 'package:matumizi/src/features/lock/domain/app_lock_state.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';

/// The lock's settings and the hashed PIN, in the phone's secure storage
/// (Keychain / Keystore). Never synced.
class AppLockRepository {
  AppLockRepository(this._store);

  final SecureStore _store;

  static const _hashKey = 'lock_pin_hash';
  static const _saltKey = 'lock_pin_salt';
  static const _biometricsKey = 'lock_biometrics';
  static const _delayKey = 'lock_delay';
  static const _failedKey = 'lock_failed';
  static const _untilKey = 'lock_until';

  /// The saved settings; locked from the start when the lock is on.
  Future<AppLockState> load() async {
    final enabled = await _store.read(_hashKey) != null;
    final until = int.tryParse(await _store.read(_untilKey) ?? '');
    return AppLockState(
      enabled: enabled,
      biometrics: await _store.read(_biometricsKey) == 'true',
      delay:
          LockDelay.values.asNameMap()[await _store.read(_delayKey)] ??
          LockDelay.oneMinute,
      locked: enabled,
      failedAttempts: int.tryParse(await _store.read(_failedKey) ?? '') ?? 0,
      lockedUntil: until == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(until),
    );
  }

  /// Saves a new PIN, hashed with a new salt.
  Future<void> savePin(String pin) async {
    final salt = newSalt();
    await _store.write(_saltKey, salt);
    await _store.write(_hashKey, hashPin(pin, salt));
  }

  /// Whether [pin] is the saved PIN.
  Future<bool> matchesPin(String pin) async {
    final salt = await _store.read(_saltKey);
    final hash = await _store.read(_hashKey);
    return salt != null && hash != null && hashPin(pin, salt) == hash;
  }

  /// Forgets the PIN and every setting.
  Future<void> clear() async {
    for (final key in [
      _hashKey,
      _saltKey,
      _biometricsKey,
      _delayKey,
      _failedKey,
      _untilKey,
    ]) {
      await _store.delete(key);
    }
  }

  Future<void> saveBiometrics(bool value) =>
      _store.write(_biometricsKey, '$value');

  Future<void> saveDelay(LockDelay delay) =>
      _store.write(_delayKey, delay.name);

  /// Wrong PINs in a row, and the end of the wait they caused.
  Future<void> saveFailures(int failed, DateTime? until) async {
    if (failed == 0) {
      await _store.delete(_failedKey);
      await _store.delete(_untilKey);
      return;
    }
    await _store.write(_failedKey, '$failed');
    if (until != null) {
      await _store.write(_untilKey, '${until.millisecondsSinceEpoch}');
    }
  }
}

final appLockRepositoryProvider = Provider<AppLockRepository>(
  (ref) => AppLockRepository(FlutterSecureStore()),
);
