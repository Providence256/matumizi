// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The notification choices in use, read by Settings and by the services
/// that send those notifications.

@ProviderFor(NotificationSettingsController)
final notificationSettingsProvider = NotificationSettingsControllerProvider._();

/// The notification choices in use, read by Settings and by the services
/// that send those notifications.
final class NotificationSettingsControllerProvider
    extends
        $NotifierProvider<
          NotificationSettingsController,
          NotificationSettings
        > {
  /// The notification choices in use, read by Settings and by the services
  /// that send those notifications.
  NotificationSettingsControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationSettingsControllerHash();

  @$internal
  @override
  NotificationSettingsController create() => NotificationSettingsController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationSettings>(value),
    );
  }
}

String _$notificationSettingsControllerHash() =>
    r'92a62bd22842cd493b0b474a5af2538310d9c5b7';

/// The notification choices in use, read by Settings and by the services
/// that send those notifications.

abstract class _$NotificationSettingsController
    extends $Notifier<NotificationSettings> {
  NotificationSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotificationSettings, NotificationSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationSettings, NotificationSettings>,
              NotificationSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
