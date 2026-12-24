import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/title/domain/summary_reconciliation.dart';

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
  final now = DateTime.utc(2026, 12, 5, 12);
  final addedAt = DateTime.utc(2024, 1, 10);

  TitleSummary makeSummary({
    String title = 'Batman',
    String? posterPath = '/batman.jpg',
    int? year = 1989,
    int? runtimeMinutes = 126,
    List<int> genreIds = const [14, 28],
    String? fsk = '12',
    double voteAverage = 7.2,
    String? imdbId = 'tt0096895',
    DateTime? tmdbFetchedAt,
  }) => TitleSummary(
    title: title,
    posterPath: posterPath,
    year: year,
    runtimeMinutes: runtimeMinutes,
    genreIds: genreIds,
    fsk: fsk,
    voteAverage: voteAverage,
    imdbId: imdbId,
    tmdbFetchedAt: tmdbFetchedAt,
  );

  LibraryEntry makeEntry(TitleSummary summary) => LibraryEntry(
    ref: media,
    privateRating: 4.5,
    addedAt: addedAt,
    updatedAt: addedAt,
    summary: summary,
  );

  group('isSummaryStale', () {
    test('is true when tmdbFetchedAt is null', () {
      expect(isSummaryStale(makeSummary(), now), isTrue);
    });

    test('is false when younger than 150 days', () {
      final fetched = now.subtract(const Duration(days: 149));
      expect(isSummaryStale(makeSummary(tmdbFetchedAt: fetched), now), isFalse);
    });

    test('is true when 150 days or older', () {
      final fetched = now.subtract(const Duration(days: 150));
      expect(isSummaryStale(makeSummary(tmdbFetchedAt: fetched), now), isTrue);
    });
  });

  group('reconcileLibraryEntrySummary', () {
    test(
      'returns null when content is unchanged and tmdbFetchedAt is fresh',
      () {
        final stored = makeEntry(
          makeSummary(tmdbFetchedAt: now.subtract(const Duration(days: 5))),
        );
        final fresh = makeSummary(tmdbFetchedAt: now);

        expect(
          reconcileLibraryEntrySummary(
            stored: stored,
            freshSummary: fresh,
            now: now,
          ),
          isNull,
        );
      },
    );

    test('updates entry and preserves privateRating and addedAt when content differs', () {
      final stored = makeEntry(
        makeSummary(
          voteAverage: 7.2,
          tmdbFetchedAt: now.subtract(const Duration(days: 1)),
        ),
      );
      final fresh = makeSummary(voteAverage: 7.4, tmdbFetchedAt: now);

      final updated = reconcileLibraryEntrySummary(
        stored: stored,
        freshSummary: fresh,
        now: now,
      );

      expect(updated, isNotNull);
      expect(updated!.privateRating, 4.5);
      expect(updated.addedAt, addedAt);
      expect(updated.updatedAt, now);
      expect(updated.summary.voteAverage, 7.4);
      expect(updated.summary.tmdbFetchedAt, now);
    });

    test('updates entry when tmdbFetchedAt is missing even if content is identical', () {
      final stored = makeEntry(makeSummary());
      final fresh = makeSummary(tmdbFetchedAt: now);

      final updated = reconcileLibraryEntrySummary(
        stored: stored,
        freshSummary: fresh,
        now: now,
      );

      expect(updated, isNotNull);
      expect(updated!.privateRating, 4.5);
      expect(updated.addedAt, addedAt);
      expect(updated.summary.tmdbFetchedAt, now);
    });

    test('updates entry when tmdbFetchedAt is stale (>= 150 days)', () {
      final stored = makeEntry(
        makeSummary(tmdbFetchedAt: now.subtract(const Duration(days: 160))),
      );
      final fresh = makeSummary();

      final updated = reconcileLibraryEntrySummary(
        stored: stored,
        freshSummary: fresh,
        now: now,
      );

      expect(updated, isNotNull);
      expect(updated!.privateRating, 4.5);
      expect(updated.addedAt, addedAt);
      expect(updated.summary.tmdbFetchedAt, now);
    });
  });
}
