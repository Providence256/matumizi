// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_layout.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether the app runs on a tablet, from the screen's size (not the
/// window's: an iPad in split screen is still one). Read once, when the
/// router is made: on a tablet, the screens opened from a tab stay in the
/// tab (shown on the right), on a phone they cover the tabs.

@ProviderFor(tabletDevice)
final tabletDeviceProvider = TabletDeviceProvider._();

/// Whether the app runs on a tablet, from the screen's size (not the
/// window's: an iPad in split screen is still one). Read once, when the
/// router is made: on a tablet, the screens opened from a tab stay in the
/// tab (shown on the right), on a phone they cover the tabs.

final class TabletDeviceProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether the app runs on a tablet, from the screen's size (not the
  /// window's: an iPad in split screen is still one). Read once, when the
  /// router is made: on a tablet, the screens opened from a tab stay in the
  /// tab (shown on the right), on a phone they cover the tabs.
  TabletDeviceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tabletDeviceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tabletDeviceHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return tabletDevice(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$tabletDeviceHash() => r'8514a3a0c31738b40ca7b6c1c18d98049d0cb682';
