import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/ai_search/application/ai_search_providers.dart';
import 'package:movies/features/ai_search/data/firebase_ai_search_repository.dart';
import 'package:movies/features/ai_search/domain/ai_search_repository.dart';
import 'package:movies/features/ai_search/domain/ai_search_result.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/discover/application/discover_providers.dart';

class _MockTmdb extends Mock implements TmdbClient {}

class _Uid extends Notifier<String?> {
  @override
  String? build() => 'uid-1';

  // ignore: use_setters_to_change_properties
  void set(String? value) => state = value;
}

class _MockRepo extends Mock implements AiSearchRepository {}

DiscoverTitle _title(int id, String name, int year, [MediaType? type]) =>
    DiscoverTitle(
      ref: MediaRef(type: type ?? MediaType.movie, tmdbId: id),
      summary: TitleSummary(title: name, year: year),
    );

void main() {
  late _MockTmdb tmdb;
  late _MockRepo repo;
  final uid = NotifierProvider<_Uid, String?>(_Uid.new);

  setUp(() {
    tmdb = _MockTmdb();
    repo = _MockRepo();
    when(() => tmdb.searchMulti(any())).thenAnswer((_) async => const []);
    when(() => repo.search(any())).thenAnswer(
      (_) async => const AiSearchResult(
        interpretation: [
          AiInterpretation(
            kind: AiInterpretationKind.occasion,
            label: 'Weihnachten',
          ),
        ],
        suggestions: [
          AiSuggestion(
            title: 'Polarexpress',
            year: 2004,
            type: MediaType.movie,
            reason: 'a',
          ),
          AiSuggestion(title: 'Unbekannt', type: MediaType.movie),
          AiSuggestion(
            title: 'Polarexpress',
            year: 2004,
            type: MediaType.movie,
            reason: 'doppelt',
          ),
          AiSuggestion(title: 'Elf', year: 2003, type: MediaType.movie),
        ],
      ),
    );
    when(() => tmdb.searchMulti('Polarexpress')).thenAnswer(
      (_) async => [
        _title(1, 'Polarexpress Remake', 2030),
        _title(2, 'Der Polarexpress', 2004),
        _title(3, 'Polarexpress', 2004, MediaType.tv),
      ],
    );
    when(() => tmdb.searchMulti('Elf'))
        .thenAnswer((_) async => [_title(4, 'Buddy', 2003)]);
  });

  ProviderContainer make() {
    final container = ProviderContainer(
      overrides: [
        tmdbClientProvider.overrideWith((_) async => tmdb),
        aiSearchRepositoryProvider.overrideWithValue(repo),
        currentUidProvider.overrideWith((ref) => ref.watch(uid)),
        discoverTimerFactoryProvider.overrideWithValue(
          (_, callback) => Timer.periodic(Duration.zero, (t) {
            t.cancel();
            callback();
          }),
        ),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'löst Vorschläge in KI-Reihenfolge auf, ohne Duplikate und Unbekanntes',
    () async {
      final container = make();
      final outcome = await container.read(
        aiSearchProvider('weihnachtsfilm').future,
      );

      expect(outcome!.hits.map((h) => h.title.ref.tmdbId), [2, 4]);
      expect(outcome.hits.first.reason, 'a');
      expect(outcome.interpretation.single.label, 'Weihnachten');
    },
  );

  test(
    'fragt die KI erst nach der Tipppause und nur für den letzten Begriff',
    () async {
      final timers = <_FakeTimer>[];
      final container = ProviderContainer(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => tmdb),
          aiSearchRepositoryProvider.overrideWithValue(repo),
          currentUidProvider.overrideWith((ref) => ref.watch(uid)),
          discoverTimerFactoryProvider.overrideWithValue((duration, callback) {
            final timer = _FakeTimer(duration, callback);
            timers.add(timer);
            return timer;
          }),
        ],
      );
      addTearDown(container.dispose);

      // Erster Begriff wird abgelöst, bevor die Pause vorbei ist.
      final first = container.listen(aiSearchProvider('weihnach'), (_, _) {});
      await Future<void>.delayed(Duration.zero);
      expect(timers.single.duration, aiSearchPause);
      first.close();
      await Future<void>.delayed(Duration.zero);
      expect(timers.single.cancelled, isTrue);

      final second = container.listen(
        aiSearchProvider('weihnachtsfilm'),
        (_, _) {},
      );
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => repo.search(any()));
      timers.last.fire();
      await container.read(aiSearchProvider('weihnachtsfilm').future);
      second.close();

      verify(() => repo.search('weihnachtsfilm')).called(1);
      verifyNever(() => repo.search('weihnach'));
    },
  );

  test('löst genannte Personen über TMDB auf, Namensgleiche zuerst', () async {
    when(() => repo.search(any())).thenAnswer(
      (_) async => const AiSearchResult(
        suggestions: [
          AiSuggestion(title: 'Elf', year: 2003, type: MediaType.movie),
        ],
        people: [
          AiPersonSuggestion(name: 'Tom Hanks'),
          AiPersonSuggestion(name: 'tom hanks'),
          AiPersonSuggestion(name: 'Unbekannt'),
        ],
      ),
    );
    when(() => tmdb.searchMulti('Tom Hanks')).thenAnswer(
      (_) async => [
        _title(9, 'Tom Hanks Film', 2001),
        const DiscoverPerson(personId: 7, name: 'Tom Hanks Jr.'),
        const DiscoverPerson(personId: 31, name: 'Tom Hanks'),
      ],
    );
    when(() => tmdb.searchMulti('tom hanks')).thenAnswer(
      (_) async => [const DiscoverPerson(personId: 31, name: 'Tom Hanks')],
    );
    final container = make();

    final outcome = await container.read(aiSearchProvider('tom hanx').future);

    expect(outcome!.people.map((p) => p.personId), [31]);
    expect(outcome.hits.map((h) => h.title.ref.tmdbId), [4]);
  });

  test('nur Personen ohne Titel genügen als Ergebnis', () async {
    when(() => repo.search(any())).thenAnswer(
      (_) async =>
          const AiSearchResult(people: [AiPersonSuggestion(name: 'Meg Ryan')]),
    );
    when(() => tmdb.searchMulti('Meg Ryan')).thenAnswer(
      (_) async => [const DiscoverPerson(personId: 5, name: 'Meg Ryan')],
    );
    final container = make();

    final outcome = await container.read(aiSearchProvider('meg rayn').future);

    expect(outcome!.hits, isEmpty);
    expect(outcome.people.single.name, 'Meg Ryan');
  });

  test('läuft nicht bei weniger als 3 Zeichen', () async {
    final container = make();
    expect(await container.read(aiSearchProvider('ab').future), isNull);
    verifyNever(() => repo.search(any()));
  });

  test(
    'läuft nicht, wenn die Titelsuche Treffer oder Personen liefert',
    () async {
      final container = make();
      when(() => tmdb.searchMulti('batman'))
          .thenAnswer((_) async => [_title(268, 'Batman', 1989)]);
      when(() => tmdb.searchMulti('hanks')).thenAnswer(
        (_) async => const [
          DiscoverResult.person(personId: 31, name: 'Tom Hanks'),
        ],
      );
      expect(await container.read(aiSearchProvider('batman').future), isNull);
      expect(await container.read(aiSearchProvider('hanks').future), isNull);
      verifyNever(() => repo.search(any()));
    },
  );

  test(
    '„Nur nach Titel suchen“ schaltet ab, Leeren der Suche setzt zurück',
    () async {
      final container = make();
      final sub = container.listen(aiTitleOnlyProvider, (_, _) {});
      addTearDown(sub.close);
      container.listen(discoverQueryProvider, (_, _) {});

      container.read(aiTitleOnlyProvider.notifier).enable();
      expect(
        await container.read(aiSearchProvider('weihnachtsfilm').future),
        isNull,
      );
      verifyNever(() => repo.search(any()));

      container.read(discoverQueryProvider.notifier).clear();
      expect(container.read(aiTitleOnlyProvider), isTrue);
      container.read(discoverQueryProvider.notifier).setQuery('abc');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(discoverQueryProvider), 'abc');
      container.read(discoverQueryProvider.notifier).setQuery('');
      expect(container.read(aiTitleOnlyProvider), isFalse);
    },
  );

  test('hält das Ergebnis je Begriff, ruft nur einmal auf', () async {
    final container = make();
    final sub = container.listen(aiSearchProvider('weihnachtsfilm'), (_, _) {});
    addTearDown(sub.close);
    await container.read(aiSearchProvider('weihnachtsfilm').future);
    sub.close();
    await container.read(aiSearchProvider('weihnachtsfilm').future);
    verify(() => repo.search('weihnachtsfilm')).called(1);
  });

  test('UID-Wechsel baut neu auf, ohne Nutzer kein Aufruf', () async {
    final container = make();
    final sub = container.listen(aiSearchProvider('weihnachtsfilm'), (_, _) {});
    addTearDown(sub.close);
    await container.read(aiSearchProvider('weihnachtsfilm').future);

    container.read(uid.notifier).set('uid-2');
    await container.read(aiSearchProvider('weihnachtsfilm').future);
    verify(() => repo.search('weihnachtsfilm')).called(2);

    container.read(uid.notifier).set(null);
    expect(
      await container.read(aiSearchProvider('weihnachtsfilm').future),
      isNull,
    );
    verifyNoMoreInteractions(repo);
  });

  test('Repository-Fehler erreicht den Provider als Failure', () async {
    final container = make();
    when(() => repo.search(any()))
        .thenThrow(const Failure.ai(AiFailureReason.quotaExceeded));
    await expectLater(
      container.read(aiSearchProvider('weihnachtsfilm').future),
      throwsA(const Failure.ai(AiFailureReason.quotaExceeded)),
    );
  });

  test('scheitern alle TMDB-Anfragen, kommt der Fehler an', () async {
    final container = make();
    when(() => tmdb.searchMulti('Polarexpress'))
        .thenThrow(const Failure.network());
    when(() => tmdb.searchMulti('Unbekannt'))
        .thenThrow(const Failure.network());
    when(() => tmdb.searchMulti('Elf')).thenThrow(const Failure.network());
    await expectLater(
      container.read(aiSearchProvider('weihnachtsfilm').future),
      throwsA(isA<NetworkFailure>()),
    );
  });
}

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;
  bool cancelled = false;

  void fire() {
    if (!cancelled) _callback();
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}
