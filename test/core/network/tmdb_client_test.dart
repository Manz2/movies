import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/network/interceptors/cache_ttl_interceptor.dart';
import 'package:movies/core/network/tmdb_client.dart';

import '../../helpers/fixtures.dart';

const _batman = MediaRef(type: MediaType.movie, tmdbId: 268);
const _batmanPath = '/movie/268';
const _jsonHeaders = {
  Headers.contentTypeHeader: [Headers.jsonContentType],
};

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late TmdbClient client;
  late List<Duration> sleeps;
  late List<RequestOptions> requests;
  late Map<String, dynamic> fixture;
  void Function()? onSleep;
  final now = DateTime.utc(2026, 12, 5, 12);

  /// Antwortet mit der Fixture und zählt die Requests, die den Server
  /// erreichen (Cache-Treffer tauchen hier nicht auf).
  void replyWithFixture() {
    adapter.onGet(
      _batmanPath,
      (server) => server.replyCallback(200, (request) {
        requests.add(request);
        return fixture;
      }),
    );
  }

  void replyTooManyRequests({String? retryAfter}) {
    adapter.onGet(
      _batmanPath,
      (server) => server.replyCallback(
        429,
        (request) {
          requests.add(request);
          return {'status_code': 25, 'status_message': 'Too many requests'};
        },
        headers: {
          ..._jsonHeaders,
          if (retryAfter != null) 'retry-after': [retryAfter],
        },
      ),
    );
  }

  setUpAll(() {
    fixture = loadJsonFixture('tmdb/movie_268_details.json');
  });

  setUp(() {
    sleeps = [];
    requests = [];
    onSleep = null;
    dio = createTmdbDio(
      apiKey: 'test-key',
      cacheStore: MemCacheStore(),
      sleep: (delay) async {
        sleeps.add(delay);
        onSleep?.call();
      },
    );
    adapter = DioAdapter(dio: dio, matcher: const UrlRequestMatcher());
    client = TmdbClient(dio, clock: Clock.fixed(now));
  });

  tearDown(() => dio.close(force: true));

  test('ein Request mit append_to_response, API-Key und Sprache', () async {
    replyWithFixture();

    final details = await client.fetchTitleDetails(_batman);

    expect(details.summary.title, 'Batman');
    expect(details.summary.tmdbFetchedAt, now);
    expect(requests, hasLength(1));
    final query = requests.single.queryParameters;
    expect(query['api_key'], 'test-key');
    expect(query['language'], 'de-DE');
    expect(
      query['append_to_response'],
      'credits,release_dates,videos,recommendations,watch/providers,external_ids,images',
    );
    expect(query['include_video_language'], 'de,en,null');
    expect(query['include_image_language'], 'de,en,null');
  });

  test('Serien nutzen aggregate_credits und content_ratings', () async {
    adapter.onGet(
      '/tv/1399',
      (server) => server.replyCallback(200, (request) {
        requests.add(request);
        return loadJsonFixture('tmdb/tv_1399_details.json');
      }),
    );

    final details = await client.fetchTitleDetails(
      const MediaRef(type: MediaType.tv, tmdbId: 1399),
    );

    expect(details.summary.title, 'Game of Thrones');
    expect(
      requests.single.queryParameters['append_to_response'],
      'aggregate_credits,content_ratings,videos,recommendations,watch/providers,external_ids,images',
    );
  });

  test('429 → Retry (Retry-After) → Erfolg', () async {
    replyTooManyRequests(retryAfter: '2');
    // Während der Wartezeit „erholt“ sich der Server.
    onSleep = replyWithFixture;

    final details = await client.fetchTitleDetails(_batman);

    expect(details.summary.title, 'Batman');
    expect(requests, hasLength(2));
    expect(sleeps, [const Duration(seconds: 2)]);
  });

  test('3× 429 → TmdbFailure(429) nach exponentiellem Backoff', () async {
    replyTooManyRequests();

    await expectLater(
      client.fetchTitleDetails(_batman),
      throwsA(const Failure.tmdb(429)),
    );
    expect(requests, hasLength(3));
    expect(sleeps, hasLength(2));
    // 500 ms und 1000 ms plus bis zu 250 ms Jitter.
    expect(sleeps[0].inMilliseconds, inInclusiveRange(500, 750));
    expect(sleeps[1].inMilliseconds, inInclusiveRange(1000, 1250));
  });

  test('404 wird nicht wiederholt → TmdbFailure(404)', () async {
    adapter.onGet(
      _batmanPath,
      (server) => server.replyCallback(404, (request) {
        requests.add(request);
        return {'status_code': 34};
      }),
    );

    await expectLater(
      client.fetchTitleDetails(_batman),
      throwsA(const Failure.tmdb(404)),
    );
    expect(requests, hasLength(1));
    expect(sleeps, isEmpty);
  });

  test('Netzwerkfehler werden wiederholt → NetworkFailure', () async {
    adapter.onGet(
      _batmanPath,
      (server) => server.throws(
        0,
        DioException.connectionError(
          requestOptions: RequestOptions(
            path: _batmanPath,
            baseUrl: tmdbBaseUrl,
          ),
          reason: 'offline',
        ),
      ),
    );

    await expectLater(
      client.fetchTitleDetails(_batman),
      throwsA(const Failure.network()),
    );
    expect(sleeps, hasLength(2));
  });

  test('zweiter Aufruf kommt aus dem Cache (0 Requests)', () async {
    replyWithFixture();

    await client.fetchTitleDetails(_batman);
    final cached = await client.fetchTitleDetails(_batman);

    expect(cached.summary.title, 'Batman');
    expect(requests, hasLength(1));
  });

  test('unerwartetes JSON → UnexpectedFailure', () async {
    adapter.onGet(
      _batmanPath,
      (server) => server.reply(200, {'id': 'keine Zahl'}),
    );

    await expectLater(
      client.fetchTitleDetails(_batman),
      throwsA(isA<UnexpectedFailure>()),
    );
  });

  group('CacheTtlInterceptor.ttlFor', () {
    test('Detailseite 1 Tag', () {
      expect(CacheTtlInterceptor.ttlFor('/movie/268'), const Duration(days: 1));
      expect(CacheTtlInterceptor.ttlFor('/tv/1399'), const Duration(days: 1));
    });

    test('Suche/Popular 1 Stunde', () {
      expect(
        CacheTtlInterceptor.ttlFor('/search/multi'),
        const Duration(hours: 1),
      );
      expect(
        CacheTtlInterceptor.ttlFor('/movie/popular'),
        const Duration(hours: 1),
      );
      expect(
        CacheTtlInterceptor.ttlFor('/tv/popular'),
        const Duration(hours: 1),
      );
    });

    test('sonst 7 Tage', () {
      expect(CacheTtlInterceptor.ttlFor('/person/13'), const Duration(days: 7));
      expect(
        CacheTtlInterceptor.ttlFor('/person/510'),
        const Duration(days: 7),
      );
    });
  });

  group('Discover & Person Endpunkte', () {
    test('searchMulti sendet query/page und nutzt Cache', () async {
      adapter.onGet(
        '/search/multi',
        (server) => server.replyCallback(200, (request) {
          requests.add(request);
          return loadJsonFixture('tmdb/search_multi.json');
        }),
      );

      final results = await client.searchMulti('batman');
      final cached = await client.searchMulti('batman');

      expect(results, hasLength(3));
      expect(cached, results);
      expect(requests, hasLength(1));
      expect(requests.single.queryParameters['query'], 'batman');
      expect(requests.single.queryParameters['page'], 1);
      expect(requests.single.queryParameters['include_adult'], false);
      expect(requests.single.queryParameters['language'], 'de-DE');
    });

    test('fetchPopular lädt Filme und Serien', () async {
      adapter.onGet(
        '/movie/popular',
        (server) => server.replyCallback(200, (request) {
          requests.add(request);
          return loadJsonFixture('tmdb/movie_popular.json');
        }),
      );
      adapter.onGet(
        '/tv/popular',
        (server) => server.replyCallback(200, (request) {
          requests.add(request);
          return loadJsonFixture('tmdb/tv_popular.json');
        }),
      );

      final movies = await client.fetchPopular(MediaType.movie);
      final tv = await client.fetchPopular(MediaType.tv);

      expect(movies, hasLength(2));
      expect(tv, hasLength(1));
      expect(requests, hasLength(2));
    });

    test('fetchPersonDetails nutzt append_to_response und Cache', () async {
      adapter.onGet(
        '/person/510',
        (server) => server.replyCallback(200, (request) {
          requests.add(request);
          return loadJsonFixture('tmdb/person_510_details.json');
        }),
      );

      final person = await client.fetchPersonDetails(510);
      final cached = await client.fetchPersonDetails(510);

      expect(person.name, 'Tim Burton');
      expect(person.filmography, hasLength(3));
      expect(cached, person);
      expect(requests, hasLength(1));
      expect(
        requests.single.queryParameters['append_to_response'],
        'combined_credits,images,external_ids',
      );
    });
  });
}
