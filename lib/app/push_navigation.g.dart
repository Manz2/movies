// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_navigation.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Öffnet nach einem Tap auf eine Benachrichtigung die Detailseite, sobald die
/// Anmeldung feststeht. Wird von der App einmal beobachtet.

@ProviderFor(pushNavigation)
final pushNavigationProvider = PushNavigationProvider._();

/// Öffnet nach einem Tap auf eine Benachrichtigung die Detailseite, sobald die
/// Anmeldung feststeht. Wird von der App einmal beobachtet.

final class PushNavigationProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  /// Öffnet nach einem Tap auf eine Benachrichtigung die Detailseite, sobald die
  /// Anmeldung feststeht. Wird von der App einmal beobachtet.
  PushNavigationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushNavigationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushNavigationHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return pushNavigation(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$pushNavigationHash() => r'bf9739c3fbdf4b253db5c33bcb5cdad810621430';
