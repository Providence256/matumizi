// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'accounts_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every account of the user, kept up to date with the repository. The
/// default account's name follows the app's language (see
/// [withLocalizedName]).

@ProviderFor(AccountController)
final accountsProvider = AccountControllerProvider._();

/// Every account of the user, kept up to date with the repository. The
/// default account's name follows the app's language (see
/// [withLocalizedName]).
final class AccountControllerProvider
    extends $NotifierProvider<AccountController, List<Account>> {
  /// Every account of the user, kept up to date with the repository. The
  /// default account's name follows the app's language (see
  /// [withLocalizedName]).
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

String _$accountControllerHash() => r'eb0a1d8b720a77474b3face8deccc1301adbd796';

/// Every account of the user, kept up to date with the repository. The
/// default account's name follows the app's language (see
/// [withLocalizedName]).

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
