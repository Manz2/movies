import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/failure.dart';
import '../../../core/firebase/firebase_failure.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

part 'firebase_auth_repository.g.dart';

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    FirebaseAuthRepository(ref.watch(firebaseAuthProvider));

final class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthUser?> userChanges() async* {
    try {
      await for (final user in _auth.userChanges()) {
        yield user == null
            ? null
            : AuthUser(uid: user.uid, emailVerified: user.emailVerified);
      }
    } on FirebaseException catch (error, stack) {
      Error.throwWithStackTrace(_authFailure(error), stack);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) =>
      _command(() async {
        await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      });

  @override
  Future<String> register({required String email, required String password}) =>
      _command(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        final user = credential.user;
        if (user == null) throw const Failure.auth('user-not-found');
        return user.uid;
      });

  @override
  Future<void> resetPassword(String email) =>
      _command(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> sendVerificationEmail(String uid) =>
      _command(() => _currentUser(uid).sendEmailVerification());

  @override
  Future<bool> reloadUser(String uid) => _command(() async {
    await _currentUser(uid).reload();
    return _currentUser(uid).emailVerified;
  });

  @override
  Future<void> reauthenticate({
    required String uid,
    required String password,
  }) => _command(() async {
    final user = _currentUser(uid);
    final email = user.email;
    if (email == null) throw const Failure.auth('invalid-email');
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
    _currentUser(uid);
  });

  @override
  Future<void> signOut() => _command(_auth.signOut);

  @override
  Future<void> deleteAccount(String uid) =>
      _command(() => _currentUser(uid).delete());

  User _currentUser(String uid) {
    final user = _auth.currentUser;
    if (user == null || user.uid != uid) {
      throw const Failure.auth('user-mismatch');
    }
    return user;
  }

  Future<T> _command<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error, stack) {
      Error.throwWithStackTrace(_authFailure(error), stack);
    }
  }

  Failure _authFailure(FirebaseException error) => switch (error) {
    FirebaseAuthException() => failureFromFirebase(error),
    FirebaseException(code: 'network-request-failed') =>
      const Failure.network(),
    FirebaseException(:final code) => Failure.auth(code),
  };
}
