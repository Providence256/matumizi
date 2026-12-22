// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_photo_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The profile photo the user uploaded, kept on the device (one per
/// account). The state is its relative path, or null.
///
/// Keyed by the user's uid, so each account on the device has its own photo.

@ProviderFor(ProfilePhotoController)
final profilePhotoProvider = ProfilePhotoControllerFamily._();

/// The profile photo the user uploaded, kept on the device (one per
/// account). The state is its relative path, or null.
///
/// Keyed by the user's uid, so each account on the device has its own photo.
final class ProfilePhotoControllerProvider
    extends $NotifierProvider<ProfilePhotoController, String?> {
  /// The profile photo the user uploaded, kept on the device (one per
  /// account). The state is its relative path, or null.
  ///
  /// Keyed by the user's uid, so each account on the device has its own photo.
  ProfilePhotoControllerProvider._({
    required ProfilePhotoControllerFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profilePhotoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profilePhotoControllerHash();

  @override
  String toString() {
    return r'profilePhotoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProfilePhotoController create() => ProfilePhotoController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProfilePhotoControllerProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profilePhotoControllerHash() =>
    r'70f673ef2a7773abc02ec889a7abe57190b8fa2a';

/// The profile photo the user uploaded, kept on the device (one per
/// account). The state is its relative path, or null.
///
/// Keyed by the user's uid, so each account on the device has its own photo.

final class ProfilePhotoControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          ProfilePhotoController,
          String?,
          String?,
          String?,
          String
        > {
  ProfilePhotoControllerFamily._()
    : super(
        retry: null,
        name: r'profilePhotoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The profile photo the user uploaded, kept on the device (one per
  /// account). The state is its relative path, or null.
  ///
  /// Keyed by the user's uid, so each account on the device has its own photo.

  ProfilePhotoControllerProvider call(String uid) =>
      ProfilePhotoControllerProvider._(argument: uid, from: this);

  @override
  String toString() => r'profilePhotoProvider';
}

/// The profile photo the user uploaded, kept on the device (one per
/// account). The state is its relative path, or null.
///
/// Keyed by the user's uid, so each account on the device has its own photo.

abstract class _$ProfilePhotoController extends $Notifier<String?> {
  late final _$args = ref.$arg as String;
  String get uid => _$args;

  String? build(String uid);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
