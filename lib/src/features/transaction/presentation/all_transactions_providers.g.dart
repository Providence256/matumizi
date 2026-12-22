// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'all_transactions_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Search and filters of the All transactions screen.

@ProviderFor(TransactionFilterController)
final transactionFilterProvider = TransactionFilterControllerProvider._();

/// Search and filters of the All transactions screen.
final class TransactionFilterControllerProvider
    extends $NotifierProvider<TransactionFilterController, TransactionFilter> {
  /// Search and filters of the All transactions screen.
  TransactionFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionFilterControllerHash();

  @$internal
  @override
  TransactionFilterController create() => TransactionFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionFilter>(value),
    );
  }
}

String _$transactionFilterControllerHash() =>
    r'99bf16f35d9605077323e93c67d156a73ec3f4c4';

/// Search and filters of the All transactions screen.

abstract class _$TransactionFilterController
    extends $Notifier<TransactionFilter> {
  TransactionFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionFilter, TransactionFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionFilter, TransactionFilter>,
              TransactionFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
