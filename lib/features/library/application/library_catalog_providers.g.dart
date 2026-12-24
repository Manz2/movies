// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Suchbegriff, für den der Nutzer „Zurück zur Bibliothek“ gewählt hat.
///
/// Hängt von [currentUidProvider] ab, damit nach einem Kontowechsel nichts
/// übrig bleibt. Ein anderer Suchbegriff hebt die Entscheidung auf.

@ProviderFor(LibraryCatalogDismissal)
final libraryCatalogDismissalProvider = LibraryCatalogDismissalProvider._();

/// Suchbegriff, für den der Nutzer „Zurück zur Bibliothek“ gewählt hat.
///
/// Hängt von [currentUidProvider] ab, damit nach einem Kontowechsel nichts
/// übrig bleibt. Ein anderer Suchbegriff hebt die Entscheidung auf.
final class LibraryCatalogDismissalProvider
    extends $NotifierProvider<LibraryCatalogDismissal, String?> {
  /// Suchbegriff, für den der Nutzer „Zurück zur Bibliothek“ gewählt hat.
  ///
  /// Hängt von [currentUidProvider] ab, damit nach einem Kontowechsel nichts
  /// übrig bleibt. Ein anderer Suchbegriff hebt die Entscheidung auf.
  LibraryCatalogDismissalProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryCatalogDismissalProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryCatalogDismissalHash();

  @$internal
  @override
  LibraryCatalogDismissal create() => LibraryCatalogDismissal();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$libraryCatalogDismissalHash() =>
    r'58e9a14a1d926e523f4134d52bb402e73651d307';

/// Suchbegriff, für den der Nutzer „Zurück zur Bibliothek“ gewählt hat.
///
/// Hängt von [currentUidProvider] ab, damit nach einem Kontowechsel nichts
/// übrig bleibt. Ein anderer Suchbegriff hebt die Entscheidung auf.

abstract class _$LibraryCatalogDismissal extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt nur um, wenn kein Filter aktiv ist (sonst läge der leere
/// Treffer an den Filtern) und der Nutzer nicht bereits zurückgeschaltet hat.
/// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
/// Titel hinein.

@ProviderFor(libraryCatalogQuery)
final libraryCatalogQueryProvider = LibraryCatalogQueryProvider._();

/// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
/// läuft; sonst `null`.
///
/// Die Suche schwenkt nur um, wenn kein Filter aktiv ist (sonst läge der leere
/// Treffer an den Filtern) und der Nutzer nicht bereits zurückgeschaltet hat.
/// Eine leere Bibliothek schwenkt sofort um: Über die Suche kommen die ersten
/// Titel hinein.

final class LibraryCatalogQueryProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Suchbegriff für die Katalogsuche, solange die Bibliothekssuche ins Leere
  /// läuft; sonst `null`.
  ///
  /// Die Suche schwenkt nur um, wenn kein Filter aktiv ist (sonst läge der leere
  /// Treffer an den Filtern) und der Nutzer nicht bereits zurückgeschaltet hat.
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
    r'50ff812dc21618e1f3a7bcabc00f1f2580eeb911';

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
