// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crashlytics_user.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Hält die Crashlytics-User-ID synchron zur UID (Login setzt, Logout leert).
/// Wird von der App einmal beobachtet.

@ProviderFor(crashlyticsUserSync)
final crashlyticsUserSyncProvider = CrashlyticsUserSyncProvider._();

/// Hält die Crashlytics-User-ID synchron zur UID (Login setzt, Logout leert).
/// Wird von der App einmal beobachtet.

final class CrashlyticsUserSyncProvider
    extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Hält die Crashlytics-User-ID synchron zur UID (Login setzt, Logout leert).
  /// Wird von der App einmal beobachtet.
  CrashlyticsUserSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'crashlyticsUserSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$crashlyticsUserSyncHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return crashlyticsUserSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$crashlyticsUserSyncHash() =>
    r'e74e31b588d9bcc05ec988dce291cee38a265882';
