import 'package:clock/clock.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/title/application/stale_summary_refresher.dart';
import 'package:movies/features/title/domain/summary_reconciliation.dart';

class _Tmdb extends Mock implements TmdbClient {}

class _Library extends Mock implements LibraryRepository {}

final _now = DateTime.utc(2026, 12, 5);

LibraryEntry _entry(int id, {int? ageInDays}) => LibraryEntry(
  ref: MediaRef(type: MediaType.movie, tmdbId: id),
  privateRating: 3,
  addedAt: DateTime.utc(2025),
  updatedAt: DateTime.utc(2025),
  summary: TitleSummary(
    title: 'Titel $id',
    tmdbFetchedAt: ageInDays == null
        ? null
        : _now.subtract(Duration(days: ageInDays)),
  ),
);

TitleDetails _details(MediaRef media) => TitleDetails(
  ref: media,
  summary: TitleSummary(title: 'Neu', tmdbFetchedAt: _now),
);

void main() {
  setUpAll(() {
    registerFallbackValue(const MediaRef(type: MediaType.movie, tmdbId: 1));
    registerFallbackValue(const TitleSummary(title: ''));
  });

  late _Tmdb tmdb;
  late _Library repository;

  setUp(() {
    tmdb = _Tmdb();
    repository = _Library();
    when(() => repository.updateSummary(any(), any())).thenAnswer((_) async {});
  });

  Future<void> run(List<LibraryEntry> entries) async {
    final container = ProviderContainer(
      overrides: [
        currentUidProvider.overrideWithValue('a'),
        libraryRepositoryProvider.overrideWithValue(repository),
        libraryProvider.overrideWithValue(AsyncData(entries)),
        tmdbClientProvider.overrideWith((ref) async => tmdb),
        clockProvider.overrideWithValue(Clock.fixed(_now)),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      staleSummaryRefresherProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await container.read(staleSummaryRefresherProvider.future);
  }

  test('selects missing fetch times first, then the oldest, at most 20', () {
    final entries = [
      _entry(1, ageInDays: 149),
      _entry(2, ageInDays: 150),
      _entry(3, ageInDays: 400),
      _entry(4),
    ];
    expect(selectStaleEntries(entries, _now).map((e) => e.ref.tmdbId), [
      4,
      3,
      2,
    ]);
    expect(
      selectStaleEntries([for (var i = 1; i <= 30; i++) _entry(i)], _now),
      hasLength(staleRefreshLimit),
    );
  });

  test(
    'refreshes at most 20 stale entries with 4 requests in flight',
    () async {
      var active = 0;
      var maxActive = 0;
      when(() => tmdb.fetchTitleDetails(any())).thenAnswer((call) async {
        maxActive = ++active > maxActive ? active : maxActive;
        await Future<void>.delayed(const Duration(milliseconds: 1));
        active--;
        return _details(call.positionalArguments.single as MediaRef);
      });

      await run([
        for (var i = 1; i <= 25; i++) _entry(i),
        _entry(99, ageInDays: 10),
      ]);

      verify(() => tmdb.fetchTitleDetails(any())).called(20);
      verify(() => repository.updateSummary(any(), any())).called(20);
      verifyNever(() => tmdb.fetchTitleDetails(_entry(99).ref));
      expect(maxActive, staleRefreshConcurrency);
    },
  );

  test('writes only the summary and skips a failing title', () async {
    when(() => tmdb.fetchTitleDetails(_entry(1).ref))
        .thenAnswer((_) => Future.error(const Failure.tmdb(404)));
    when(() => tmdb.fetchTitleDetails(_entry(2).ref))
        .thenAnswer((_) async => _details(_entry(2).ref));

    await run([_entry(1), _entry(2)]);

    verify(
      () => repository.updateSummary(
        _entry(2).ref,
        TitleSummary(title: 'Neu', tmdbFetchedAt: _now),
      ),
    ).called(1);
    verifyNever(() => repository.updateSummary(_entry(1).ref, any()));
    verifyNever(() => repository.put(_entry(2)));
  });

  test(
    'keeps rating and addedAt in Firestore and ignores later changes',
    () async {
      final firestore = FakeFirebaseFirestore();
      final stored = LibraryRepository(firestore, 'a');
      await stored.put(_entry(1));
      when(() => tmdb.fetchTitleDetails(_entry(1).ref))
          .thenAnswer((_) async => _details(_entry(1).ref));

      final container = ProviderContainer(
        overrides: [
          currentUidProvider.overrideWithValue('a'),
          firestoreProvider.overrideWithValue(firestore),
          tmdbClientProvider.overrideWith((ref) async => tmdb),
          clockProvider.overrideWithValue(Clock.fixed(_now)),
        ],
      );
      addTearDown(container.dispose);
      container.listen(staleSummaryRefresherProvider, (_, _) {});
      await container.read(staleSummaryRefresherProvider.future);
      await stored.put(_entry(2));
      await pumpEventQueue();

      final refreshed = await stored.watchEntry(_entry(1).ref).first;
      expect(refreshed!.summary.title, 'Neu');
      expect(refreshed.summary.tmdbFetchedAt!.isAtSameMomentAs(_now), isTrue);
      expect(refreshed.privateRating, 3);
      expect(refreshed.addedAt.isAtSameMomentAs(DateTime.utc(2025)), isTrue);
      verifyNever(() => tmdb.fetchTitleDetails(_entry(2).ref));
    },
  );

  test('stops starting requests once the network is gone', () async {
    when(() => tmdb.fetchTitleDetails(any()))
        .thenAnswer((_) => Future.error(const Failure.network()));

    await run([for (var i = 1; i <= 20; i++) _entry(i)]);

    verify(() => tmdb.fetchTitleDetails(any())).called(staleRefreshConcurrency);
    verifyNever(() => repository.updateSummary(any(), any()));
  });
}
