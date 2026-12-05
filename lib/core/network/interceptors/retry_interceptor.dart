import 'dart:math';

import 'package:dio/dio.dart';

/// Wiederholt Requests bei HTTP 429 und Netzwerkfehlern.
///
/// - 429 mit `Retry-After` (Sekunden): genau so lange warten (max. [maxDelay]).
/// - sonst exponentieller Backoff ab [baseDelay] mit etwas Jitter.
/// - insgesamt höchstens [maxAttempts] Versuche.
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 10),
    Future<void> Function(Duration delay)? sleep,
    Random? random,
  }) : _sleep = sleep ?? Future<void>.delayed,
       _random = random ?? Random();

  static const attemptKey = 'retry_attempt';

  /// Client, über den die Wiederholung läuft (derselbe wie der Aufrufer).
  final Dio dio;
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final Future<void> Function(Duration delay) _sleep;
  final Random _random;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra[attemptKey] as int?) ?? 1;
    if (attempt >= maxAttempts || !_isRetryable(err)) {
      handler.next(err);
      return;
    }

    await _sleep(delayFor(err, attempt));
    options.extra[attemptKey] = attempt + 1;
    try {
      // Läuft erneut durch alle Interceptors; weitere Fehler landen wieder
      // hier, bis maxAttempts erreicht ist.
      handler.resolve(await dio.fetch<dynamic>(options));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  /// Wartezeit vor dem nächsten Versuch nach [attempt] fehlgeschlagenen.
  Duration delayFor(DioException err, int attempt) {
    final retryAfter = _retryAfter(err.response);
    if (retryAfter != null) return _cap(retryAfter);
    final exponential = baseDelay * pow(2, attempt - 1).toInt();
    final jitter = Duration(
      milliseconds: _random.nextInt(baseDelay.inMilliseconds ~/ 2 + 1),
    );
    return _cap(exponential + jitter);
  }

  bool _isRetryable(DioException err) {
    if (err.requestOptions.method.toUpperCase() != 'GET') return false;
    return switch (err.type) {
      DioExceptionType.badResponse => err.response?.statusCode == 429,
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.connectionError => true,
      DioExceptionType.transformTimeout ||
      DioExceptionType.badCertificate ||
      DioExceptionType.cancel ||
      DioExceptionType.unknown => false,
    };
  }

  Duration? _retryAfter(Response<dynamic>? response) {
    final value = response?.headers.value('retry-after');
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    return seconds == null || seconds < 0 ? null : Duration(seconds: seconds);
  }

  Duration _cap(Duration delay) => delay > maxDelay ? maxDelay : delay;
}
