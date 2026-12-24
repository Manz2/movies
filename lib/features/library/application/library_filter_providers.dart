import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/sort_option.dart';
import '../../../core/settings/device_settings.dart';
import '../../auth/application/auth_providers.dart';
import '../domain/library_entry.dart';
import '../domain/library_filter.dart';
import 'library_actions.dart';
import 'library_providers.dart';

part 'library_filter_providers.g.dart';

/// Filter-, Such- und Sortierzustand der Bibliothek.
///
/// Hängt von [currentUidProvider] ab, damit beim Abmelden oder Kontowechsel
/// kein Filter- oder Suchzustand in ein anderes Konto übernommen wird.
@riverpod
class LibraryFilterNotifier extends _$LibraryFilterNotifier {
  @override
  LibraryFilter build() {
    ref.watch(currentUidProvider);
    return const LibraryFilter();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void clearSearch() {
    if (state.searchQuery.isEmpty) return;
    state = state.copyWith(searchQuery: '');
  }

  void setMediaType(MediaType? mediaType) {
    state = state.copyWith(mediaType: mediaType);
  }

  void toggleFsk(String rating) {
    final next = {...state.fskRatings};
    if (!next.remove(rating)) next.add(rating);
    state = state.copyWith(fskRatings: next);
  }

  void setRuntimeRange({int? minMinutes, int? maxMinutes}) {
    state = state.copyWith(
      minRuntimeMinutes: minMinutes,
      maxRuntimeMinutes: maxMinutes,
    );
  }

  void setMinPrivateRating(double rating) {
    state = state.copyWith(minPrivateRating: rating);
  }

  void toggleGenre(int genreId) {
    final next = {...state.genreIds};
    if (!next.remove(genreId)) next.add(genreId);
    state = state.copyWith(genreIds: next);
  }

  void toggleReleasePeriod(ReleasePeriod period) {
    final next = {...state.releasePeriods};
    if (!next.remove(period)) next.add(period);
    state = state.copyWith(releasePeriods: next);
  }

  void setSortOption(SortOption sortOption) {
    state = state.copyWith(sortBy: sortOption);
  }

  void setAscending(bool ascending) {
    state = state.copyWith(ascending: ascending);
  }

  void applyFilter(LibraryFilter filter) {
    state = filter.copyWith(searchQuery: state.searchQuery);
  }

  void resetFilters() {
    state = LibraryFilter(searchQuery: state.searchQuery);
  }

  void resetAll() {
    state = const LibraryFilter();
  }
}

/// Wirksame Sortieroption und Richtung (Filter-Auswahl vor Geräte-Standard).
@riverpod
({SortOption sort, bool ascending}) effectiveLibrarySort(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  // Der Record vergleicht nach Wert: Andere Geräte-Einstellungen sortieren
  // nicht neu.
  final settings = ref.watch(deviceSettingsProvider);
  return (
    sort: filter.sortBy ?? settings.defaultSort,
    ascending: filter.ascending ?? settings.sortAscending,
  );
}

/// Gesamtzähler der Bibliothek bezogen auf die ungefilterte Quellliste
/// abzüglich lokal bereits weggewischter, noch nicht im Stream entfernter
/// Einträge.
@riverpod
int libraryTotalCount(Ref ref) {
  final entries = ref.watch(libraryProvider).value;
  if (entries == null) return 0;
  final pendingDeletions = ref
      .watch(libraryActionsProvider)
      .pendingDeletionRefs;
  if (pendingDeletions.isEmpty) return entries.length;
  var count = 0;
  for (final entry in entries) {
    if (!pendingDeletions.contains(entry.ref)) count++;
  }
  return count;
}

/// Abgeleitete Trefferliste aus [libraryProvider], [libraryFilterProvider] und
/// [effectiveLibrarySortProvider]. Greift bei jeder Änderung auf die unveränderte
/// Quellliste zu und blendet lokal weggewischte Einträge bis zum Stream-Abgleich
/// sofort aus.
///
/// Findet die Suche mit den gewählten Filtern nichts, aber ohne sie etwas, gelten
/// die Filter vorübergehend nicht ([libraryFiltersSuspendedProvider]). Der
/// gespeicherte Filter bleibt unverändert und gilt wieder, sobald die Suche
/// leer ist.
@riverpod
AsyncValue<List<LibraryEntry>> filteredLibrary(Ref ref) {
  final library = ref.watch(libraryProvider);
  final filter = ref.watch(libraryFilterProvider);
  final effectiveSort = ref.watch(effectiveLibrarySortProvider);
  final pendingDeletions = ref
      .watch(libraryActionsProvider)
      .pendingDeletionRefs;
  return library.whenData((entries) {
    final visible = pendingDeletions.isEmpty
        ? entries
        : [
            for (final entry in entries)
              if (!pendingDeletions.contains(entry.ref)) entry,
          ];
    List<LibraryEntry> apply(LibraryFilter value) => applyLibraryFilter(
      visible,
      value,
      defaultSort: effectiveSort.sort,
      defaultAscending: effectiveSort.ascending,
    );
    final result = apply(filter);
    if (result.isNotEmpty ||
        !filter.hasSearchQuery ||
        !filter.hasActiveFilters) {
      return result;
    }
    final relaxed = apply(filter.withoutFilters());
    return relaxed.isNotEmpty ? relaxed : result;
  });
}

/// Die Suche ist aktiv, hat mit den gewählten Filtern nichts gefunden und zeigt
/// deshalb Treffer ohne Filter.
@riverpod
bool libraryFiltersSuspended(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  if (!filter.hasSearchQuery || !filter.hasActiveFilters) return false;
  final shown = ref.watch(filteredLibraryProvider).value;
  if (shown == null || shown.isEmpty) return false;
  final library = ref.watch(libraryProvider).value;
  if (library == null) return false;
  // Gibt es mit den Filtern Treffer, wird nichts ausgesetzt.
  return !library.any(
    (entry) => applyLibraryFilter([entry], filter).isNotEmpty,
  );
}
