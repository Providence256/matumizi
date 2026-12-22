// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The add / edit category form. Keyed by the category being edited, or
/// null for a new one, and by the type a new one starts with (the type of
/// the transaction it is created from).

@ProviderFor(CategoryFormController)
final categoryFormProvider = CategoryFormControllerFamily._();

/// The add / edit category form. Keyed by the category being edited, or
/// null for a new one, and by the type a new one starts with (the type of
/// the transaction it is created from).
final class CategoryFormControllerProvider
    extends $NotifierProvider<CategoryFormController, CategoryFormState> {
  /// The add / edit category form. Keyed by the category being edited, or
  /// null for a new one, and by the type a new one starts with (the type of
  /// the transaction it is created from).
  CategoryFormControllerProvider._({
    required CategoryFormControllerFamily super.from,
    required (Category?, TransactionType) super.argument,
  }) : super(
         retry: null,
         name: r'categoryFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$categoryFormControllerHash();

  @override
  String toString() {
    return r'categoryFormProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CategoryFormController create() => CategoryFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CategoryFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CategoryFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CategoryFormControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$categoryFormControllerHash() =>
    r'd4ea7c046d51ef68b5e0e8d92442a242d678b6fa';

/// The add / edit category form. Keyed by the category being edited, or
/// null for a new one, and by the type a new one starts with (the type of
/// the transaction it is created from).

final class CategoryFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          CategoryFormController,
          CategoryFormState,
          CategoryFormState,
          CategoryFormState,
          (Category?, TransactionType)
        > {
  CategoryFormControllerFamily._()
    : super(
        retry: null,
        name: r'categoryFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The add / edit category form. Keyed by the category being edited, or
  /// null for a new one, and by the type a new one starts with (the type of
  /// the transaction it is created from).

  CategoryFormControllerProvider call(
    Category? category,
    TransactionType type,
  ) => CategoryFormControllerProvider._(argument: (category, type), from: this);

  @override
  String toString() => r'categoryFormProvider';
}

/// The add / edit category form. Keyed by the category being edited, or
/// null for a new one, and by the type a new one starts with (the type of
/// the transaction it is created from).

abstract class _$CategoryFormController extends $Notifier<CategoryFormState> {
  late final _$args = ref.$arg as (Category?, TransactionType);
  Category? get category => _$args.$1;
  TransactionType get type => _$args.$2;

  CategoryFormState build(Category? category, TransactionType type);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CategoryFormState, CategoryFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CategoryFormState, CategoryFormState>,
              CategoryFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
