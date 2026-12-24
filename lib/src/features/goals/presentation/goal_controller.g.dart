// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes of the savings goal screens. Each method returns whether it
/// succeeded; the error, if any, is in the state.

@ProviderFor(GoalController)
final goalControllerProvider = GoalControllerProvider._();

/// Writes of the savings goal screens. Each method returns whether it
/// succeeded; the error, if any, is in the state.
final class GoalControllerProvider
    extends $AsyncNotifierProvider<GoalController, void> {
  /// Writes of the savings goal screens. Each method returns whether it
  /// succeeded; the error, if any, is in the state.
  GoalControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'goalControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$goalControllerHash();

  @$internal
  @override
  GoalController create() => GoalController();
}

String _$goalControllerHash() => r'e8bd5d2d432006e9a7f87ff31396e658f7043a17';

/// Writes of the savings goal screens. Each method returns whether it
/// succeeded; the error, if any, is in the state.

abstract class _$GoalController extends $AsyncNotifier<void> {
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
