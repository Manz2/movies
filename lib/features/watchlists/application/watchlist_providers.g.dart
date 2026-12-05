// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watchlist_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(watchlistRepository)
final watchlistRepositoryProvider = WatchlistRepositoryProvider._();

final class WatchlistRepositoryProvider
    extends
        $FunctionalProvider<
          WatchlistRepository?,
          WatchlistRepository?,
          WatchlistRepository?
        >
    with $Provider<WatchlistRepository?> {
  WatchlistRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchlistRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchlistRepositoryHash();

  @$internal
  @override
  $ProviderElement<WatchlistRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WatchlistRepository? create(Ref ref) {
    return watchlistRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchlistRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchlistRepository?>(value),
    );
  }
}

String _$watchlistRepositoryHash() =>
    r'd80348984cf6becec5e03b16600183773ecf8f2c';

@ProviderFor(watchlists)
final watchlistsProvider = WatchlistsProvider._();

final class WatchlistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Watchlist>>,
          AsyncValue<List<Watchlist>>,
          AsyncValue<List<Watchlist>>
        >
    with $Provider<AsyncValue<List<Watchlist>>> {
  WatchlistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchlistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchlistsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Watchlist>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Watchlist>> create(Ref ref) {
    return watchlists(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Watchlist>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Watchlist>>>(value),
    );
  }
}

String _$watchlistsHash() => r'25af3d943dd4ec33128cee824059de20726b4b8f';

@ProviderFor(_watchlistsForUid)
final _watchlistsForUidProvider = _WatchlistsForUidFamily._();

final class _WatchlistsForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Watchlist>>,
          List<Watchlist>,
          Stream<List<Watchlist>>
        >
    with $FutureModifier<List<Watchlist>>, $StreamProvider<List<Watchlist>> {
  _WatchlistsForUidProvider._({
    required _WatchlistsForUidFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_watchlistsForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_watchlistsForUidHash();

  @override
  String toString() {
    return r'_watchlistsForUidProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Watchlist>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Watchlist>> create(Ref ref) {
    final argument = this.argument as String;
    return _watchlistsForUid(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _WatchlistsForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_watchlistsForUidHash() => r'6a29e471bfa3b7f8f9903ed9384235dde27a420f';

final class _WatchlistsForUidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Watchlist>>, String> {
  _WatchlistsForUidFamily._()
    : super(
        retry: null,
        name: r'_watchlistsForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _WatchlistsForUidProvider call(String uid) =>
      _WatchlistsForUidProvider._(argument: uid, from: this);

  @override
  String toString() => r'_watchlistsForUidProvider';
}

@ProviderFor(watchlistItems)
final watchlistItemsProvider = WatchlistItemsFamily._();

final class WatchlistItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WatchlistItem>>,
          AsyncValue<List<WatchlistItem>>,
          AsyncValue<List<WatchlistItem>>
        >
    with $Provider<AsyncValue<List<WatchlistItem>>> {
  WatchlistItemsProvider._({
    required WatchlistItemsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'watchlistItemsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$watchlistItemsHash();

  @override
  String toString() {
    return r'watchlistItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<WatchlistItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<WatchlistItem>> create(Ref ref) {
    final argument = this.argument as String;
    return watchlistItems(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<WatchlistItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<WatchlistItem>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is WatchlistItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$watchlistItemsHash() => r'c65ca566c67eb637663f5f0947deebb4f438fb02';

final class WatchlistItemsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<WatchlistItem>>, String> {
  WatchlistItemsFamily._()
    : super(
        retry: null,
        name: r'watchlistItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  WatchlistItemsProvider call(String watchlistId) =>
      WatchlistItemsProvider._(argument: watchlistId, from: this);

  @override
  String toString() => r'watchlistItemsProvider';
}

@ProviderFor(_watchlistItemsForUid)
final _watchlistItemsForUidProvider = _WatchlistItemsForUidFamily._();

final class _WatchlistItemsForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WatchlistItem>>,
          List<WatchlistItem>,
          Stream<List<WatchlistItem>>
        >
    with
        $FutureModifier<List<WatchlistItem>>,
        $StreamProvider<List<WatchlistItem>> {
  _WatchlistItemsForUidProvider._({
    required _WatchlistItemsForUidFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'_watchlistItemsForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_watchlistItemsForUidHash();

  @override
  String toString() {
    return r'_watchlistItemsForUidProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<WatchlistItem>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<WatchlistItem>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return _watchlistItemsForUid(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is _WatchlistItemsForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_watchlistItemsForUidHash() =>
    r'9f6ab2b585a8a17a34b993c1a2e8606ea15dbac1';

final class _WatchlistItemsForUidFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<WatchlistItem>>,
          (String, String)
        > {
  _WatchlistItemsForUidFamily._()
    : super(
        retry: null,
        name: r'_watchlistItemsForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _WatchlistItemsForUidProvider call(String uid, String watchlistId) =>
      _WatchlistItemsForUidProvider._(argument: (uid, watchlistId), from: this);

  @override
  String toString() => r'_watchlistItemsForUidProvider';
}
