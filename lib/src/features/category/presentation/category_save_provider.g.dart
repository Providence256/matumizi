// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_save_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves and deletes categories for the category screens.

@ProviderFor(CategorySaveController)
final categorySaveProvider = CategorySaveControllerProvider._();

/// Saves and deletes categories for the category screens.
final class CategorySaveControllerProvider
    extends $AsyncNotifierProvider<CategorySaveController, void> {
  /// Saves and deletes categories for the category screens.
  CategorySaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categorySaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categorySaveControllerHash();

  @$internal
  @override
  CategorySaveController create() => CategorySaveController();
}

String _$categorySaveControllerHash() =>
    r'9c9e894bb80e9c68df089d086c62e94f471ac132';

/// Saves and deletes categories for the category screens.

abstract class _$CategorySaveController extends $AsyncNotifier<void> {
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
