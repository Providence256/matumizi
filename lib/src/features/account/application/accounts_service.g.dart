// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accounts_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every account of the user, kept up to date with the repository.

@ProviderFor(AccountController)
final accountsProvider = AccountControllerProvider._();

/// Every account of the user, kept up to date with the repository.
final class AccountControllerProvider
    extends $NotifierProvider<AccountController, List<Account>> {
  /// Every account of the user, kept up to date with the repository.
  AccountControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountControllerHash();

  @$internal
  @override
  AccountController create() => AccountController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Account> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Account>>(value),
    );
  }
}

String _$accountControllerHash() => r'd6f3f1ef0621b8cb6870f9e899f18114835e99e6';

/// Every account of the user, kept up to date with the repository.

abstract class _$AccountController extends $Notifier<List<Account>> {
  List<Account> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<Account>, List<Account>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<Account>, List<Account>>,
              List<Account>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
