import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/sort_option.dart';
import 'library_entry.dart';

part 'library_filter.freezed.dart';

/// Wählbare Laufzeitbereiche des Filters; die Grenzen sind inklusiv.
enum RuntimePreset {
  short(null, 90),
  medium(91, 120),
  long(121, 150),
  veryLong(151, null);

  const RuntimePreset(this.minMinutes, this.maxMinutes);

  final int? minMinutes;
  final int? maxMinutes;
}

/// Wählbare Erscheinungszeiträume (neueste zuerst); die Grenzen sind inklusiv.
enum ReleasePeriod {
  from2020(2020, null),
  from2010(2010, 2019),
  from2000(2000, 2009),
  before2000(null, 1999);

  const ReleasePeriod(this.firstYear, this.lastYear);

  final int? firstYear;
  final int? lastYear;

  bool contains(int year) =>
      (firstYear == null || year >= firstYear!) &&
      (lastYear == null || year <= lastYear!);
}

/// Lokaler Such-, Filter- und Sortierzustand der Bibliothek.
///
/// Ist [sortBy] oder [ascending] `null`, gilt die Standardsortierung des Geräts
/// (`DeviceSettings`).
@freezed
abstract class LibraryFilter with _$LibraryFilter {
  const factory LibraryFilter({
    @Default('') String searchQuery,
    MediaType? mediaType,
    @Default(<String>{}) Set<String> fskRatings,
    int? minRuntimeMinutes,
    int? maxRuntimeMinutes,
    @Default(0) double minPrivateRating,
    @Default(<int>{}) Set<int> genreIds,
    @Default(<ReleasePeriod>{}) Set<ReleasePeriod> releasePeriods,
    SortOption? sortBy,
    bool? ascending,
  }) = _LibraryFilter;

  const LibraryFilter._();

  /// Bekannte deutsche FSK-Freigaben für die Filterauswahl.
  static const fskValues = <String>['0', '6', '12', '16', '18'];

  /// Gewählter Laufzeitbereich, falls die Grenzen genau einem entsprechen.
  RuntimePreset? get runtimePreset => RuntimePreset.values
      .where(
        (preset) =>
            preset.minMinutes == minRuntimeMinutes &&
            preset.maxMinutes == maxRuntimeMinutes,
      )
      .firstOrNull;

  bool get hasActiveFilters =>
      mediaType != null ||
      fskRatings.isNotEmpty ||
      minRuntimeMinutes != null ||
      maxRuntimeMinutes != null ||
      minPrivateRating > 0 ||
      genreIds.isNotEmpty ||
      releasePeriods.isNotEmpty;

  bool get hasSearchQuery => searchQuery.trim().isNotEmpty;

  /// Dieselbe Suche und Sortierung, aber ohne die gewählten Filter.
  LibraryFilter withoutFilters() => LibraryFilter(
    searchQuery: searchQuery,
    sortBy: sortBy,
    ascending: ascending,
  );

  bool get hasActiveCriteria => hasActiveFilters || hasSearchQuery;

  int get activeFilterCount {
    var count = 0;
    if (mediaType != null) count++;
    if (fskRatings.isNotEmpty) count++;
    if (minRuntimeMinutes != null || maxRuntimeMinutes != null) count++;
    if (minPrivateRating > 0) count++;
    if (genreIds.isNotEmpty) count++;
    if (releasePeriods.isNotEmpty) count++;
    return count;
  }
}

