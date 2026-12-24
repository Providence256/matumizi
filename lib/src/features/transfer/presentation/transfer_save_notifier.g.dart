// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_save_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves and deletes transfers, moving the money between the accounts.

@ProviderFor(TransferSaveController)
final transferSaveProvider = TransferSaveControllerProvider._();

/// Saves and deletes transfers, moving the money between the accounts.
final class TransferSaveControllerProvider
    extends $AsyncNotifierProvider<TransferSaveController, void> {
  /// Saves and deletes transfers, moving the money between the accounts.
  TransferSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'transferSaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$transferSaveControllerHash();

  @$internal
  @override
  TransferSaveController create() => TransferSaveController();
}

String _$transferSaveControllerHash() =>
    r'7bf3ada4278889222a68442d3ce62ecc1531ecf0';

/// Saves and deletes transfers, moving the money between the accounts.

abstract class _$TransferSaveController extends $AsyncNotifier<void> {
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
