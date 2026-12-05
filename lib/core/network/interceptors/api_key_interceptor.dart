import 'package:dio/dio.dart';

/// Hängt `api_key` und `language` an jeden TMDB-Request.
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor({required this.apiKey, this.language = 'de-DE'});

  final String apiKey;
  final String language;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.queryParameters = {
      ...options.queryParameters,
      'api_key': apiKey,
      'language': options.queryParameters['language'] ?? language,
    };
    handler.next(options);
  }
}