/// Filtert, durchsucht und sortiert [source] ohne die Eingabeliste zu ändern.
///
/// Fehlende optionale Felder (`year`, `runtimeMinutes`, `fsk`) werden bei
/// inaktivem Filter beibehalten, bei aktivem Filter ausgeschlossen und beim
/// Sortieren unabhängig von der Richtung ans Ende gestellt. Bei Gleichstand
/// bleibt die ursprüngliche Reihenfolge aus [source] stabil erhalten.
List<LibraryEntry> applyLibraryFilter(
  List<LibraryEntry> source,
  LibraryFilter filter, {
  SortOption defaultSort = SortOption.added,
  bool defaultAscending = false,
}) {
  final query = filter.searchQuery.trim().toLowerCase();
  final sortOption = filter.sortBy ?? defaultSort;
  final ascending = filter.ascending ?? defaultAscending;

  final matching = <LibraryEntry>[
    for (final entry in source)
      if (_matches(entry, filter, query)) entry,
  ];
  if (matching.length <= 1) return List<LibraryEntry>.unmodifiable(matching);

  if (sortOption == SortOption.title) {
    final indexed =
        [
          for (var i = 0; i < matching.length; i++)
            (i, matching[i], matching[i].summary.title.toLowerCase()),
        ]..sort((a, b) {
          final diff = ascending ? a.$3.compareTo(b.$3) : b.$3.compareTo(a.$3);
          return diff != 0 ? diff : a.$1.compareTo(b.$1);
        });
    return List<LibraryEntry>.unmodifiable([
      for (final (_, entry, _) in indexed) entry,
    ]);
  }

  final indexed = matching.indexed.toList()
    ..sort((a, b) {
      final diff = _compareEntries(
        a.$2,
        b.$2,
        sortOption,
        ascending: ascending,
      );
      return diff != 0 ? diff : a.$1.compareTo(b.$1);
    });
  return List<LibraryEntry>.unmodifiable([
    for (final (_, entry) in indexed) entry,
  ]);
}

bool _matches(LibraryEntry entry, LibraryFilter filter, String query) {
  final summary = entry.summary;

  if (query.isNotEmpty && !summary.title.toLowerCase().contains(query)) {
    return false;
  }
  if (filter.mediaType != null && entry.ref.type != filter.mediaType) {
    return false;
  }
  if (filter.fskRatings.isNotEmpty) {
    final fsk = summary.fsk;
    if (fsk == null || !filter.fskRatings.contains(fsk)) return false;
  }
  if (filter.minRuntimeMinutes != null || filter.maxRuntimeMinutes != null) {
    final runtime = summary.runtimeMinutes;
    if (runtime == null) return false;
    if (filter.minRuntimeMinutes != null &&
        runtime < filter.minRuntimeMinutes!) {
      return false;
    }
    if (filter.maxRuntimeMinutes != null &&
        runtime > filter.maxRuntimeMinutes!) {
      return false;
    }
  }
  if (filter.minPrivateRating > 0 &&
      entry.privateRating < filter.minPrivateRating) {
    return false;
  }
  if (filter.genreIds.isNotEmpty &&
      !filter.genreIds.every(summary.genreIds.contains)) {
    return false;
  }
  if (filter.releasePeriods.isNotEmpty) {
    final year = summary.year;
    if (year == null) return false;
    if (!filter.releasePeriods.any((period) => period.contains(year))) {
      return false;
    }
  }
  return true;
}

int _compareEntries(
  LibraryEntry a,
  LibraryEntry b,
  SortOption option, {
  required bool ascending,
}) => switch (option) {
  SortOption.added =>
    ascending ? a.addedAt.compareTo(b.addedAt) : b.addedAt.compareTo(a.addedAt),
  SortOption.title =>
    ascending
        ? a.summary.title.toLowerCase().compareTo(b.summary.title.toLowerCase())
        : b.summary.title.toLowerCase().compareTo(
            a.summary.title.toLowerCase(),
          ),
  SortOption.runtime => _compareNullableInt(
    a.summary.runtimeMinutes,
    b.summary.runtimeMinutes,
    ascending: ascending,
  ),
  SortOption.voteAverage =>
    ascending
        ? a.summary.voteAverage.compareTo(b.summary.voteAverage)
        : b.summary.voteAverage.compareTo(a.summary.voteAverage),
  SortOption.privateRating =>
    ascending
        ? a.privateRating.compareTo(b.privateRating)
        : b.privateRating.compareTo(a.privateRating),
  SortOption.year => _compareNullableInt(
    a.summary.year,
    b.summary.year,
    ascending: ascending,
  ),
};

int _compareNullableInt(int? a, int? b, {required bool ascending}) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return ascending ? a.compareTo(b) : b.compareTo(a);
}
