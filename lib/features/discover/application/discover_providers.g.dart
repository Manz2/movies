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

/// Ausgewählter Medientyp für die beliebten Titel ohne Suchbegriff.

@ProviderFor(DiscoverPopularType)
final discoverPopularTypeProvider = DiscoverPopularTypeProvider._();

/// Ausgewählter Medientyp für die beliebten Titel ohne Suchbegriff.
final class DiscoverPopularTypeProvider
    extends $NotifierProvider<DiscoverPopularType, MediaType> {
  /// Ausgewählter Medientyp für die beliebten Titel ohne Suchbegriff.
  DiscoverPopularTypeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'discoverPopularTypeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$discoverPopularTypeHash();

  @$internal
  @override
  DiscoverPopularType create() => DiscoverPopularType();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaType value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaType>(value),
    );
  }
}

String _$discoverPopularTypeHash() =>
    r'683133ec952f8fba32f891907440b72d49cf3a9b';

/// Ausgewählter Medientyp für die beliebten Titel ohne Suchbegriff.

abstract class _$DiscoverPopularType extends $Notifier<MediaType> {
  MediaType build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MediaType, MediaType>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MediaType, MediaType>,
              MediaType,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Lädt bei leerem Suchbegriff beliebte Titel (`/movie/popular` oder
/// `/tv/popular`), sonst die kombinierte Suche (`/search/multi`).
///
/// Veraltete Antworten werden durch die Provider-Invalidierung bei neuer
/// Eingabe verworfen. Retries übernimmt bereits der `RetryInterceptor` in
/// `TmdbClient`.

@ProviderFor(discoverResults)
final discoverResultsProvider = DiscoverResultsProvider._();

/// Lädt bei leerem Suchbegriff beliebte Titel (`/movie/popular` oder
/// `/tv/popular`), sonst die kombinierte Suche (`/search/multi`).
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
  /// Lädt bei leerem Suchbegriff beliebte Titel (`/movie/popular` oder
  /// `/tv/popular`), sonst die kombinierte Suche (`/search/multi`).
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

String _$discoverResultsHash() => r'30da2040bd06dcee02a577b77bddfa85cd419cf4';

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
