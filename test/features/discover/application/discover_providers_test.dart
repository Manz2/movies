import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/discover/application/discover_providers.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

class _FakeTimer implements Timer {
  _FakeTimer(this.duration, this._callback);

  final Duration duration;
  final void Function() _callback;
  var _active = true;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  @override
  void cancel() {
    _active = false;
  }

  void fire() {
    if (!_active) return;
    _active = false;
    _callback();
  }
}

const _batman = DiscoverResult.title(
  ref: MediaRef(type: MediaType.movie, tmdbId: 268),
  summary: TitleSummary(title: 'Batman', year: 1989),
);

const _got = DiscoverResult.title(
  ref: MediaRef(type: MediaType.tv, tmdbId: 1399),
  summary: TitleSummary(title: 'Game of Thrones', year: 2011),
);

void main() {
  group('DiscoverQuery (300 ms Debounce)', () {
    test('wartet 300 ms, bricht vorherigen Timer bei schnellem Tippen ab und leert sofort', () {
      final timers = <_FakeTimer>[];
      final container = ProviderContainer(
        overrides: [
          discoverTimerFactoryProvider.overrideWithValue((duration, callback) {
            final timer = _FakeTimer(duration, callback);
            timers.add(timer);
            return timer;
          }),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(discoverQueryProvider, (_, _) {});
      addTearDown(sub.close);

      expect(container.read(discoverQueryProvider), isEmpty);

      final notifier = container.read(discoverQueryProvider.notifier);
      notifier.setQuery('ba');
      expect(timers, hasLength(1));
      expect(timers.first.duration, const Duration(milliseconds: 300));
      expect(container.read(discoverQueryProvider), isEmpty);

      // Schnelles Weiter-Tippen bricht den ersten Timer ab.
      notifier.setQuery('  batman  ');
      expect(timers, hasLength(2));
      expect(timers[0].isActive, isFalse);
      expect(timers[1].isActive, isTrue);

      timers[0].fire();
      expect(container.read(discoverQueryProvider), isEmpty);

      timers[1].fire();
      expect(container.read(discoverQueryProvider), 'batman');

      // Leeren wirkt sofort ohne Debounce.
      notifier.clear();
      expect(container.read(discoverQueryProvider), isEmpty);
    });
  });

  group('discoverResultsProvider', () {
    test('bleibt ohne Suchbegriff leer, ohne TMDB aufzurufen', () async {
      final client = _MockTmdbClient();
      final container = ProviderContainer(
        overrides: [tmdbClientProvider.overrideWith((_) async => client)],
      );
      addTearDown(container.dispose);

      expect(await container.read(discoverResultsProvider.future), isEmpty);
      verifyZeroInteractions(client);
    });

    test('ignoriert veraltete Suchantworten bei schnellem Tippen', () async {
      final timers = <_FakeTimer>[];
      final client = _MockTmdbClient();
      final slowFirst = Completer<List<DiscoverResult>>();
      final fastSecond = Completer<List<DiscoverResult>>();

      when(() => client.searchMulti('bat')).thenAnswer((_) => slowFirst.future);
      when(() => client.searchMulti('batman'))
          .thenAnswer((_) => fastSecond.future);

      final container = ProviderContainer(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => client),
          discoverTimerFactoryProvider.overrideWithValue((duration, callback) {
            final timer = _FakeTimer(duration, callback);
            timers.add(timer);
            return timer;
          }),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(discoverResultsProvider, (_, _) {});
      addTearDown(sub.close);

      final notifier = container.read(discoverQueryProvider.notifier);
      notifier.setQuery('bat');
      timers.last.fire();
      // Provider-Ladevorgang für 'bat' starten.
      container.read(discoverResultsProvider);
      await Future<void>.delayed(Duration.zero);

      notifier.setQuery('batman');
      timers.last.fire();
      final latestFuture = container.read(discoverResultsProvider.future);

      // Zweite Antwort kommt zuerst, erste (veraltete) danach.
      fastSecond.complete(const [_batman]);
      expect(await latestFuture, const [_batman]);

      slowFirst.complete(const [_got]);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(discoverResultsProvider).asData?.value, const [
        _batman,
      ]);
    });
  });

  group('discoverFeaturedProvider', () {
    const joker = DiscoverResult.title(
      ref: MediaRef(type: MediaType.movie, tmdbId: 475557),
      summary: TitleSummary(title: 'Joker', posterPath: '/joker.jpg'),
    );
    const dune = DiscoverResult.title(
      ref: MediaRef(type: MediaType.movie, tmdbId: 438631),
      summary: TitleSummary(title: 'Dune', posterPath: '/dune.jpg'),
    );

    test(
      'zeigt bei jedem neuen Aufruf einen anderen Film mit Poster',
      () async {
        final client = _MockTmdbClient();
        when(() => client.fetchPopular(MediaType.movie))
            .thenAnswer((_) async => const [_batman, joker, dune]);
        final container = ProviderContainer(
          overrides: [tmdbClientProvider.overrideWith((_) async => client)],
        );
        addTearDown(container.dispose);

        String? previous;
        for (var visit = 0; visit < 20; visit++) {
          final sub = container.listen(discoverFeaturedProvider, (_, _) {});
          final featured = await container.read(
            discoverFeaturedProvider.future,
          );
          final title = (featured! as DiscoverTitle).summary.title;
          expect(title, isNot('Batman'), reason: 'ohne Poster nachrangig');
          expect(title, isNot(previous));
          previous = title;
          // Screen verlassen: der Provider wird verworfen.
          sub.close();
          await container.pump();
        }
      },
    );

    test('behält den einzigen Film und liefert ohne Filme null', () async {
      final client = _MockTmdbClient();
      when(() => client.fetchPopular(MediaType.movie))
          .thenAnswer((_) async => const [_batman]);
      final container = ProviderContainer(
        overrides: [tmdbClientProvider.overrideWith((_) async => client)],
      );
      addTearDown(container.dispose);

      for (var visit = 0; visit < 2; visit++) {
        final sub = container.listen(discoverFeaturedProvider, (_, _) {});
        expect(await container.read(discoverFeaturedProvider.future), _batman);
        sub.close();
        await container.pump();
      }

      when(() => client.fetchPopular(MediaType.movie))
          .thenAnswer((_) async => const []);
      container.invalidate(discoverPopularProvider(MediaType.movie));
      final sub = container.listen(discoverFeaturedProvider, (_, _) {});
      addTearDown(sub.close);
      expect(await container.read(discoverFeaturedProvider.future), isNull);
    });
  });
}
