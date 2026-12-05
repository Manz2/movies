import 'package:clock/clock.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';

import '../../../helpers/offline_firestore.dart';

void main() {
  const film = MediaRef(type: MediaType.movie, tmdbId: 268);
  final added = DateTime.utc(2024);
  final now = DateTime.utc(2026);

  test(
    'reads migrated Firestore data and a pending server timestamp',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = LibraryRepository(firestore, 'a');
      await firestore.doc('users/a/library/movie_268').set({
        'type': 'movie',
        'tmdbId': 268,
        'privateRating': 4,
        'addedAt': Timestamp.fromDate(added),
        'updatedAt': null,
        'summary': {
          'title': 'Batman',
          'genreIds': [14, 28],
          'voteAverage': 7,
        },
      });

      final entry = (await repository.watchAll().first).single;
      expect(entry.ref, film);
      expect(entry.privateRating, 4.0);
      expect(entry.updatedAt, added.toLocal());
      expect(
        entry.summary,
        const TitleSummary(title: 'Batman', genreIds: [14, 28], voteAverage: 7),
      );
    },
  );

  test(
    'writes schema, patches rating and summary, deletes and restores',
    () async {
      final firestore = FakeFirebaseFirestore(clock: Clock.fixed(now));
      final repository = LibraryRepository(firestore, 'a');
      final entry = LibraryEntry(
        ref: film,
        privateRating: 3.5,
        addedAt: added,
        updatedAt: added,
        summary: TitleSummary(
          title: 'Batman',
          posterPath: '/bat.jpg',
          year: 1989,
          runtimeMinutes: 126,
          genreIds: const [14, 28],
          fsk: '12',
          voteAverage: 7.2,
          imdbId: 'tt0096895',
          tmdbFetchedAt: added,
        ),
      );
      final raw = firestore.doc('users/a/library/movie_268');

      await repository.put(entry);
      expect((await raw.get()).data(), {
        'type': 'movie',
        'tmdbId': 268,
        'privateRating': 3.5,
        'addedAt': Timestamp.fromDate(added),
        'updatedAt': Timestamp.fromDate(now),
        'summary': {
          'title': 'Batman',
          'posterPath': '/bat.jpg',
          'year': 1989,
          'runtimeMinutes': 126,
          'genreIds': [14, 28],
          'fsk': '12',
          'voteAverage': 7.2,
          'imdbId': 'tt0096895',
          'tmdbFetchedAt': Timestamp.fromDate(added),
        },
      });
      await repository.rate(film, 5);
      await repository.updateSummary(
        film,
        const TitleSummary(title: 'New title'),
      );
      final updated = (await repository.watchEntry(film).first)!;
      expect(updated.privateRating, 5);
      expect(updated.summary.title, 'New title');
      expect(updated.addedAt, added.toLocal());
      await repository.delete(film);
      expect(await repository.watchEntry(film).first, isNull);
      await repository.put(updated);
      expect(await repository.watchAll().first, [updated]);
    },
  );

  test('maps command and snapshot errors to Failure', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = LibraryRepository(firestore, 'a');
    await expectLater(
      repository.rate(film, 5),
      throwsA(isA<NotFoundFailure>()),
    );
    await firestore.doc('users/a/library/movie_268').set({'type': 'movie'});
    await expectLater(
      repository.watchAll().first,
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  test(
    'delete and undo put work offline without transactions and preserve schema for migrated entries',
    () async {
      final firestore = OfflineFirestore();
      final repository = LibraryRepository(firestore, 'a');
      final migrated = LibraryEntry(
        ref: film,
        privateRating: 4.5,
        addedAt: added,
        updatedAt: added,
        summary: const TitleSummary(
          title: 'Batman',
          genreIds: [14, 28],
          voteAverage: 7.2,
          // Migrated optional fields missing (null).
        ),
      );

      await repository.put(migrated);
      await repository.delete(film);
      expect(await repository.watchEntry(film).first, isNull);

      await repository.put(migrated);
      final raw = (await firestore.doc('users/a/library/movie_268').get())
          .data()!;
      expect(raw['type'], 'movie');
      expect(raw['tmdbId'], 268);
      expect(raw['privateRating'], 4.5);
      expect(raw['addedAt'], Timestamp.fromDate(added));
      expect(raw['updatedAt'], isA<Timestamp>());
      expect(raw['summary'], {
        'title': 'Batman',
        'genreIds': [14, 28],
        'voteAverage': 7.2,
      });
    },
  );
}
