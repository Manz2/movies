import 'package:dio/dio.dart';

import '../../error/app_logger.dart';

/// Zählt echte TMDB-Anfragen (ohne Cache-Treffer) zur Beobachtung des
/// Verbrauchs. Es werden nur Zahlen gemerkt, nie Suchbegriffe, Pfade oder
/// Nutzerdaten.
class TmdbRequestStats {
  TmdbRequestStats({
    required this.logger,
    DateTime Function()? now,
    this.logEvery = 25,
  }) : _now = now ?? DateTime.now;

  final AppLogger logger;
  final DateTime Function() _now;

  /// Nach so vielen Anfragen schreibt der Zähler eine Zeile ins Log.
  final int logEvery;

  String? _day;
  var _requests = 0;
  var _rateLimited = 0;

  int get requestsToday => _requests;
  int get rateLimitedToday => _rateLimited;

  void _rollDay() {
    final now = _now();
    final key = '${now.year}-${now.month}-${now.day}';
    if (key == _day) return;
    _day = key;
    _requests = 0;
    _rateLimited = 0;
  }

  void recordRequest() {
    _rollDay();
    _requests++;
    if (_requests % logEvery == 0) _log();
  }

  void recordRateLimited() {
    _rollDay();
    _rateLimited++;
    _log();
  }

  void _log() => logger.info(
    'TMDB-Anfragen heute: $_requests, davon mit Limit (429): $_rateLimited',
  );
}

/// Meldet jede Anfrage, die den Cache nicht aus dem Netz heraushält, an
/// [stats]. Steht hinter dem Cache und vor dem Retry, damit Wiederholungen
/// mitgezählt werden.
class RequestCountInterceptor extends Interceptor {
  RequestCountInterceptor(this.stats);

  final TmdbRequestStats stats;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    stats.recordRequest();
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 429) stats.recordRateLimited();
    handler.next(err);
  }
}
