import 'package:dio/dio.dart';

/// Legt die Cache-Dauer pro TMDB-Endpunkt fest, indem es `Cache-Control` der
/// Antwort überschreibt, bevor der Cache-Interceptor sie speichert.
///
/// TTLs (docs/architecture/05-external-services.md):
/// - Detailseite (`/movie/{id}`, `/tv/{id}` inkl. Watch-Providern): 1 Tag
/// - Suche, Popular, Trending: 1 Stunde
/// - alles andere (z. B. Personen): 7 Tage
class CacheTtlInterceptor extends Interceptor {
  static const detailsTtl = Duration(days: 1);
  static const listTtl = Duration(hours: 1);
  static const defaultTtl = Duration(days: 7);

  static final _detailsPath = RegExp(r'^/?(movie|tv)/\d+/?$');
  static final _listPath = RegExp(
    r'^/?(search|trending|discover)/|/popular/?$',
  );

  /// TTL für einen Request-Pfad relativ zur Basis-URL.
  static Duration ttlFor(String path) {
    if (_detailsPath.hasMatch(path)) return detailsTtl;
    if (_listPath.hasMatch(path)) return listTtl;
    return defaultTtl;
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) {
      final ttl = ttlFor(response.requestOptions.path);
      response.headers.set('cache-control', 'max-age=${ttl.inSeconds}');
      // Sonst rechnet der Cache die Frische aus Expires/Last-Modified.
      response.headers.removeAll('expires');
    }
    handler.next(response);
  }
}
