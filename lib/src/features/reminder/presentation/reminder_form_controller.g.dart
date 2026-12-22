// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The add / edit reminder form. Keyed by the reminder being edited, or
/// null for a new one.

@ProviderFor(ReminderFormController)
final reminderFormProvider = ReminderFormControllerFamily._();

/// The add / edit reminder form. Keyed by the reminder being edited, or
/// null for a new one.
final class ReminderFormControllerProvider
    extends $NotifierProvider<ReminderFormController, ReminderFormData> {
  /// The add / edit reminder form. Keyed by the reminder being edited, or
  /// null for a new one.
  ReminderFormControllerProvider._({
    required ReminderFormControllerFamily super.from,
    required Reminder? super.argument,
  }) : super(
         retry: null,
         name: r'reminderFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$reminderFormControllerHash();

  @override
  String toString() {
    return r'reminderFormProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ReminderFormController create() => ReminderFormController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReminderFormData value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReminderFormData>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ReminderFormControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$reminderFormControllerHash() =>
    r'2eef5332071d908ae315b49d3cc92f89b9a11184';

/// The add / edit reminder form. Keyed by the reminder being edited, or
/// null for a new one.

final class ReminderFormControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ReminderFormController,
          ReminderFormData,
          ReminderFormData,
          ReminderFormData,
          Reminder?
        > {
  ReminderFormControllerFamily._()
    : super(
        retry: null,
        name: r'reminderFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The add / edit reminder form. Keyed by the reminder being edited, or
  /// null for a new one.

  ReminderFormControllerProvider call(Reminder? reminder) =>
      ReminderFormControllerProvider._(argument: reminder, from: this);

  @override
  String toString() => r'reminderFormProvider';
}

/// The add / edit reminder form. Keyed by the reminder being edited, or
/// null for a new one.

abstract class _$ReminderFormController extends $Notifier<ReminderFormData> {
  late final _$args = ref.$arg as Reminder?;
  Reminder? get reminder => _$args;

  ReminderFormData build(Reminder? reminder);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReminderFormData, ReminderFormData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReminderFormData, ReminderFormData>,
              ReminderFormData,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
