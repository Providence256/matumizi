// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_save_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Saves reminders and keeps their notifications in step.

@ProviderFor(ReminderSaveController)
final reminderSaveProvider = ReminderSaveControllerProvider._();

/// Saves reminders and keeps their notifications in step.
final class ReminderSaveControllerProvider
    extends $AsyncNotifierProvider<ReminderSaveController, void> {
  /// Saves reminders and keeps their notifications in step.
  ReminderSaveControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'reminderSaveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$reminderSaveControllerHash();

  @$internal
  @override
  ReminderSaveController create() => ReminderSaveController();
}

String _$reminderSaveControllerHash() =>
    r'b2a454e903ae5b20b750825223680cf1d3cb7223';

/// Saves reminders and keeps their notifications in step.

abstract class _$ReminderSaveController extends $AsyncNotifier<void> {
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
