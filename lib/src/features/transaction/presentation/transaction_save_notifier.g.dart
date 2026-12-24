// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_save_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves and deletes transactions, keeping the account balances in step.

@ProviderFor(TransactionSaveController)
final transactionSaveProvider = TransactionSaveControllerProvider._();

/// Saves and deletes transactions, keeping the account balances in step.
final class TransactionSaveControllerProvider
    extends $AsyncNotifierProvider<TransactionSaveController, void> {
  /// Saves and deletes transactions, keeping the account balances in step.
  TransactionSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transactionSaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transactionSaveControllerHash();

  @$internal
  @override
  TransactionSaveController create() => TransactionSaveController();
}

String _$transactionSaveControllerHash() =>
    r'a80bd502157d0202c998e1beacda8d56be6eddc5';

/// Saves and deletes transactions, keeping the account balances in step.

abstract class _$TransactionSaveController extends $AsyncNotifier<void> {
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
