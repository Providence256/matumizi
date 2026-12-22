// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_save_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves and deletes accounts for the account screens.

@ProviderFor(AccountSaveController)
final accountSaveProvider = AccountSaveControllerProvider._();

/// Saves and deletes accounts for the account screens.
final class AccountSaveControllerProvider
    extends $AsyncNotifierProvider<AccountSaveController, void> {
  /// Saves and deletes accounts for the account screens.
  AccountSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountSaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountSaveControllerHash();

  @$internal
  @override
  AccountSaveController create() => AccountSaveController();
}

String _$accountSaveControllerHash() =>
    r'8a7680a6094a9bab1ddb94862c4ad7132d38f9b2';

/// Saves and deletes accounts for the account screens.

abstract class _$AccountSaveController extends $AsyncNotifier<void> {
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
