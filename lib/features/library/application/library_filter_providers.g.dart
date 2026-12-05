// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_filter_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Filter-, Such- und Sortierzustand der Bibliothek.
///
/// Hängt von [currentUidProvider] ab, damit beim Abmelden oder Kontowechsel
/// kein Filter- oder Suchzustand in ein anderes Konto übernommen wird.

@ProviderFor(LibraryFilterNotifier)
final libraryFilterProvider = LibraryFilterNotifierProvider._();

/// Filter-, Such- und Sortierzustand der Bibliothek.
///
/// Hängt von [currentUidProvider] ab, damit beim Abmelden oder Kontowechsel
/// kein Filter- oder Suchzustand in ein anderes Konto übernommen wird.
final class LibraryFilterNotifierProvider
    extends $NotifierProvider<LibraryFilterNotifier, LibraryFilter> {
  /// Filter-, Such- und Sortierzustand der Bibliothek.
  ///
  /// Hängt von [currentUidProvider] ab, damit beim Abmelden oder Kontowechsel
  /// kein Filter- oder Suchzustand in ein anderes Konto übernommen wird.
  LibraryFilterNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryFilterNotifierHash();

  @$internal
  @override
  LibraryFilterNotifier create() => LibraryFilterNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryFilter>(value),
    );
  }
}

String _$libraryFilterNotifierHash() =>
    r'64e74d65759646a1c992a6e3278fa96b59ddfdb7';

/// Filter-, Such- und Sortierzustand der Bibliothek.
///
/// Hängt von [currentUidProvider] ab, damit beim Abmelden oder Kontowechsel
/// kein Filter- oder Suchzustand in ein anderes Konto übernommen wird.

abstract class _$LibraryFilterNotifier extends $Notifier<LibraryFilter> {
  LibraryFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryFilter, LibraryFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryFilter, LibraryFilter>,
              LibraryFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Wirksame Sortieroption und Richtung (Filter-Auswahl vor Geräte-Standard).

@ProviderFor(effectiveLibrarySort)
final effectiveLibrarySortProvider = EffectiveLibrarySortProvider._();

/// Wirksame Sortieroption und Richtung (Filter-Auswahl vor Geräte-Standard).

final class EffectiveLibrarySortProvider
    extends
        $FunctionalProvider<
          ({bool ascending, SortOption sort}),
          ({bool ascending, SortOption sort}),
          ({bool ascending, SortOption sort})
        >
    with $Provider<({bool ascending, SortOption sort})> {
  /// Wirksame Sortieroption und Richtung (Filter-Auswahl vor Geräte-Standard).
  EffectiveLibrarySortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'effectiveLibrarySortProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$effectiveLibrarySortHash();

  @$internal
  @override
  $ProviderElement<({bool ascending, SortOption sort})> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ({bool ascending, SortOption sort}) create(Ref ref) {
    return effectiveLibrarySort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(({bool ascending, SortOption sort}) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<({bool ascending, SortOption sort})>(
        value,
      ),
    );
  }
}

String _$effectiveLibrarySortHash() =>
    r'7fa36707e260493852bbe6a3589865719df05856';

/// Gesamtzähler der Bibliothek bezogen auf die ungefilterte Quellliste
/// abzüglich lokal bereits weggewischter, noch nicht im Stream entfernter
/// Einträge.

@ProviderFor(libraryTotalCount)
final libraryTotalCountProvider = LibraryTotalCountProvider._();

/// Gesamtzähler der Bibliothek bezogen auf die ungefilterte Quellliste
/// abzüglich lokal bereits weggewischter, noch nicht im Stream entfernter
/// Einträge.

final class LibraryTotalCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Gesamtzähler der Bibliothek bezogen auf die ungefilterte Quellliste
  /// abzüglich lokal bereits weggewischter, noch nicht im Stream entfernter
  /// Einträge.
  LibraryTotalCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryTotalCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryTotalCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return libraryTotalCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$libraryTotalCountHash() => r'eec21515333b913da1adcaf3618b17857ae94ee0';

/// Trefferzahl, die [draft] nach dem Anwenden hätte. Die Sortierung ändert
/// daran nichts.

@ProviderFor(libraryFilterPreviewCount)
final libraryFilterPreviewCountProvider = LibraryFilterPreviewCountFamily._();

/// Trefferzahl, die [draft] nach dem Anwenden hätte. Die Sortierung ändert
/// daran nichts.

final class LibraryFilterPreviewCountProvider
    extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Trefferzahl, die [draft] nach dem Anwenden hätte. Die Sortierung ändert
  /// daran nichts.
  LibraryFilterPreviewCountProvider._({
    required LibraryFilterPreviewCountFamily super.from,
    required LibraryFilter super.argument,
  }) : super(
         retry: null,
         name: r'libraryFilterPreviewCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryFilterPreviewCountHash();

  @override
  String toString() {
    return r'libraryFilterPreviewCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as LibraryFilter;
    return libraryFilterPreviewCount(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryFilterPreviewCountProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryFilterPreviewCountHash() =>
    r'21550e0f383da97d10439d56905a46bc821e5e5f';

/// Trefferzahl, die [draft] nach dem Anwenden hätte. Die Sortierung ändert
/// daran nichts.

final class LibraryFilterPreviewCountFamily extends $Family
    with $FunctionalFamilyOverride<int, LibraryFilter> {
  LibraryFilterPreviewCountFamily._()
    : super(
        retry: null,
        name: r'libraryFilterPreviewCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Trefferzahl, die [draft] nach dem Anwenden hätte. Die Sortierung ändert
  /// daran nichts.

  LibraryFilterPreviewCountProvider call(LibraryFilter draft) =>
      LibraryFilterPreviewCountProvider._(argument: draft, from: this);

  @override
  String toString() => r'libraryFilterPreviewCountProvider';
}

/// Abgeleitete Trefferliste aus [libraryProvider], [libraryFilterProvider] und
/// [effectiveLibrarySortProvider]. Greift bei jeder Änderung auf die unveränderte
/// Quellliste zu und blendet lokal weggewischte Einträge bis zum Stream-Abgleich
/// sofort aus.

@ProviderFor(filteredLibrary)
final filteredLibraryProvider = FilteredLibraryProvider._();

/// Abgeleitete Trefferliste aus [libraryProvider], [libraryFilterProvider] und
/// [effectiveLibrarySortProvider]. Greift bei jeder Änderung auf die unveränderte
/// Quellliste zu und blendet lokal weggewischte Einträge bis zum Stream-Abgleich
/// sofort aus.

final class FilteredLibraryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibraryEntry>>,
          AsyncValue<List<LibraryEntry>>,
          AsyncValue<List<LibraryEntry>>
        >
    with $Provider<AsyncValue<List<LibraryEntry>>> {
  /// Abgeleitete Trefferliste aus [libraryProvider], [libraryFilterProvider] und
  /// [effectiveLibrarySortProvider]. Greift bei jeder Änderung auf die unveränderte
  /// Quellliste zu und blendet lokal weggewischte Einträge bis zum Stream-Abgleich
  /// sofort aus.
  FilteredLibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredLibraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredLibraryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<LibraryEntry>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<LibraryEntry>> create(Ref ref) {
    return filteredLibrary(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<LibraryEntry>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<LibraryEntry>>>(
        value,
      ),
    );
  }
}

String _$filteredLibraryHash() => r'6a2674bdb4fea18889230222cad182ac9c9f202b';
