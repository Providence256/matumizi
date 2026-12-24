// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The add / edit budget form. Keyed by the budget being edited, or null
/// for a new one (which starts in the default currency).

@ProviderFor(BudgetFormController)
final budgetFormProvider = BudgetFormControllerFamily._();

/// The add / edit budget form. Keyed by the budget being edited, or null
/// for a new one (which starts in the default currency).
final class BudgetFormControllerProvider
    extends $NotifierProvider<BudgetFormController, BudgetFormData> {
  /// The add / edit budget form. Keyed by the budget being edited, or null
  /// for a new one (which starts in the default currency).
  BudgetFormControllerProvider._({
    required BudgetFormControllerFamily super.from,
    required Budget? super.argument,
  }) : super(
         retry: null,
         name: r'budgetFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$budgetFormControllerHash();

  @override
  String toString() {
    return r'budgetFormProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  BudgetFormController create() => BudgetFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BudgetFormData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BudgetFormData>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is BudgetFormControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$budgetFormControllerHash() =>
    r'ab0d8ddfaa28db64cbf27b6f1c8261647440c2e5';

/// The add / edit budget form. Keyed by the budget being edited, or null
/// for a new one (which starts in the default currency).

final class BudgetFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          BudgetFormController,
          BudgetFormData,
          BudgetFormData,
          BudgetFormData,
          Budget?
        > {
  BudgetFormControllerFamily._()
    : super(
        retry: null,
        name: r'budgetFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The add / edit budget form. Keyed by the budget being edited, or null
  /// for a new one (which starts in the default currency).

  BudgetFormControllerProvider call(Budget? budget) =>
      BudgetFormControllerProvider._(argument: budget, from: this);

  @override
  String toString() => r'budgetFormProvider';
}

/// The add / edit budget form. Keyed by the budget being edited, or null
/// for a new one (which starts in the default currency).

abstract class _$BudgetFormController extends $Notifier<BudgetFormData> {
  late final _$args = ref.$arg as Budget?;
  Budget? get budget => _$args;

  BudgetFormData build(Budget? budget);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<BudgetFormData, BudgetFormData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<BudgetFormData, BudgetFormData>,
              BudgetFormData,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Saves and deletes budgets.

@ProviderFor(BudgetSaveController)
final budgetSaveProvider = BudgetSaveControllerProvider._();

/// Saves and deletes budgets.
final class BudgetSaveControllerProvider
    extends $AsyncNotifierProvider<BudgetSaveController, void> {
  /// Saves and deletes budgets.
  BudgetSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'budgetSaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$budgetSaveControllerHash();

  @$internal
  @override
  BudgetSaveController create() => BudgetSaveController();
}

String _$budgetSaveControllerHash() =>
    r'b0b73e17855ddfd0ea4708084a8bca1d1e8af8ba';

/// Saves and deletes budgets.

abstract class _$BudgetSaveController extends $AsyncNotifier<void> {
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
