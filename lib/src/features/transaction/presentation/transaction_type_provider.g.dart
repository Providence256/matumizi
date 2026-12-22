// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_type_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Expense or income tab of the Categories screen.

@ProviderFor(TransactionTypeController)
final transactionTypeProvider = TransactionTypeControllerProvider._();

/// Expense or income tab of the Categories screen.
final class TransactionTypeControllerProvider
    extends $NotifierProvider<TransactionTypeController, TransactionType> {
  /// Expense or income tab of the Categories screen.
  TransactionTypeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionTypeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionTypeControllerHash();

  @$internal
  @override
  TransactionTypeController create() => TransactionTypeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionType>(value),
    );
  }
}

String _$transactionTypeControllerHash() =>
    r'bdc0765478c962310cfbe4319057d3263a66b921';

/// Expense or income tab of the Categories screen.

abstract class _$TransactionTypeController extends $Notifier<TransactionType> {
  TransactionType build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionType, TransactionType>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionType, TransactionType>,
              TransactionType,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
