import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_failure.dart';
import 'package:movies/core/network/dio_failure.dart';

void main() {
  group('failureFromDio', () {
    final options = RequestOptions(path: '/movie/1');

    DioException ofType(DioExceptionType type) =>
        DioException(requestOptions: options, type: type);

    test('Verbindungsprobleme → NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.transformTimeout,
        DioExceptionType.connectionError,
        DioExceptionType.badCertificate,
      ]) {
        expect(failureFromDio(ofType(type)), const Failure.network());
      }
    });

    test('HTTP-Fehler → TmdbFailure mit Statuscode', () {
      final error = DioException.badResponse(
        statusCode: 404,
        requestOptions: options,
        response: Response<void>(requestOptions: options, statusCode: 404),
      );
      expect(failureFromDio(error), const Failure.tmdb(404));
    });

    test('Abbruch/Unbekannt → UnexpectedFailure', () {
      expect(
        failureFromDio(ofType(DioExceptionType.cancel)),
        isA<UnexpectedFailure>(),
      );
      final inner = StateError('kaputt');
      final failure = failureFromDio(
        DioException(requestOptions: options, error: inner),
      );
      expect(failure, isA<UnexpectedFailure>());
      expect((failure as UnexpectedFailure).error, same(inner));
    });
  });

  group('failureFromFirebase', () {
    FirebaseException firestore(String code) =>
        FirebaseException(plugin: 'cloud_firestore', code: code);

    test('Firestore-Codes', () {
      expect(
        failureFromFirebase(firestore('permission-denied')),
        const Failure.permission(),
      );
      expect(
        failureFromFirebase(firestore('unauthenticated')),
        const Failure.permission(),
      );
      expect(
        failureFromFirebase(firestore('not-found')),
        const Failure.notFound(),
      );
      expect(
        failureFromFirebase(firestore('unavailable')),
        const Failure.network(),
      );
      expect(
        failureFromFirebase(firestore('deadline-exceeded')),
        const Failure.network(),
      );
      expect(
        failureFromFirebase(firestore('internal')),
        isA<UnexpectedFailure>(),
      );
    });

    test('Auth-Fehler behalten ihren Code', () {
      expect(
        failureFromFirebase(FirebaseAuthException(code: 'wrong-password')),
        const Failure.auth('wrong-password'),
      );
      expect(
        failureFromFirebase(
          FirebaseAuthException(code: 'network-request-failed'),
        ),
        const Failure.network(),
      );
    });
  });

  test('Failure ist sealed: switch ist erschöpfend', () {
    String describe(Failure failure) => switch (failure) {
      NetworkFailure() => 'network',
      TmdbFailure(:final statusCode) => 'tmdb $statusCode',
      NotFoundFailure() => 'notFound',
      PermissionFailure() => 'permission',
      AuthFailure(:final code) => 'auth $code',
      AiFailure(:final reason) => 'ai ${reason.name}',
      UnexpectedFailure() => 'unexpected',
    };
    expect(describe(const Failure.tmdb(429)), 'tmdb 429');
    expect(describe(const Failure.auth('x')), 'auth x');
  });
}
