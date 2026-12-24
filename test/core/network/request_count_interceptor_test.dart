import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/network/interceptors/request_count_interceptor.dart';

class _Logger implements AppLogger {
  final lines = <String>[];

  @override
  void info(String message) => lines.add(message);

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {}

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) {}
}

void main() {
  test('counts requests and rate limits, logs numbers only', () async {
    final logger = _Logger();
    final stats = TmdbRequestStats(logger: logger, logEvery: 2);
    final dio = Dio()..interceptors.add(RequestCountInterceptor(stats));
    DioAdapter(dio: dio)
      ..onGet('/ok', (server) => server.reply(200, <String, Object?>{}))
      ..onGet('/limit', (server) => server.reply(429, <String, Object?>{}));

    await dio.get<dynamic>('/ok');
    await dio.get<dynamic>('/ok');
    await expectLater(dio.get<dynamic>('/limit'), throwsA(isA<DioException>()));

    expect(stats.requestsToday, 3);
    expect(stats.rateLimitedToday, 1);
    expect(logger.lines, hasLength(2));
    expect(logger.lines.join(), isNot(contains('/ok')));
  });

  test('starts over on a new day', () {
    var day = DateTime(2026, 12, 24);
    final stats = TmdbRequestStats(logger: _Logger(), now: () => day)
      ..recordRequest();
    day = DateTime(2026, 12, 25);
    stats.recordRequest();

    expect(stats.requestsToday, 1);
  });
}
