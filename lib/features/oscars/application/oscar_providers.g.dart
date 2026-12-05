// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'oscar_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lädt die Rohdaten aus den App-Assets. In Tests gezielt überschreibbar.

@ProviderFor(oscarWinsJson)
final oscarWinsJsonProvider = OscarWinsJsonProvider._();

/// Lädt die Rohdaten aus den App-Assets. In Tests gezielt überschreibbar.

final class OscarWinsJsonProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Lädt die Rohdaten aus den App-Assets. In Tests gezielt überschreibbar.
  OscarWinsJsonProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'oscarWinsJsonProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$oscarWinsJsonHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return oscarWinsJson(ref);
  }
}

String _$oscarWinsJsonHash() => r'1af75d16f8fb0dd4bb413e46058aad47c58f754b';

/// Lädt `assets/data/oscar_wins.json` einmalig lazy und hält die Map im Speicher
/// (`keepAlive: true`) für O(1)-Lookups pro IMDb-ID.

@ProviderFor(oscarWins)
final oscarWinsProvider = OscarWinsProvider._();

/// Lädt `assets/data/oscar_wins.json` einmalig lazy und hält die Map im Speicher
/// (`keepAlive: true`) für O(1)-Lookups pro IMDb-ID.

final class OscarWinsProvider
    extends
        $FunctionalProvider<
          AsyncValue<OscarWins>,
          OscarWins,
          FutureOr<OscarWins>
        >
    with $FutureModifier<OscarWins>, $FutureProvider<OscarWins> {
  /// Lädt `assets/data/oscar_wins.json` einmalig lazy und hält die Map im Speicher
  /// (`keepAlive: true`) für O(1)-Lookups pro IMDb-ID.
  OscarWinsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'oscarWinsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$oscarWinsHash();

  @$internal
  @override
  $FutureProviderElement<OscarWins> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<OscarWins> create(Ref ref) {
    return oscarWins(ref);
  }
}

String _$oscarWinsHash() => r'7b5cedd18965466e35b51363c8f3d0cb9b52da65';

/// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
/// unbekanntem Titel).

@ProviderFor(oscarWinsForImdb)
final oscarWinsForImdbProvider = OscarWinsForImdbFamily._();

/// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
/// unbekanntem Titel).

final class OscarWinsForImdbProvider
    extends
        $FunctionalProvider<AsyncValue<int>, AsyncValue<int>, AsyncValue<int>>
    with $Provider<AsyncValue<int>> {
  /// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
  /// unbekanntem Titel).
  OscarWinsForImdbProvider._({
    required OscarWinsForImdbFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'oscarWinsForImdbProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$oscarWinsForImdbHash();

  @override
  String toString() {
    return r'oscarWinsForImdbProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AsyncValue<int> create(Ref ref) {
    final argument = this.argument as String?;
    return oscarWinsForImdb(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is OscarWinsForImdbProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$oscarWinsForImdbHash() => r'3894e753f1ab982a2a9904d66abadb03bb4c80a9';

/// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
/// unbekanntem Titel).

final class OscarWinsForImdbFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<int>, String?> {
  OscarWinsForImdbFamily._()
    : super(
        retry: null,
        name: r'oscarWinsForImdbProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Liefert die Anzahl gewonnener Oscars für [imdbId] (`0` bei fehlender ID oder
  /// unbekanntem Titel).

  OscarWinsForImdbProvider call(String? imdbId) =>
      OscarWinsForImdbProvider._(argument: imdbId, from: this);

  @override
  String toString() => r'oscarWinsForImdbProvider';
}
