// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The add / edit transaction form. An edit is pre-filled with [load].

@ProviderFor(TransactionController)
final transactionsFormProvider = TransactionControllerProvider._();

/// The add / edit transaction form. An edit is pre-filled with [load].
final class TransactionControllerProvider
    extends $NotifierProvider<TransactionController, TransactionFormData> {
  /// The add / edit transaction form. An edit is pre-filled with [load].
  TransactionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionsFormProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionControllerHash();

  @$internal
  @override
  TransactionController create() => TransactionController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionFormData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionFormData>(value),
    );
  }
}

String _$transactionControllerHash() =>
    r'e1a1ba66885e37d391c54aded99f9861981c7680';

/// The add / edit transaction form. An edit is pre-filled with [load].

abstract class _$TransactionController extends $Notifier<TransactionFormData> {
  TransactionFormData build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionFormData, TransactionFormData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionFormData, TransactionFormData>,
              TransactionFormData,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
