// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt erst um, wenn auch ohne die gewählten Filter nichts in
/// der Bibliothek liegt ([filteredLibraryProvider] setzt sie dafür aus).
/// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
/// Titel hinein.

@ProviderFor(libraryCatalogQuery)
final libraryCatalogQueryProvider = LibraryCatalogQueryProvider._();

/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt erst um, wenn auch ohne die gewählten Filter nichts in
/// der Bibliothek liegt ([filteredLibraryProvider] setzt sie dafür aus).
/// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
/// Titel hinein.

final class LibraryCatalogQueryProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
  /// läuft; sonst `null`.
  ///
  /// Die Suche schwenkt erst um, wenn auch ohne die gewählten Filter nichts in
  /// der Bibliothek liegt ([filteredLibraryProvider] setzt sie dafür aus).
  /// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
  /// Titel hinein.
  LibraryCatalogQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryCatalogQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryCatalogQueryHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return libraryCatalogQuery(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$libraryCatalogQueryHash() =>
    r'caca065081ec7e8a893ad8d4b05ed0a59d062115';

/// Katalogtreffer zu [libraryCatalogQueryProvider]; `null` ohne Umschwenken.
///
/// Der geteilte [discoverQueryProvider] entprellt die Eingabe. Bis er den
/// Begriff übernommen hat, gilt die Suche als ladend, damit kein leeres
/// Ergebnis aufblitzt.

@ProviderFor(libraryCatalogResults)
final libraryCatalogResultsProvider = LibraryCatalogResultsProvider._();

/// Katalogtreffer zu [libraryCatalogQueryProvider]; `null` ohne Umschwenken.
///
/// Der geteilte [discoverQueryProvider] entprellt die Eingabe. Bis er den
/// Begriff übernommen hat, gilt die Suche als ladend, damit kein leeres
/// Ergebnis aufblitzt.

final class LibraryCatalogResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DiscoverResult>>?,
          AsyncValue<List<DiscoverResult>>?,
          AsyncValue<List<DiscoverResult>>?
        >
    with $Provider<AsyncValue<List<DiscoverResult>>?> {
  /// Katalogtreffer zu [libraryCatalogQueryProvider]; `null` ohne Umschwenken.
  ///
  /// Der geteilte [discoverQueryProvider] entprellt die Eingabe. Bis er den
  /// Begriff übernommen hat, gilt die Suche als ladend, damit kein leeres
  /// Ergebnis aufblitzt.
  LibraryCatalogResultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryCatalogResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryCatalogResultsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<DiscoverResult>>?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<DiscoverResult>>? create(Ref ref) {
    return libraryCatalogResults(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<DiscoverResult>>? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<DiscoverResult>>?>(
        value,
      ),
    );
  }
}

String _$libraryCatalogResultsHash() =>
    r'8058de3295dafed0deedc139c5894f1d2b565cfe';
