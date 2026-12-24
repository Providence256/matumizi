// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Writes of the debt screens. Each method returns whether it succeeded;
/// the error, if any, is in the state.

@ProviderFor(DebtController)
final debtControllerProvider = DebtControllerProvider._();

/// Writes of the debt screens. Each method returns whether it succeeded;
/// the error, if any, is in the state.
final class DebtControllerProvider
    extends $AsyncNotifierProvider<DebtController, void> {
  /// Writes of the debt screens. Each method returns whether it succeeded;
  /// the error, if any, is in the state.
  DebtControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'debtControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$debtControllerHash();

  @$internal
  @override
  DebtController create() => DebtController();
}

String _$debtControllerHash() => r'04ff42649c637d07ed1d020b5a63130639ec1cad';

/// Writes of the debt screens. Each method returns whether it succeeded;
/// the error, if any, is in the state.

abstract class _$DebtController extends $AsyncNotifier<void> {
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
