import 'package:firebase_auth/firebase_auth.dart';

import '../error/failure.dart';

/// Übersetzt eine Firebase-Exception (Firestore, Auth) in einen [Failure].
Failure failureFromFirebase(FirebaseException error, [StackTrace? stackTrace]) {
  if (error is FirebaseAuthException) {
    return error.code == 'network-request-failed'
        ? const Failure.network()
        : Failure.auth(error.code);
  }
  return switch (error.code) {
    'permission-denied' || 'unauthenticated' => const Failure.permission(),
    'not-found' => const Failure.notFound(),
    'unavailable' || 'deadline-exceeded' => const Failure.network(),
    _ => Failure.unexpected(error, stackTrace ?? StackTrace.current),
  };
}
