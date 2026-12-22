// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The add / edit account form. Keyed by the account being edited, or null
/// for a new one (which starts in the default currency).

@ProviderFor(AccountFormController)
final accountFormProvider = AccountFormControllerFamily._();

/// The add / edit account form. Keyed by the account being edited, or null
/// for a new one (which starts in the default currency).
final class AccountFormControllerProvider
    extends $NotifierProvider<AccountFormController, AccountState> {
  /// The add / edit account form. Keyed by the account being edited, or null
  /// for a new one (which starts in the default currency).
  AccountFormControllerProvider._({
    required AccountFormControllerFamily super.from,
    required Account? super.argument,
  }) : super(
         retry: null,
         name: r'accountFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$accountFormControllerHash();

  @override
  String toString() {
    return r'accountFormProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AccountFormController create() => AccountFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AccountFormControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$accountFormControllerHash() =>
    r'339490e45aaeb493de8405ac426344ca889c9f6a';

/// The add / edit account form. Keyed by the account being edited, or null
/// for a new one (which starts in the default currency).

final class AccountFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          AccountFormController,
          AccountState,
          AccountState,
          AccountState,
          Account?
        > {
  AccountFormControllerFamily._()
    : super(
        retry: null,
        name: r'accountFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The add / edit account form. Keyed by the account being edited, or null
  /// for a new one (which starts in the default currency).

  AccountFormControllerProvider call(Account? account) =>
      AccountFormControllerProvider._(argument: account, from: this);

  @override
  String toString() => r'accountFormProvider';
}

/// The add / edit account form. Keyed by the account being edited, or null
/// for a new one (which starts in the default currency).

abstract class _$AccountFormController extends $Notifier<AccountState> {
  late final _$args = ref.$arg as Account?;
  Account? get account => _$args;

  AccountState build(Account? account);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AccountState, AccountState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AccountState, AccountState>,
              AccountState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
