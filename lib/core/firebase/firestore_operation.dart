import 'package:cloud_firestore/cloud_firestore.dart';

import '../error/failure.dart';
import 'firebase_failure.dart';

Future<T> firestoreCommand<T>(Future<T> Function() command) async {
  try {
    return await command();
  } on Object catch (error, stack) {
    Error.throwWithStackTrace(_firestoreFailure(error, stack), stack);
  }
}

// A malformed snapshot emits a Failure without closing the listener.
Stream<T> firestoreStream<T>(Stream<T> Function() snapshots) {
  try {
    return snapshots().handleError((Object error, StackTrace stack) {
      Error.throwWithStackTrace(_firestoreFailure(error, stack), stack);
    });
  } on Object catch (error, stack) {
    return Stream.error(_firestoreFailure(error, stack), stack);
  }
}

Failure _firestoreFailure(Object error, StackTrace stack) => switch (error) {
  final Failure failure => failure,
  final FirebaseException exception => failureFromFirebase(exception, stack),
  _ => Failure.unexpected(error, stack),
};
