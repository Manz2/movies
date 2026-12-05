// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'discover_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(discoverTimerFactory)
final discoverTimerFactoryProvider = DiscoverTimerFactoryProvider._();

final class DiscoverTimerFactoryProvider
    extends
        $FunctionalProvider<
          DiscoverTimerFactory,
          DiscoverTimerFactory,
          DiscoverTimerFactory
        >
    with $Provider<DiscoverTimerFactory> {
  DiscoverTimerFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverTimerFactoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverTimerFactoryHash();

  @$internal
  @override
  $ProviderElement<DiscoverTimerFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiscoverTimerFactory create(Ref ref) {
    return discoverTimerFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoverTimerFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiscoverTimerFactory>(value),
    );
  }
}

String _$discoverTimerFactoryHash() =>
    r'fa919a1babf4faf1aa8e12a898c99cf5deeefb10';

/// Entprellter Suchbegriff für `/search/multi`.
///
/// Leere Eingaben setzen den Zustand sofort zurück, damit ohne Verzögerung
/// wieder die beliebten Titel angezeigt werden.

@ProviderFor(DiscoverQuery)
final discoverQueryProvider = DiscoverQueryProvider._();

/// Entprellter Suchbegriff für `/search/multi`.
///
/// Leere Eingaben setzen den Zustand sofort zurück, damit ohne Verzögerung
/// wieder die beliebten Titel angezeigt werden.
final class DiscoverQueryProvider
    extends $NotifierProvider<DiscoverQuery, String> {
  /// Entprellter Suchbegriff für `/search/multi`.
  ///
  /// Leere Eingaben setzen den Zustand sofort zurück, damit ohne Verzögerung
  /// wieder die beliebten Titel angezeigt werden.
  DiscoverQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverQueryHash();

  @$internal
  @override
  DiscoverQuery create() => DiscoverQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$discoverQueryHash() => r'640a32ea864d18b76b27d99b2789066c73058dbe';

/// Entprellter Suchbegriff für `/search/multi`.
///
/// Leere Eingaben setzen den Zustand sofort zurück, damit ohne Verzögerung
/// wieder die beliebten Titel angezeigt werden.

abstract class _$DiscoverQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Kombinierte Suche (`/search/multi`); ohne Suchbegriff leer.
///
/// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
/// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
/// `TmdbClient`.

@ProviderFor(discoverResults)
final discoverResultsProvider = DiscoverResultsProvider._();

/// Kombinierte Suche (`/search/multi`); ohne Suchbegriff leer.
///
/// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
/// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
/// `TmdbClient`.

final class DiscoverResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DiscoverResult>>,
          List<DiscoverResult>,
          FutureOr<List<DiscoverResult>>
        >
    with
        $FutureModifier<List<DiscoverResult>>,
        $FutureProvider<List<DiscoverResult>> {
  /// Kombinierte Suche (`/search/multi`); ohne Suchbegriff leer.
  ///
  /// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
  /// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
  /// `TmdbClient`.
  DiscoverResultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'discoverResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverResultsHash();

  @$internal
  @override
  $FutureProviderElement<List<DiscoverResult>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DiscoverResult>> create(Ref ref) {
    return discoverResults(ref);
  }
}

String _$discoverResultsHash() => r'e29ffe48bdbab00aa2b0761a2ac82f9d3904c434';

/// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).

@ProviderFor(discoverPopular)
final discoverPopularProvider = DiscoverPopularFamily._();

/// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).

final class DiscoverPopularProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DiscoverResult>>,
          List<DiscoverResult>,
          FutureOr<List<DiscoverResult>>
        >
    with
        $FutureModifier<List<DiscoverResult>>,
        $FutureProvider<List<DiscoverResult>> {
  /// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).
  DiscoverPopularProvider._({
    required DiscoverPopularFamily super.from,
    required MediaType super.argument,
  }) : super(
         retry: _noRetry,
         name: r'discoverPopularProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$discoverPopularHash();

  @override
  String toString() {
    return r'discoverPopularProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<DiscoverResult>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DiscoverResult>> create(Ref ref) {
    final argument = this.argument as MediaType;
    return discoverPopular(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is DiscoverPopularProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$discoverPopularHash() => r'b464a89eccdea4e7e83849186dbab6a245b8846a';

/// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).

final class DiscoverPopularFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<DiscoverResult>>, MediaType> {
  DiscoverPopularFamily._()
    : super(
        retry: _noRetry,
        name: r'discoverPopularProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).

  DiscoverPopularProvider call(MediaType type) =>
      DiscoverPopularProvider._(argument: type, from: this);

  @override
  String toString() => r'discoverPopularProvider';
}

/// Zufallsquelle für den großen Titel; in Tests überschreibbar.

@ProviderFor(discoverRandom)
final discoverRandomProvider = DiscoverRandomProvider._();

/// Zufallsquelle für den großen Titel; in Tests überschreibbar.

final class DiscoverRandomProvider
    extends $FunctionalProvider<Random, Random, Random>
    with $Provider<Random> {
  /// Zufallsquelle für den großen Titel; in Tests überschreibbar.
  DiscoverRandomProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverRandomProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverRandomHash();

  @$internal
  @override
  $ProviderElement<Random> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Random create(Ref ref) {
    return discoverRandom(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Random value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Random>(value),
    );
  }
}

String _$discoverRandomHash() => r'8ae9eae77cbd934319cce0c5ba8fe1530ac68b29';

@ProviderFor(discoverFeaturedHistory)
final discoverFeaturedHistoryProvider = DiscoverFeaturedHistoryProvider._();

final class DiscoverFeaturedHistoryProvider
    extends
        $FunctionalProvider<
          DiscoverFeaturedHistory,
          DiscoverFeaturedHistory,
          DiscoverFeaturedHistory
        >
    with $Provider<DiscoverFeaturedHistory> {
  DiscoverFeaturedHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverFeaturedHistoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverFeaturedHistoryHash();

  @$internal
  @override
  $ProviderElement<DiscoverFeaturedHistory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DiscoverFeaturedHistory create(Ref ref) {
    return discoverFeaturedHistory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DiscoverFeaturedHistory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DiscoverFeaturedHistory>(value),
    );
  }
}

String _$discoverFeaturedHistoryHash() =>
    r'33b940f0d2954ce487ecab4a29d56ef8640f7b43';

/// Zufälliger beliebter Film für den Kopf des Screens, `null` ohne Treffer.
///
/// Der Provider lebt so lange wie der Screen: Jeder neue Aufruf würfelt neu
/// und nimmt nicht denselben Film wie beim letzten Mal. Filme mit Poster
/// haben Vorrang, weil das Bild den Kopf füllt.

@ProviderFor(discoverFeatured)
final discoverFeaturedProvider = DiscoverFeaturedProvider._();

/// Zufälliger beliebter Film für den Kopf des Screens, `null` ohne Treffer.
///
/// Der Provider lebt so lange wie der Screen: Jeder neue Aufruf würfelt neu
/// und nimmt nicht denselben Film wie beim letzten Mal. Filme mit Poster
/// haben Vorrang, weil das Bild den Kopf füllt.

final class DiscoverFeaturedProvider
    extends
        $FunctionalProvider<
          AsyncValue<DiscoverResult?>,
          DiscoverResult?,
          FutureOr<DiscoverResult?>
        >
    with $FutureModifier<DiscoverResult?>, $FutureProvider<DiscoverResult?> {
  /// Zufälliger beliebter Film für den Kopf des Screens, `null` ohne Treffer.
  ///
  /// Der Provider lebt so lange wie der Screen: Jeder neue Aufruf würfelt neu
  /// und nimmt nicht denselben Film wie beim letzten Mal. Filme mit Poster
  /// haben Vorrang, weil das Bild den Kopf füllt.
  DiscoverFeaturedProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'discoverFeaturedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverFeaturedHash();

  @$internal
  @override
  $FutureProviderElement<DiscoverResult?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<DiscoverResult?> create(Ref ref) {
    return discoverFeatured(ref);
  }
}

String _$discoverFeaturedHash() => r'8e2d033fdfcb959167a6537ae6c427e65e0faee5';

/// Menge aller `MediaRef`s in der Bibliothek des aktuellen Nutzers.
/// Hängt indirekt über [libraryProvider] an `currentUidProvider`.

@ProviderFor(discoverLibraryRefs)
final discoverLibraryRefsProvider = DiscoverLibraryRefsProvider._();

/// Menge aller `MediaRef`s in der Bibliothek des aktuellen Nutzers.
/// Hängt indirekt über [libraryProvider] an `currentUidProvider`.

final class DiscoverLibraryRefsProvider
    extends $FunctionalProvider<Set<MediaRef>, Set<MediaRef>, Set<MediaRef>>
    with $Provider<Set<MediaRef>> {
  /// Menge aller `MediaRef`s in der Bibliothek des aktuellen Nutzers.
  /// Hängt indirekt über [libraryProvider] an `currentUidProvider`.
  DiscoverLibraryRefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverLibraryRefsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverLibraryRefsHash();

  @$internal
  @override
  $ProviderElement<Set<MediaRef>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Set<MediaRef> create(Ref ref) {
    return discoverLibraryRefs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<MediaRef> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<MediaRef>>(value),
    );
  }
}

String _$discoverLibraryRefsHash() =>
    r'f30f22a16a79d007db17fffa4d17194fd70a25d6';
