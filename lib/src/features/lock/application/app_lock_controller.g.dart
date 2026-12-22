// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lock_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The PIN / biometric lock. Belongs to the phone, not the account: it is
/// not synced, and it is turned off at sign-out.
///
/// App-wide: read by the lock gate, the lock screen, Settings and the home
/// screen widget. [load] is awaited at start-up (app_bootstrap_firebase.dart),
/// before the first frame, so a locked app never shows its content.

@ProviderFor(AppLockController)
final appLockProvider = AppLockControllerProvider._();

/// The PIN / biometric lock. Belongs to the phone, not the account: it is
/// not synced, and it is turned off at sign-out.
///
/// App-wide: read by the lock gate, the lock screen, Settings and the home
/// screen widget. [load] is awaited at start-up (app_bootstrap_firebase.dart),
/// before the first frame, so a locked app never shows its content.
final class AppLockControllerProvider
    extends $NotifierProvider<AppLockController, AppLockState> {
  /// The PIN / biometric lock. Belongs to the phone, not the account: it is
  /// not synced, and it is turned off at sign-out.
  ///
  /// App-wide: read by the lock gate, the lock screen, Settings and the home
  /// screen widget. [load] is awaited at start-up (app_bootstrap_firebase.dart),
  /// before the first frame, so a locked app never shows its content.
  AppLockControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLockControllerHash();

  @$internal
  @override
  AppLockController create() => AppLockController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLockState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLockState>(value),
    );
  }
}

String _$appLockControllerHash() => r'2533168b6ce8d651cec5cb66b1b5fb433e0a89ea';

/// The PIN / biometric lock. Belongs to the phone, not the account: it is
/// not synced, and it is turned off at sign-out.
///
/// App-wide: read by the lock gate, the lock screen, Settings and the home
/// screen widget. [load] is awaited at start-up (app_bootstrap_firebase.dart),
/// before the first frame, so a locked app never shows its content.

abstract class _$AppLockController extends $Notifier<AppLockState> {
  AppLockState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLockState, AppLockState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLockState, AppLockState>,
              AppLockState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(biometricsAvailable)
final biometricsAvailableProvider = BiometricsAvailableProvider._();

final class BiometricsAvailableProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  BiometricsAvailableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'biometricsAvailableProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$biometricsAvailableHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return biometricsAvailable(ref);
  }
}

String _$biometricsAvailableHash() =>
    r'a3ad432ee288e4ad8b52579737833b0f111c3b85';
