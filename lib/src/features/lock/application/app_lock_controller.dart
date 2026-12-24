import 'package:matumizi/src/features/analytics/application/analytics_service.dart';
import 'package:matumizi/src/features/analytics/domain/analytics_event.dart';
import 'package:matumizi/src/features/lock/data/app_lock_repository.dart';
import 'package:matumizi/src/features/lock/data/biometric_auth.dart';
import 'package:matumizi/src/features/lock/domain/app_lock_state.dart';
import 'package:matumizi/src/features/lock/domain/pin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_lock_controller.g.dart';

/// The PIN / biometric lock. Belongs to the phone, not the account: it is
/// not synced, and it is turned off at sign-out.
///
/// App-wide: read by the lock gate, the lock screen, Settings and the home
/// screen widget. [load] is awaited at start-up (app_bootstrap_firebase.dart),
/// before the first frame, so a locked app never shows its content.
@Riverpod(keepAlive: true, name: 'appLockProvider')
class AppLockController extends _$AppLockController {
  /// [clock] is replaced in tests.
  AppLockController({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  DateTime? _leftAt;

  /// The fingerprint dialog sends the app to the background on some phones:
  /// coming back from it must not lock again.
  bool _authenticating = false;

  @override
  AppLockState build() => const AppLockState();

  AppLockRepository get _repository => ref.read(appLockRepositoryProvider);
  BiometricAuth get _biometrics => ref.read(biometricAuthProvider);

  /// Reads the settings; locked from the start when the lock is on.
  Future<void> load() async {
    state = await _repository.load();
  }

  /// Turns the lock on, or changes the PIN.
  Future<void> setPin(String pin) async {
    final wasEnabled = state.enabled;
    await _repository.savePin(pin);
    await _saveFailures(0, null);
    state = state.copyWith(enabled: true, locked: false);
    if (!wasEnabled) {
      ref.read(analyticsServiceProvider).track(AnalyticsEvent.appLockEnabled);
    }
  }

  /// Turns the lock off and forgets the PIN.
  Future<void> disable() async {
    await _repository.clear();
    state = const AppLockState();
  }

  Future<void> setBiometrics(bool value) async {
    await _repository.saveBiometrics(value);
    state = state.copyWith(biometrics: value);
  }

  Future<void> setDelay(LockDelay delay) async {
    await _repository.saveDelay(delay);
    state = state.copyWith(delay: delay);
  }

  /// Checks a PIN, counting mistakes. Used by the lock screen and before
  /// changing or removing the PIN.
  Future<PinCheck> checkPin(String pin) async {
    final until = state.lockedUntil;
    if (until != null && _clock().isBefore(until)) return PinCheck.throttled;

    if (await _repository.matchesPin(pin)) {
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
    await _repository.saveFailures(failed, until);
    state = state.copyWith(failedAttempts: failed, lockedUntil: () => until);
  }
}

@riverpod
Future<bool> biometricsAvailable(Ref ref) =>
    ref.read(appLockProvider.notifier).isBiometricsAvailable();
