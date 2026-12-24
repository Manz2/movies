import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';
import '../domain/discover_result.dart';
import '../domain/media_ref.dart';
import '../domain/person.dart';
import '../domain/title.dart';
import '../error/app_logger.dart';
import '../error/failure.dart';
import '../time/clock_provider.dart';
import 'dio_failure.dart';
import 'interceptors/api_key_interceptor.dart';
import 'interceptors/cache_ttl_interceptor.dart';
import 'interceptors/request_count_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'tmdb/tmdb_discover_mapper.dart';
import 'tmdb/tmdb_dtos.dart';
import 'tmdb/tmdb_person_mapper.dart';
import 'tmdb/tmdb_title_mapper.dart';

part 'tmdb_client.g.dart';

const tmdbBaseUrl = 'https://api.themoviedb.org/3';

/// Zugriff auf die TMDB-API. Liefert Domain-Modelle oder wirft [Failure].
///
/// Details: docs/architecture/05-external-services.md#tmdb
class TmdbClient {
  TmdbClient(this._dio, {Clock? clock}) : _clock = clock ?? const Clock();

  final Dio _dio;
  final Clock _clock;

  static const _movieAppend =
      'credits,release_dates,videos,recommendations,watch/providers,external_ids,'
      'images';
  static const _tvAppend =
      'aggregate_credits,content_ratings,videos,recommendations,watch/providers,'
      'external_ids,images';
  static const _personAppend = 'combined_credits,images,external_ids';
  static const _videoLanguages = 'de,en,null';

  /// Ohne diesen Filter liefert TMDB bei `language=de-DE` keine Bilder ohne
  /// Sprache (`null`), also keine textfreien Szenenbilder.
  static const _imageLanguages = 'de,en,null';

  /// Alle Daten der Detailseite mit **einem** Request.
  Future<TitleDetails> fetchTitleDetails(MediaRef ref) async {
    final json = await _getJson(
      '/${ref.type.name}/${ref.tmdbId}',
      queryParameters: {
        'append_to_response': switch (ref.type) {
          MediaType.movie => _movieAppend,
          MediaType.tv => _tvAppend,
        },
        'include_video_language': _videoLanguages,
        'include_image_language': _imageLanguages,
      },
    );
    return _parse(() {
      final fetchedAt = _clock.now();
      return switch (ref.type) {
        MediaType.movie => mapMovieDetails(
          TmdbMovieDetailsDto.fromJson(json),
          fetchedAt: fetchedAt,
        ),
        MediaType.tv => mapTvDetails(
          TmdbTvDetailsDto.fromJson(json),
          fetchedAt: fetchedAt,
        ),
      };
    });
  }

  /// Kombinierte Suche nach Filmen, Serien und Personen (`/search/multi`).
  Future<List<DiscoverResult>> searchMulti(String query, {int page = 1}) async {
    final json = await _getJson(
      '/search/multi',
      queryParameters: {'query': query, 'page': page, 'include_adult': false},
    );
    return _parse(
      () => mapMultiSearchResults(TmdbMultiSearchResponseDto.fromJson(json)),
    );
  }

  /// Beliebte Filme oder Serien (`/movie/popular` bzw. `/tv/popular`).
  Future<List<DiscoverResult>> fetchPopular(
    MediaType type, {
    int page = 1,
  }) async {
    final json = await _getJson(
      '/${type.name}/popular',
      queryParameters: {'page': page},
    );
    return _parse(
      () => mapPopularTitles(TmdbPopularResponseDto.fromJson(json), type),
    );
  }

  /// Personen-Details inkl. Filmografie und Porträts mit **einem** Request.
  Future<PersonDetails> fetchPersonDetails(int personId) async {
    final json = await _getJson(
      '/person/$personId',
      queryParameters: {'append_to_response': _personAppend},
    );
    return _parse(() => mapPersonDetails(TmdbPersonDetailsDto.fromJson(json)));
  }

  Future<Map<String, dynamic>> _getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      final data = response.data;
      if (data == null) throw Failure.tmdb(response.statusCode);
      return data;
    } on DioException catch (error) {
      throw failureFromDio(error);
    }
  }

  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on Failure {
      rethrow;
    } on Object catch (error, stackTrace) {
      // Unerwartetes JSON (CheckedFromJsonException, TypeError, …).
      throw Failure.unexpected(error, stackTrace);
    }
  }
}

/// Baut den Dio-Client für TMDB. Reihenfolge der Interceptors:
/// API-Key → Cache-TTL → Cache → Zähler (nur mit [stats]) → Retry.
Dio createTmdbDio({
  required String apiKey,
  required CacheStore cacheStore,
  Future<void> Function(Duration delay)? sleep,
  TmdbRequestStats? stats,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: tmdbBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      responseType: ResponseType.json,
    ),
  );
  dio.interceptors.addAll([
    ApiKeyInterceptor(apiKey: apiKey),
    CacheTtlInterceptor(),
    DioCacheInterceptor(
      options: CacheOptions(
        store: cacheStore,
        // Offline: abgelaufene Einträge bis zu 7 Tage als Rückfall nutzen.
        hitCacheOnNetworkFailure: true,
        maxStale: CacheTtlInterceptor.defaultTtl,
      ),
    ),
    if (stats != null) RequestCountInterceptor(stats),
    RetryInterceptor(dio: dio, sleep: sleep),
  ]);
  return dio;
}

/// HTTP-Cache auf der Platte (App-Cache-Verzeichnis).
@Riverpod(keepAlive: true)
Future<CacheStore> tmdbCacheStore(Ref ref) async {
  final directory = await getApplicationCacheDirectory();
  return FileCacheStore('${directory.path}/tmdb_http_cache');
}

/// Zähler der echten TMDB-Anfragen, nur für die Beobachtung des Verbrauchs.
@Riverpod(keepAlive: true)
TmdbRequestStats tmdbRequestStats(Ref ref) =>
    TmdbRequestStats(logger: ref.watch(appLoggerProvider));

@Riverpod(keepAlive: true)
Future<TmdbClient> tmdbClient(Ref ref) async {
  final store = await ref.watch(tmdbCacheStoreProvider.future);
  final dio = createTmdbDio(
    apiKey: AppConfig.tmdbApiKey,
    cacheStore: store,
    stats: ref.watch(tmdbRequestStatsProvider),
  );
  ref.onDispose(dio.close);
  return TmdbClient(dio, clock: ref.watch(clockProvider));
}
