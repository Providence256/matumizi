// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics_enabled_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The "Usage statistics" switch in Settings.

@ProviderFor(AnalyticsEnabledController)
final analyticsEnabledProvider = AnalyticsEnabledControllerProvider._();

/// The "Usage statistics" switch in Settings.
final class AnalyticsEnabledControllerProvider
    extends $NotifierProvider<AnalyticsEnabledController, bool> {
  /// The "Usage statistics" switch in Settings.
  AnalyticsEnabledControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'analyticsEnabledProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$analyticsEnabledControllerHash();

  @$internal
  @override
  AnalyticsEnabledController create() => AnalyticsEnabledController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$analyticsEnabledControllerHash() =>
    r'c6c8c816ab349dd720be1811f6a7095d5f7d1f24';

/// The "Usage statistics" switch in Settings.

abstract class _$AnalyticsEnabledController extends $Notifier<bool> {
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
