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

String _$tmdbClientHash() => r'2914fe1c9b002caaf29df3456320086fa5621391';
