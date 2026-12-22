// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The uid of the user whose data is open, or null when signed out.
///
/// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
/// [onOpen] (first sync, default categories) *before* switching, so screens
/// never see a half-loaded account. Until then the app shows a loading
/// screen (see the router).
///
/// Signed out by default (tests, previews). Overridden at start-up
/// (app_bootstrap_firebase.dart) with a controller wired to Firebase Auth.

@ProviderFor(SessionController)
final sessionProvider = SessionControllerProvider._();

/// The uid of the user whose data is open, or null when signed out.
///
/// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
/// [onOpen] (first sync, default categories) *before* switching, so screens
/// never see a half-loaded account. Until then the app shows a loading
/// screen (see the router).
///
/// Signed out by default (tests, previews). Overridden at start-up
/// (app_bootstrap_firebase.dart) with a controller wired to Firebase Auth.
final class SessionControllerProvider
    extends $NotifierProvider<SessionController, String?> {
  /// The uid of the user whose data is open, or null when signed out.
  ///
  /// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
  /// [onOpen] (first sync, default categories) *before* switching, so screens
  /// never see a half-loaded account. Until then the app shows a loading
  /// screen (see the router).
  ///
  /// Signed out by default (tests, previews). Overridden at start-up
  /// (app_bootstrap_firebase.dart) with a controller wired to Firebase Auth.
  SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  SessionController create() => SessionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$sessionControllerHash() => r'a337940bd9399776b280557d1ffc6c0944da2e64';

/// The uid of the user whose data is open, or null when signed out.
///
/// Follows Firebase sign-in: on sign-in it opens the user's boxes and runs
/// [onOpen] (first sync, default categories) *before* switching, so screens
/// never see a half-loaded account. Until then the app shows a loading
/// screen (see the router).
///
/// Signed out by default (tests, previews). Overridden at start-up
/// (app_bootstrap_firebase.dart) with a controller wired to Firebase Auth.

abstract class _$SessionController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
