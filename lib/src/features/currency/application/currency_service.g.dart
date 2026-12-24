// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The user's default currency: totals, budgets and new accounts use it.
/// Each user has their own.

@ProviderFor(DefaultCurrencyController)
final defaultCurrencyProvider = DefaultCurrencyControllerProvider._();

/// The user's default currency: totals, budgets and new accounts use it.
/// Each user has their own.
final class DefaultCurrencyControllerProvider
    extends $NotifierProvider<DefaultCurrencyController, Currency> {
  /// The user's default currency: totals, budgets and new accounts use it.
  /// Each user has their own.
  DefaultCurrencyControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultCurrencyProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultCurrencyControllerHash();

  @$internal
  @override
  DefaultCurrencyController create() => DefaultCurrencyController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Currency value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Currency>(value),
    );
  }
}

String _$defaultCurrencyControllerHash() =>
    r'69858a14779b82b2d6afea643770a09dea6fb392';

/// The user's default currency: totals, budgets and new accounts use it.
/// Each user has their own.

abstract class _$DefaultCurrencyController extends $Notifier<Currency> {
  Currency build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Currency, Currency>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Currency, Currency>,
              Currency,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
