import 'package:dio/dio.dart';

import '../error/failure.dart';

/// Übersetzt eine [DioException] in einen [Failure].
Failure failureFromDio(DioException error) {
  return switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => const Failure.network(),
    DioExceptionType.badResponse => Failure.tmdb(error.response?.statusCode),
    DioExceptionType.cancel || DioExceptionType.unknown => Failure.unexpected(
      error.error ?? error,
      error.stackTrace,
    ),
  };
}
