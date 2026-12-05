import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../auth/application/auth_providers.dart';
import '../../settings/application/user_settings_providers.dart';
import '../../settings/domain/user_settings.dart';
import '../domain/library_entry.dart';
import '../domain/library_filter.dart';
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

  void setYearRange({int? minYear, int? maxYear}) {
    state = state.copyWith(minYear: minYear, maxYear: maxYear);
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

/// Wirksame Sortieroption und Richtung (Filter-Auswahl vor UserSettings).
@riverpod
({SortOption sort, bool ascending}) effectiveLibrarySort(Ref ref) {
  final filter = ref.watch(libraryFilterProvider);
  final settings = ref.watch(userSettingsProvider).value ?? const UserSettings();
  return (
    sort: filter.sortBy ?? settings.defaultSort,
    ascending: filter.ascending ?? settings.ascending,
  );
}

/// Gesamtzähler der Bibliothek bezogen auf die ungefilterte Quellliste.
@riverpod
int libraryTotalCount(Ref ref) => ref.watch(libraryProvider).value?.length ?? 0;

/// Abgeleitete Trefferliste aus [libraryProvider], [libraryFilterProvider] und
/// [userSettingsProvider]. Greift bei jeder Änderung auf die unveränderte
/// Quellliste zu.
@riverpod
AsyncValue<List<LibraryEntry>> filteredLibrary(Ref ref) {
  final library = ref.watch(libraryProvider);
  final filter = ref.watch(libraryFilterProvider);
  final effectiveSort = ref.watch(effectiveLibrarySortProvider);
  return library.whenData(
    (entries) => applyLibraryFilter(
      entries,
      filter,
      defaultSort: effectiveSort.sort,
      defaultAscending: effectiveSort.ascending,
    ),
  );
}
