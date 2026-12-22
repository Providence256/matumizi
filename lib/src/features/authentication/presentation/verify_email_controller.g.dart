// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_email_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The "Verify your email" screen: resends the link and checks whether it
/// was opened. Each method returns whether it succeeded; the error, if any,
/// is in the state.

@ProviderFor(VerifyEmailController)
final verifyEmailControllerProvider = VerifyEmailControllerProvider._();

/// The "Verify your email" screen: resends the link and checks whether it
/// was opened. Each method returns whether it succeeded; the error, if any,
/// is in the state.
final class VerifyEmailControllerProvider
    extends $AsyncNotifierProvider<VerifyEmailController, void> {
  /// The "Verify your email" screen: resends the link and checks whether it
  /// was opened. Each method returns whether it succeeded; the error, if any,
  /// is in the state.
  VerifyEmailControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verifyEmailControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verifyEmailControllerHash();

  @$internal
  @override
  VerifyEmailController create() => VerifyEmailController();
}

String _$verifyEmailControllerHash() =>
    r'41b9b2bb4c42663e5b386f8613044dc71debd5ca';

/// The "Verify your email" screen: resends the link and checks whether it
/// was opened. Each method returns whether it succeeded; the error, if any,
/// is in the state.

abstract class _$VerifyEmailController extends $AsyncNotifier<void> {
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
