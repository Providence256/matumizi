// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes of the edit recurring screen. Each method returns whether it
/// succeeded; the error, if any, is in the state.

@ProviderFor(RecurringController)
final recurringControllerProvider = RecurringControllerProvider._();

/// Writes of the edit recurring screen. Each method returns whether it
/// succeeded; the error, if any, is in the state.
final class RecurringControllerProvider
    extends $AsyncNotifierProvider<RecurringController, void> {
  /// Writes of the edit recurring screen. Each method returns whether it
  /// succeeded; the error, if any, is in the state.
  RecurringControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recurringControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recurringControllerHash();

  @$internal
  @override
  RecurringController create() => RecurringController();
}

String _$recurringControllerHash() =>
    r'd6332ed40f86570f96936b76bb167ddc067fb155';

/// Writes of the edit recurring screen. Each method returns whether it
/// succeeded; the error, if any, is in the state.

abstract class _$RecurringController extends $AsyncNotifier<void> {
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
