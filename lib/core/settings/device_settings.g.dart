// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Wird in `bootstrap()` erzeugt und per Override bereitgestellt, weil das
/// Laden asynchron ist und die Einstellungen ab dem ersten Frame gelten.

@ProviderFor(sharedPreferences)
final sharedPreferencesProvider = SharedPreferencesProvider._();

/// Wird in `bootstrap()` erzeugt und per Override bereitgestellt, weil das
/// Laden asynchron ist und die Einstellungen ab dem ersten Frame gelten.

final class SharedPreferencesProvider
    extends
        $FunctionalProvider<
          SharedPreferencesWithCache,
          SharedPreferencesWithCache,
          SharedPreferencesWithCache
        >
    with $Provider<SharedPreferencesWithCache> {
  /// Wird in `bootstrap()` erzeugt und per Override bereitgestellt, weil das
  /// Laden asynchron ist und die Einstellungen ab dem ersten Frame gelten.
  SharedPreferencesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sharedPreferencesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sharedPreferencesHash();

  @$internal
  @override
  $ProviderElement<SharedPreferencesWithCache> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SharedPreferencesWithCache create(Ref ref) {
    return sharedPreferences(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SharedPreferencesWithCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SharedPreferencesWithCache>(value),
    );
  }
}

String _$sharedPreferencesHash() => r'd2e891e10471b424e519d90c8f35728d632b70cc';

@ProviderFor(DeviceSettingsNotifier)
final deviceSettingsProvider = DeviceSettingsNotifierProvider._();

final class DeviceSettingsNotifierProvider
    extends $NotifierProvider<DeviceSettingsNotifier, DeviceSettings> {
  DeviceSettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceSettingsNotifierHash();

  @$internal
  @override
  DeviceSettingsNotifier create() => DeviceSettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceSettings value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceSettings>(value),
    );
  }
}

String _$deviceSettingsNotifierHash() =>
    r'33fc97232a957241900246ec7f104d0c56f48b37';

abstract class _$DeviceSettingsNotifier extends $Notifier<DeviceSettings> {
  DeviceSettings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DeviceSettings, DeviceSettings>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DeviceSettings, DeviceSettings>,
              DeviceSettings,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
