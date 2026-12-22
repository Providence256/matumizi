// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'launch_theme_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(launchThemeRepository)
final launchThemeRepositoryProvider = LaunchThemeRepositoryProvider._();

final class LaunchThemeRepositoryProvider
    extends
        $FunctionalProvider<
          LaunchThemeRepository,
          LaunchThemeRepository,
          LaunchThemeRepository
        >
    with $Provider<LaunchThemeRepository> {
  LaunchThemeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'launchThemeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$launchThemeRepositoryHash();

  @$internal
  @override
  $ProviderElement<LaunchThemeRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LaunchThemeRepository create(Ref ref) {
    return launchThemeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LaunchThemeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LaunchThemeRepository>(value),
    );
  }
}

String _$launchThemeRepositoryHash() =>
    r'a10d354e1e071b15dbc83108cbf0b7c6aedb82cf';
