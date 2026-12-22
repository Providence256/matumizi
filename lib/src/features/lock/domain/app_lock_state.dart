import 'package:matumizi/src/features/lock/domain/pin.dart';

/// The PIN / biometric lock's settings, and whether the app is locked now.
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
