import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/network/interceptors/retry_interceptor.dart';

class _NoJitter implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  final interceptor = RetryInterceptor(dio: Dio(), random: _NoJitter());
  final options = RequestOptions(path: '/movie/1');

  DioException tooManyRequests({String? retryAfter}) =>
      DioException.badResponse(
        statusCode: 429,
        requestOptions: options,
        response: Response<void>(
          requestOptions: options,
          statusCode: 429,
          headers: Headers.fromMap({
            if (retryAfter != null) 'retry-after': [retryAfter],
          }),
        ),
      );

  test('exponentieller Backoff ohne Retry-After', () {
    expect(
      interceptor.delayFor(tooManyRequests(), 1),
      const Duration(milliseconds: 500),
    );
    expect(
      interceptor.delayFor(tooManyRequests(), 2),
      const Duration(seconds: 1),
    );
    expect(
      interceptor.delayFor(tooManyRequests(), 3),
      const Duration(seconds: 2),
    );
  });

  test('Retry-After hat Vorrang und wird auf maxDelay begrenzt', () {
    expect(
      interceptor.delayFor(tooManyRequests(retryAfter: '3'), 1),
      const Duration(seconds: 3),
    );
    expect(
      interceptor.delayFor(tooManyRequests(retryAfter: '120'), 1),
      const Duration(seconds: 10),
    );
  });

  test('ungültiges Retry-After → Backoff', () {
    expect(
      interceptor.delayFor(tooManyRequests(retryAfter: 'bald'), 1),
      const Duration(milliseconds: 500),
    );
  });
}
