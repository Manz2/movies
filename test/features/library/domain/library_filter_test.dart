import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/sort_option.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/library/domain/library_filter.dart';

LibraryEntry _entry({
  MediaType type = MediaType.movie,
  int id = 1,
  String title = 'Title',
  double privateRating = 0,
  DateTime? addedAt,
  String? posterPath,
  int? year,
  int? runtimeMinutes,
  List<int> genreIds = const [],
  String? fsk,
  double voteAverage = 0,
  DateTime? tmdbFetchedAt,
}) {
  final added = addedAt ?? DateTime.utc(2025, 1, 1);
  return LibraryEntry(
    ref: MediaRef(type: type, tmdbId: id),
    privateRating: privateRating,
    addedAt: added,
    updatedAt: added,
    summary: TitleSummary(
      title: title,
      posterPath: posterPath,
      year: year,
      runtimeMinutes: runtimeMinutes,
      genreIds: genreIds,
      fsk: fsk,
      voteAverage: voteAverage,
      tmdbFetchedAt: tmdbFetchedAt,
    ),
  );
}

void main() {
  final batman = _entry(
    id: 268,
    title: 'Batman',
    privateRating: 4.5,
    addedAt: DateTime.utc(2025, 1, 10),
    posterPath: '/bat.jpg',
    year: 1989,
    runtimeMinutes: 126,
    genreIds: const [14, 28],
    fsk: '12',
    voteAverage: 7.2,
    tmdbFetchedAt: DateTime.utc(2025, 2, 1),
  );
  final darkKnight = _entry(
    id: 155,
    title: 'The Dark Knight',
    privateRating: 5.0,
    addedAt: DateTime.utc(2025, 1, 20),
    posterPath: '/tdk.jpg',
    year: 2008,
    runtimeMinutes: 152,
    genreIds: const [28, 80, 18],
    fsk: '16',
    voteAverage: 8.5,
    tmdbFetchedAt: DateTime.utc(2025, 2, 1),
  );
  final migratedSeries = _entry(
    type: MediaType.tv,
    id: 1399,
    title: 'Game of Thrones',
    privateRating: 4.0,
    addedAt: DateTime.utc(2025, 1, 5),
    genreIds: const [18, 10765],
    voteAverage: 8.4,
    // Migrated entry with missing optional fields: year, runtimeMinutes, fsk,
    // posterPath and tmdbFetchedAt are all null.
  );
  final shortComedy = _entry(
    id: 42,
    title: 'amelie',
    privateRating: 3.0,
    addedAt: DateTime.utc(2025, 1, 15),
    year: 2001,
    runtimeMinutes: 85,
    genreIds: const [35, 10749],
    fsk: '6',
    voteAverage: 7.9,
  );
  final all = List<LibraryEntry>.unmodifiable([
    batman,
    darkKnight,
    migratedSeries,
    shortComedy,
  ]);

  group('search and non-cumulative filtering', () {
    test('searches case-insensitively and never mutates source list', () {
      final first = applyLibraryFilter(
        all,
        const LibraryFilter(searchQuery: '  BAT '),
      );
      expect(first.map((e) => e.ref), [batman.ref]);

      // Subsequent query operates on the full, unmodified source list.
      final second = applyLibraryFilter(
        all,
        const LibraryFilter(searchQuery: 'knight'),
      );
      expect(second.map((e) => e.ref), [darkKnight.ref]);
      expect(all.length, 4);
    });

    test('changing filters is not cumulative', () {
      final moviesOnly = applyLibraryFilter(
        all,
        const LibraryFilter(mediaType: MediaType.movie),
      );
      expect(moviesOnly.length, 3);

      final tvOnly = applyLibraryFilter(
        all,
        const LibraryFilter(mediaType: MediaType.tv),
      );
      expect(tvOnly.map((e) => e.ref), [migratedSeries.ref]);

      final unfiltered = applyLibraryFilter(all, const LibraryFilter());
      expect(unfiltered.length, 4);
    });

    test('search preserves active sorting', () {
      final result = applyLibraryFilter(
        all,
        const LibraryFilter(
          searchQuery: 'a',
          sortBy: SortOption.title,
          ascending: true,
        ),
      );
      expect(result.map((e) => e.summary.title), [
        'amelie',
        'Batman',
        'Game of Thrones',
        'The Dark Knight',
      ]);
    });
  });

  group('domain filters and missing migrated fields', () {
    test(
      'keeps migrated entries with missing fields when filters are inactive',
      () {
        final result = applyLibraryFilter(all, const LibraryFilter());
        expect(result, contains(migratedSeries));
      },
    );

    test('filters by FSK (OR semantics) and excludes entries without FSK', () {
      final result = applyLibraryFilter(
        all,
        const LibraryFilter(fskRatings: {'6', '12'}),
      );
      expect(
        result.map((e) => e.ref),
        unorderedEquals([batman.ref, shortComedy.ref]),
      );
    });

    test('filters by runtime bounds and excludes entries without runtime', () {
      final bounded = applyLibraryFilter(
        all,
        const LibraryFilter(minRuntimeMinutes: 90, maxRuntimeMinutes: 140),
      );
      expect(bounded.map((e) => e.ref), [batman.ref]);

      final lowerOnly = applyLibraryFilter(
        all,
        const LibraryFilter(minRuntimeMinutes: 130),
      );
      expect(lowerOnly.map((e) => e.ref), [darkKnight.ref]);

      final upperOnly = applyLibraryFilter(
        all,
        const LibraryFilter(maxRuntimeMinutes: 90),
      );
      expect(upperOnly.map((e) => e.ref), [shortComedy.ref]);
    });

    test('filters by minimum private rating', () {
      final result = applyLibraryFilter(
        all,
        const LibraryFilter(minPrivateRating: 4.5),
      );
      expect(
        result.map((e) => e.ref),
        unorderedEquals([batman.ref, darkKnight.ref]),
      );
    });

    test('filters by genres with AND semantics', () {
      final actionOnly = applyLibraryFilter(
        all,
        const LibraryFilter(genreIds: {28}),
      );
      expect(
        actionOnly.map((e) => e.ref),
        unorderedEquals([batman.ref, darkKnight.ref]),
      );

      final actionAndDrama = applyLibraryFilter(
        all,
        const LibraryFilter(genreIds: {28, 18}),
      );
      expect(actionAndDrama.map((e) => e.ref), [darkKnight.ref]);
    });

    test(
      'filters by release periods (OR) and excludes entries without year',
      () {
        final nineties = applyLibraryFilter(
          all,
          const LibraryFilter(releasePeriods: {ReleasePeriod.before2000}),
        );
        expect(nineties.map((e) => e.ref), [batman.ref]);

        final combined = applyLibraryFilter(
          all,
          const LibraryFilter(
            releasePeriods: {ReleasePeriod.before2000, ReleasePeriod.from2000},
          ),
        );
        expect(combined, isNot(contains(migratedSeries)));
        expect(
          combined.map((e) => e.summary.year),
          everyElement(lessThan(2010)),
        );
      },
    );

    test('release periods and runtime presets have inclusive bounds', () {
      expect(ReleasePeriod.before2000.contains(1999), isTrue);
      expect(ReleasePeriod.before2000.contains(2000), isFalse);
      expect(ReleasePeriod.from2000.contains(2009), isTrue);
      expect(ReleasePeriod.from2010.contains(2010), isTrue);
      expect(ReleasePeriod.from2020.contains(2020), isTrue);
      for (final preset in RuntimePreset.values) {
        final filter = LibraryFilter(
          minRuntimeMinutes: preset.minMinutes,
          maxRuntimeMinutes: preset.maxMinutes,
        );
        expect(filter.runtimePreset, preset);
        expect(filter.activeFilterCount, 1);
      }
      expect(const LibraryFilter().runtimePreset, isNull);
      // Die Bereiche über 90 Minuten schließen lückenlos aneinander an.
      expect(RuntimePreset.long.minMinutes, 121);
      expect(RuntimePreset.long.maxMinutes, 150);
      expect(RuntimePreset.veryLong.minMinutes, 151);
    });
  });

  group('sorting', () {
    test('uses default sort and direction when filter has no override', () {
      final result = applyLibraryFilter(
        all,
        const LibraryFilter(),
        defaultSort: SortOption.privateRating,
        defaultAscending: false,
      );
      expect(result.map((e) => e.ref), [
        darkKnight.ref,
        batman.ref,
        migratedSeries.ref,
        shortComedy.ref,
      ]);
    });

    test('sorts by added ascending and descending', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.added, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        migratedSeries.ref,
        batman.ref,
        shortComedy.ref,
        darkKnight.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.added, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        shortComedy.ref,
        batman.ref,
        migratedSeries.ref,
      ]);
    });

    test('sorts by title case-insensitively in both directions', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.title, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        shortComedy.ref,
        batman.ref,
        migratedSeries.ref,
        darkKnight.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.title, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        migratedSeries.ref,
        batman.ref,
        shortComedy.ref,
      ]);
    });

    test('sorts by runtime with missing runtimes always last', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.runtime, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        shortComedy.ref,
        batman.ref,
        darkKnight.ref,
        migratedSeries.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.runtime, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        batman.ref,
        shortComedy.ref,
        migratedSeries.ref,
      ]);
    });

    test('sorts by voteAverage in both directions', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.voteAverage, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        batman.ref,
        shortComedy.ref,
        migratedSeries.ref,
        darkKnight.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.voteAverage, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        migratedSeries.ref,
        shortComedy.ref,
        batman.ref,
      ]);
    });

    test('sorts by privateRating in both directions', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.privateRating, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        shortComedy.ref,
        migratedSeries.ref,
        batman.ref,
        darkKnight.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.privateRating, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        batman.ref,
        migratedSeries.ref,
        shortComedy.ref,
      ]);
    });

    test('sorts by year with missing years always last', () {
      final asc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.year, ascending: true),
      );
      expect(asc.map((e) => e.ref), [
        batman.ref,
        shortComedy.ref,
        darkKnight.ref,
        migratedSeries.ref,
      ]);

      final desc = applyLibraryFilter(
        all,
        const LibraryFilter(sortBy: SortOption.year, ascending: false),
      );
      expect(desc.map((e) => e.ref), [
        darkKnight.ref,
        shortComedy.ref,
        batman.ref,
        migratedSeries.ref,
      ]);
    });

    test('preserves source order stably on ties even for large lists', () {
      final tied = [
        for (var i = 1; i <= 50; i++)
          _entry(
            id: i,
            title: 'Same Title',
            privateRating: 4.0,
            voteAverage: 7.5,
            year: i.isEven ? 2020 : null,
            runtimeMinutes: i.isEven ? 100 : null,
          ),
      ];
      final expectedIds = [for (var i = 1; i <= 50; i++) i];
      final expectedNullableOrder = [
        for (var i = 2; i <= 50; i += 2) i,
        for (var i = 1; i <= 49; i += 2) i,
      ];

      for (final option in SortOption.values) {
        for (final ascending in [true, false]) {
          final sorted = applyLibraryFilter(
            tied,
            LibraryFilter(sortBy: option, ascending: ascending),
          );
          final actualIds = sorted.map((e) => e.ref.tmdbId).toList();
          if (option == SortOption.year || option == SortOption.runtime) {
            expect(
              actualIds,
              expectedNullableOrder,
              reason: '$option ascending=$ascending',
            );
          } else {
            expect(
              actualIds,
              expectedIds,
              reason: '$option ascending=$ascending',
            );
          }
        }
      }
    });
  });
}
