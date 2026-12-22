// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'amounts_hidden_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// "Hide amounts" on the Home card (the eye icon), for checking the app in
/// public.

@ProviderFor(AmountsHiddenController)
final amountsHiddenProvider = AmountsHiddenControllerProvider._();

/// "Hide amounts" on the Home card (the eye icon), for checking the app in
/// public.
final class AmountsHiddenControllerProvider
    extends $NotifierProvider<AmountsHiddenController, bool> {
  /// "Hide amounts" on the Home card (the eye icon), for checking the app in
  /// public.
  AmountsHiddenControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'amountsHiddenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$amountsHiddenControllerHash();

  @$internal
  @override
  AmountsHiddenController create() => AmountsHiddenController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$amountsHiddenControllerHash() =>
    r'0d9a74919f8ad28b174cdff218eb0ea25f819e71';

/// "Hide amounts" on the Home card (the eye icon), for checking the app in
/// public.

abstract class _$AmountsHiddenController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
