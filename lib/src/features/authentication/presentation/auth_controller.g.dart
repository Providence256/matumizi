// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sign-in, sign-up, name change and sign-out. Each method returns whether
/// it succeeded; the error, if any, is in the state.

@ProviderFor(AuthController)
final authControllerProvider = AuthControllerProvider._();

/// Sign-in, sign-up, name change and sign-out. Each method returns whether
/// it succeeded; the error, if any, is in the state.
final class AuthControllerProvider
    extends $AsyncNotifierProvider<AuthController, void> {
  /// Sign-in, sign-up, name change and sign-out. Each method returns whether
  /// it succeeded; the error, if any, is in the state.
  AuthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authControllerHash();

  @$internal
  @override
  AuthController create() => AuthController();
}

String _$authControllerHash() => r'3f5fa1cc3236a9dc4cafd0726436937bfc5e9a5d';

/// Sign-in, sign-up, name change and sign-out. Each method returns whether
/// it succeeded; the error, if any, is in the state.

abstract class _$AuthController extends $AsyncNotifier<void> {
  FutureOr<void> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<void>, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<void>, void>,
              AsyncValue<void>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
