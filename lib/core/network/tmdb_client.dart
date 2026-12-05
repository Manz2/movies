import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../config/app_config.dart';
import '../domain/media_ref.dart';
import '../domain/title.dart';
import '../error/failure.dart';
import '../time/clock_provider.dart';
import 'dio_failure.dart';
import 'interceptors/api_key_interceptor.dart';
import 'interceptors/cache_ttl_interceptor.dart';
import 'interceptors/retry_interceptor.dart';
import 'tmdb/tmdb_dtos.dart';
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
      'credits,release_dates,videos,recommendations,watch/providers,external_ids';
  static const _tvAppend =
      'aggregate_credits,content_ratings,videos,recommendations,watch/providers,external_ids';
  static const _videoLanguages = 'de,en,null';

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
/// API-Key → Cache-TTL → Cache → Retry.
Dio createTmdbDio({
  required String apiKey,
  required CacheStore cacheStore,
  Future<void> Function(Duration delay)? sleep,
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

@Riverpod(keepAlive: true)
Future<TmdbClient> tmdbClient(Ref ref) async {
  final store = await ref.watch(tmdbCacheStoreProvider.future);
  final dio = createTmdbDio(apiKey: AppConfig.tmdbApiKey, cacheStore: store);
  ref.onDispose(dio.close);
  return TmdbClient(dio, clock: ref.watch(clockProvider));
}
