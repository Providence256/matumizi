// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overview_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Month shown on the Overview screen (first day of the month).

@ProviderFor(SelectedMonthController)
final selectedMonthProvider = SelectedMonthControllerProvider._();

/// Month shown on the Overview screen (first day of the month).
final class SelectedMonthControllerProvider
    extends $NotifierProvider<SelectedMonthController, DateTime> {
  /// Month shown on the Overview screen (first day of the month).
  SelectedMonthControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'selectedMonthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$selectedMonthControllerHash();

  @$internal
  @override
  SelectedMonthController create() => SelectedMonthController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$selectedMonthControllerHash() =>
    r'af1e94aea4556fd194c1e1f8828bd9e7c8126a5d';

/// Month shown on the Overview screen (first day of the month).

abstract class _$SelectedMonthController extends $Notifier<DateTime> {
  DateTime build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DateTime, DateTime>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DateTime, DateTime>,
              DateTime,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The period shown on the Overview (ending with [selectedMonthProvider]).

@ProviderFor(OverviewPeriodController)
final overviewPeriodProvider = OverviewPeriodControllerProvider._();

/// The period shown on the Overview (ending with [selectedMonthProvider]).
final class OverviewPeriodControllerProvider
    extends $NotifierProvider<OverviewPeriodController, OverviewPeriod> {
  /// The period shown on the Overview (ending with [selectedMonthProvider]).
  OverviewPeriodControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'overviewPeriodProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$overviewPeriodControllerHash();

  @$internal
  @override
  OverviewPeriodController create() => OverviewPeriodController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OverviewPeriod value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OverviewPeriod>(value),
    );
  }
}

String _$overviewPeriodControllerHash() =>
    r'c6a813458965db5fe37ef1c213a592768bb3eabd';

/// The period shown on the Overview (ending with [selectedMonthProvider]).

abstract class _$OverviewPeriodController extends $Notifier<OverviewPeriod> {
  OverviewPeriod build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<OverviewPeriod, OverviewPeriod>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<OverviewPeriod, OverviewPeriod>,
              OverviewPeriod,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Bars or lines on the Overview chart.

@ProviderFor(ChartStyleController)
final chartStyleProvider = ChartStyleControllerProvider._();

/// Bars or lines on the Overview chart.
final class ChartStyleControllerProvider
    extends $NotifierProvider<ChartStyleController, ChartStyle> {
  /// Bars or lines on the Overview chart.
  ChartStyleControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chartStyleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chartStyleControllerHash();

  @$internal
  @override
  ChartStyleController create() => ChartStyleController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ChartStyle value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ChartStyle>(value),
    );
  }
}

String _$chartStyleControllerHash() =>
    r'c13b68873eaf9b53f888cfd98311c417c8db1e0b';

/// Bars or lines on the Overview chart.

abstract class _$ChartStyleController extends $Notifier<ChartStyle> {
  ChartStyle build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ChartStyle, ChartStyle>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ChartStyle, ChartStyle>,
              ChartStyle,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
