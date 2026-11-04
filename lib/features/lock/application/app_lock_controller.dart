import 'package:expense_tracker/features/lock/data/biometric_auth.dart';
import 'package:expense_tracker/features/lock/data/secure_store.dart';
import 'package:expense_tracker/features/lock/domain/pin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class AppLockState {
  const AppLockState({
    this.enabled = false,
    this.biometrics = false,
    this.delay = LockDelay.oneMinute,
    this.locked = false,
    this.failedAttempts = 0,
    this.lockedUntil,
  });

  final bool enabled;
  final bool biometrics;
  final LockDelay delay;

  /// The lock screen is showing.
  final bool locked;
  final int failedAttempts;

  /// Too many wrong PINs: no new try before this.
  final DateTime? lockedUntil;

  AppLockState copyWith({
    bool? enabled,
    bool? biometrics,
    LockDelay? delay,
    bool? locked,
    int? failedAttempts,
    DateTime? Function()? lockedUntil,
  }) {
    return AppLockState(
      enabled: enabled ?? this.enabled,
      biometrics: biometrics ?? this.biometrics,
      delay: delay ?? this.delay,
      locked: locked ?? this.locked,
      failedAttempts: failedAttempts ?? this.failedAttempts,
      lockedUntil: lockedUntil != null ? lockedUntil() : this.lockedUntil,
    );
  }
}

enum PinCheck { correct, wrong, throttled }

/// The PIN / biometric lock. Belongs to the phone, not the account: it is
/// not synced, and it is turned off at sign-out.
class AppLockController extends StateNotifier<AppLockState> {
  AppLockController(this._store, this._biometrics, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const AppLockState());

  final SecureStore _store;
  final BiometricAuth _biometrics;
  final DateTime Function() _clock;

  static const _hashKey = 'lock_pin_hash';
  static const _saltKey = 'lock_pin_salt';
  static const _biometricsKey = 'lock_biometrics';
  static const _delayKey = 'lock_delay';
  static const _failedKey = 'lock_failed';
  static const _untilKey = 'lock_until';

  DateTime? _leftAt;

  /// The fingerprint dialog sends the app to the background on some phones:
  /// coming back from it must not lock again.
  bool _authenticating = false;

  /// Reads the settings; locked from the start when the lock is on.
  Future<void> load() async {
    final enabled = await _store.read(_hashKey) != null;
    final until = int.tryParse(await _store.read(_untilKey) ?? '');
    state = AppLockState(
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

  /// Turns the lock on, or changes the PIN.
  Future<void> setPin(String pin) async {
    final salt = newSalt();
    await _store.write(_saltKey, salt);
    await _store.write(_hashKey, hashPin(pin, salt));
    await _saveFailures(0, null);
    state = state.copyWith(enabled: true, locked: false);
  }

  /// Turns the lock off and forgets the PIN.
  Future<void> disable() async {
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
    state = const AppLockState();
  }

  Future<void> setBiometrics(bool value) async {
    await _store.write(_biometricsKey, '$value');
    state = state.copyWith(biometrics: value);
  }

  Future<void> setDelay(LockDelay delay) async {
    await _store.write(_delayKey, delay.name);
    state = state.copyWith(delay: delay);
  }

  /// Checks a PIN, counting mistakes. Used by the lock screen and before
  /// changing or removing the PIN.
  Future<PinCheck> checkPin(String pin) async {
    final until = state.lockedUntil;
    if (until != null && _clock().isBefore(until)) return PinCheck.throttled;

    final salt = await _store.read(_saltKey);
    final hash = await _store.read(_hashKey);
    if (salt != null && hash != null && hashPin(pin, salt) == hash) {
      await _saveFailures(0, null);
      return PinCheck.correct;
    }

    final failed = state.failedAttempts + 1;
    final wait = lockoutFor(failed);
    await _saveFailures(failed, wait == null ? null : _clock().add(wait));
    return PinCheck.wrong;
  }

  Future<PinCheck> unlockWithPin(String pin) async {
    final result = await checkPin(pin);
    if (result == PinCheck.correct) state = state.copyWith(locked: false);
    return result;
  }

  Future<bool> isBiometricsAvailable() => _biometrics.isAvailable();

  Future<bool> unlockWithBiometrics(String reason) async {
    if (!state.biometrics || _authenticating) return false;
    _authenticating = true;
    try {
      final ok = await _biometrics.authenticate(reason);
      if (ok) {
        await _saveFailures(0, null);
        state = state.copyWith(locked: false);
      }
      return ok;
    } finally {
      _authenticating = false;
    }
  }

  /// The app went to the background.
  void onLeave() {
    if (_authenticating) return;
    _leftAt = _clock();
  }

  /// The app is back: locks if it was away for longer than the delay.
  void onReturn() {
    final leftAt = _leftAt;
    _leftAt = null;
    if (!state.enabled || state.locked || leftAt == null) return;
    if (_clock().difference(leftAt) >= state.delay.duration) {
      state = state.copyWith(locked: true);
    }
  }

  Future<void> _saveFailures(int failed, DateTime? until) async {
    if (failed == 0) {
      await _store.delete(_failedKey);
      await _store.delete(_untilKey);
    } else {
      await _store.write(_failedKey, '$failed');
      if (until != null) {
        await _store.write(_untilKey, '${until.millisecondsSinceEpoch}');
      }
    }
    state = state.copyWith(failedAttempts: failed, lockedUntil: () => until);
  }
}

/// Overridden in main.dart with a controller already loaded, so a locked
/// app never shows its content, not even for a frame.
final appLockProvider = StateNotifierProvider<AppLockController, AppLockState>(
  (ref) => AppLockController(FlutterSecureStore(), BiometricAuth()),
);

final biometricsAvailableProvider = FutureProvider.autoDispose<bool>(
  (ref) => ref.read(appLockProvider.notifier).isBiometricsAvailable(),
);
