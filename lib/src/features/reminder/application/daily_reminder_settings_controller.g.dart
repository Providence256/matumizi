// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_reminder_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The daily reminder's settings in use, read by its card and its
/// scheduler.

@ProviderFor(DailyReminderSettingsController)
final dailyReminderSettingsProvider =
    DailyReminderSettingsControllerProvider._();

/// The daily reminder's settings in use, read by its card and its
/// scheduler.
final class DailyReminderSettingsControllerProvider
    extends
        $NotifierProvider<
          DailyReminderSettingsController,
          DailyReminderSettings
        > {
  /// The daily reminder's settings in use, read by its card and its
  /// scheduler.
  DailyReminderSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dailyReminderSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dailyReminderSettingsControllerHash();

  @$internal
  @override
  DailyReminderSettingsController create() => DailyReminderSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DailyReminderSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DailyReminderSettings>(value),
    );
  }
}

String _$dailyReminderSettingsControllerHash() =>
    r'695bcccef515c3c1c904cbfb392bfff37205125f';

/// The daily reminder's settings in use, read by its card and its
/// scheduler.

abstract class _$DailyReminderSettingsController
    extends $Notifier<DailyReminderSettings> {
  DailyReminderSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DailyReminderSettings, DailyReminderSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DailyReminderSettings, DailyReminderSettings>,
              DailyReminderSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
