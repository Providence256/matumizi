// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The new / edit transfer form. Keyed by the transfer being edited, or
/// null for a new one.

@ProviderFor(TransferFormController)
final transferFormProvider = TransferFormControllerFamily._();

/// The new / edit transfer form. Keyed by the transfer being edited, or
/// null for a new one.
final class TransferFormControllerProvider
    extends $NotifierProvider<TransferFormController, TransferFormData> {
  /// The new / edit transfer form. Keyed by the transfer being edited, or
  /// null for a new one.
  TransferFormControllerProvider._({
    required TransferFormControllerFamily super.from,
    required Transfer? super.argument,
  }) : super(
         retry: null,
         name: r'transferFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$transferFormControllerHash();

  @override
  String toString() {
    return r'transferFormProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TransferFormController create() => TransferFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransferFormData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransferFormData>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransferFormControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transferFormControllerHash() =>
    r'4044440a5f1fc888dd4b036f46510d259671c4ec';

/// The new / edit transfer form. Keyed by the transfer being edited, or
/// null for a new one.

final class TransferFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          TransferFormController,
          TransferFormData,
          TransferFormData,
          TransferFormData,
          Transfer?
        > {
  TransferFormControllerFamily._()
    : super(
        retry: null,
        name: r'transferFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The new / edit transfer form. Keyed by the transfer being edited, or
  /// null for a new one.

  TransferFormControllerProvider call(Transfer? transfer) =>
      TransferFormControllerProvider._(argument: transfer, from: this);

  @override
  String toString() => r'transferFormProvider';
}

/// The new / edit transfer form. Keyed by the transfer being edited, or
/// null for a new one.

abstract class _$TransferFormController extends $Notifier<TransferFormData> {
  late final _$args = ref.$arg as Transfer?;
  Transfer? get transfer => _$args;

  TransferFormData build(Transfer? transfer);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransferFormData, TransferFormData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransferFormData, TransferFormData>,
              TransferFormData,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
