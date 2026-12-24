// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmdb_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// HTTP-Cache auf der Platte (App-Cache-Verzeichnis).

@ProviderFor(tmdbCacheStore)
final tmdbCacheStoreProvider = TmdbCacheStoreProvider._();

/// HTTP-Cache auf der Platte (App-Cache-Verzeichnis).

final class TmdbCacheStoreProvider
    extends
        $FunctionalProvider<
          AsyncValue<CacheStore>,
          CacheStore,
          FutureOr<CacheStore>
        >
    with $FutureModifier<CacheStore>, $FutureProvider<CacheStore> {
  /// HTTP-Cache auf der Platte (App-Cache-Verzeichnis).
  TmdbCacheStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tmdbCacheStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tmdbCacheStoreHash();

  @$internal
  @override
  $FutureProviderElement<CacheStore> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<CacheStore> create(Ref ref) {
    return tmdbCacheStore(ref);
  }
}

String _$tmdbCacheStoreHash() => r'b190ea034a6a6cda90f485c969b77a98ce0bcfb6';

/// Zähler der echten TMDB-Anfragen, nur für die Beobachtung des Verbrauchs.

@ProviderFor(tmdbRequestStats)
final tmdbRequestStatsProvider = TmdbRequestStatsProvider._();

/// Zähler der echten TMDB-Anfragen, nur für die Beobachtung des Verbrauchs.

final class TmdbRequestStatsProvider
    extends
        $FunctionalProvider<
          TmdbRequestStats,
          TmdbRequestStats,
          TmdbRequestStats
        >
    with $Provider<TmdbRequestStats> {
  /// Zähler der echten TMDB-Anfragen, nur für die Beobachtung des Verbrauchs.
  TmdbRequestStatsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tmdbRequestStatsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tmdbRequestStatsHash();

  @$internal
  @override
  $ProviderElement<TmdbRequestStats> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TmdbRequestStats create(Ref ref) {
    return tmdbRequestStats(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TmdbRequestStats value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TmdbRequestStats>(value),
    );
  }
}

String _$tmdbRequestStatsHash() => r'041251fd3a351a30a90c3a256d4129f041952eb4';

@ProviderFor(tmdbClient)
final tmdbClientProvider = TmdbClientProvider._();

final class TmdbClientProvider
    extends
        $FunctionalProvider<
          AsyncValue<TmdbClient>,
          TmdbClient,
          FutureOr<TmdbClient>
        >
    with $FutureModifier<TmdbClient>, $FutureProvider<TmdbClient> {
  TmdbClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tmdbClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tmdbClientHash();

  @$internal
  @override
  $FutureProviderElement<TmdbClient> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<TmdbClient> create(Ref ref) {
    return tmdbClient(ref);
  }
}

String _$tmdbClientHash() => r'96c958a4d2217179f6e8013179f1d3453c295fcd';
