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

/// Rohdaten der Gewinn-Details. In Tests gezielt überschreibbar.

@ProviderFor(oscarAwardsJson)
final oscarAwardsJsonProvider = OscarAwardsJsonProvider._();

/// Rohdaten der Gewinn-Details. In Tests gezielt überschreibbar.

final class OscarAwardsJsonProvider
    extends $FunctionalProvider<AsyncValue<String>, String, FutureOr<String>>
    with $FutureModifier<String>, $FutureProvider<String> {
  /// Rohdaten der Gewinn-Details. In Tests gezielt überschreibbar.
  OscarAwardsJsonProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'oscarAwardsJsonProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$oscarAwardsJsonHash();

  @$internal
  @override
  $FutureProviderElement<String> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String> create(Ref ref) {
    return oscarAwardsJson(ref);
  }
}

String _$oscarAwardsJsonHash() => r'2f1ddbbed7bdc420ec1744286ef9389bfa8f9d52';

/// Lädt `assets/data/oscar_awards.json` einmalig lazy.

@ProviderFor(oscarAwards)
final oscarAwardsProvider = OscarAwardsProvider._();

/// Lädt `assets/data/oscar_awards.json` einmalig lazy.

final class OscarAwardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<OscarAwards>,
          OscarAwards,
          FutureOr<OscarAwards>
        >
    with $FutureModifier<OscarAwards>, $FutureProvider<OscarAwards> {
  /// Lädt `assets/data/oscar_awards.json` einmalig lazy.
  OscarAwardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'oscarAwardsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$oscarAwardsHash();

  @$internal
  @override
  $FutureProviderElement<OscarAwards> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<OscarAwards> create(Ref ref) {
    return oscarAwards(ref);
  }
}

String _$oscarAwardsHash() => r'38c29f3184c2501e968d943979141f7d819add05';

/// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.

@ProviderFor(filmOscarAwards)
final filmOscarAwardsProvider = FilmOscarAwardsFamily._();

/// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.

final class FilmOscarAwardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OscarAward>>,
          AsyncValue<List<OscarAward>>,
          AsyncValue<List<OscarAward>>
        >
    with $Provider<AsyncValue<List<OscarAward>>> {
  /// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.
  FilmOscarAwardsProvider._({
    required FilmOscarAwardsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'filmOscarAwardsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$filmOscarAwardsHash();

  @override
  String toString() {
    return r'filmOscarAwardsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<OscarAward>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<OscarAward>> create(Ref ref) {
    final argument = this.argument as String?;
    return filmOscarAwards(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<OscarAward>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<OscarAward>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is FilmOscarAwardsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$filmOscarAwardsHash() => r'75ef49f7fc140634e85467f294cd1e521c05ecef';

/// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.

final class FilmOscarAwardsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<OscarAward>>, String?> {
  FilmOscarAwardsFamily._()
    : super(
        retry: null,
        name: r'filmOscarAwardsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gewonnene Oscars eines Titels, leer ohne Daten oder IMDb-ID.

  FilmOscarAwardsProvider call(String? imdbId) =>
      FilmOscarAwardsProvider._(argument: imdbId, from: this);

  @override
  String toString() => r'filmOscarAwardsProvider';
}

/// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.

@ProviderFor(personOscarAwards)
final personOscarAwardsProvider = PersonOscarAwardsFamily._();

/// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.

final class PersonOscarAwardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<OscarAward>>,
          AsyncValue<List<OscarAward>>,
          AsyncValue<List<OscarAward>>
        >
    with $Provider<AsyncValue<List<OscarAward>>> {
  /// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.
  PersonOscarAwardsProvider._({
    required PersonOscarAwardsFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'personOscarAwardsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$personOscarAwardsHash();

  @override
  String toString() {
    return r'personOscarAwardsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<OscarAward>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<OscarAward>> create(Ref ref) {
    final argument = this.argument as String?;
    return personOscarAwards(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<OscarAward>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<OscarAward>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PersonOscarAwardsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$personOscarAwardsHash() => r'7f377af6ffa650d3a83ed5e2d812518287ca417d';

/// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.

final class PersonOscarAwardsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<OscarAward>>, String?> {
  PersonOscarAwardsFamily._()
    : super(
        retry: null,
        name: r'personOscarAwardsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gewonnene Oscars einer Person, leer ohne Daten oder IMDb-ID.

  PersonOscarAwardsProvider call(String? imdbId) =>
      PersonOscarAwardsProvider._(argument: imdbId, from: this);

  @override
  String toString() => r'personOscarAwardsProvider';
}
