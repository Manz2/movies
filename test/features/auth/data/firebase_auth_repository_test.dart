import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/features/auth/data/firebase_auth_repository.dart';
import 'package:movies/features/auth/domain/auth_user.dart';

class _FirebaseAuth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _UserCredential extends Mock implements UserCredential {}

void main() {
  const email = 'test@example.invalid';
  const password = 'a test password';
  late _FirebaseAuth auth;
  late _User user;
  late _UserCredential credential;
  late FirebaseAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(
      EmailAuthProvider.credential(email: email, password: password),
    );
  });

  setUp(() {
    auth = _FirebaseAuth();
    user = _User();
    credential = _UserCredential();
    repository = FirebaseAuthRepository(auth);
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.uid).thenReturn('test-uid');
    when(() => user.email).thenReturn(email);
    when(() => credential.user).thenReturn(user);
  });

  test('delegates login, registration, password reset and sign-out', () async {
    when(
      () => auth.signInWithEmailAndPassword(email: email, password: password),
    ).thenAnswer((_) async => credential);
    when(
      () =>
          auth.createUserWithEmailAndPassword(email: email, password: password),
    ).thenAnswer((_) async => credential);
    when(() => auth.sendPasswordResetEmail(email: email))
        .thenAnswer((_) async {});
    when(auth.signOut).thenAnswer((_) async {});

    await repository.signIn(email: email, password: password);
    expect(
      await repository.register(email: email, password: password),
      'test-uid',
    );
    await repository.resetPassword(email);
    await repository.signOut();

    verify(
      () => auth.signInWithEmailAndPassword(email: email, password: password),
    ).called(1);
    verify(
      () =>
          auth.createUserWithEmailAndPassword(email: email, password: password),
    ).called(1);
    verify(() => auth.sendPasswordResetEmail(email: email)).called(1);
    verify(auth.signOut).called(1);
  });

  test('sends verification mail and reloads the updated SDK user', () async {
    final refreshedUser = _User();
    when(() => refreshedUser.uid).thenReturn('test-uid');
    when(() => refreshedUser.emailVerified).thenReturn(true);
    when(() => user.sendEmailVerification()).thenAnswer((_) async {});
    when(user.reload).thenAnswer((_) async {
      when(() => auth.currentUser).thenReturn(refreshedUser);
    });

    await repository.sendVerificationEmail('test-uid');
    expect(await repository.reloadUser('test-uid'), isTrue);
    verify(() => user.sendEmailVerification()).called(1);
    verify(user.reload).called(1);
  });

  test('deletes only the expected account', () async {
    when(user.delete).thenAnswer((_) async {});

    await repository.deleteAccount('test-uid');
    await expectLater(
      repository.deleteAccount('other-uid'),
      throwsA(const Failure.auth('user-mismatch')),
    );

    verify(user.delete).called(1);
  });

  test('reauthenticates the expected account with its email', () async {
    when(() => user.reauthenticateWithCredential(any()))
        .thenAnswer((_) async => credential);
    await repository.reauthenticate(uid: 'test-uid', password: password);
    final captured =
        verify(() => user.reauthenticateWithCredential(captureAny()))
                .captured
                .single
            as EmailAuthCredential;
    expect(captured.email, email);
    expect(captured.password, password);
  });

  test('session operations reject a different account', () async {
    const failure = Failure.auth('user-mismatch');
    await expectLater(
      repository.sendVerificationEmail('other'),
      throwsA(failure),
    );
    await expectLater(repository.reloadUser('other'), throwsA(failure));
    await expectLater(
      repository.reauthenticate(uid: 'other', password: password),
      throwsA(failure),
    );
    verifyNever(() => user.sendEmailVerification());
    verifyNever(user.reload);
    verifyNever(() => user.reauthenticateWithCredential(any()));
  });

  test('publishes sign-in and verification changes as domain values', () async {
    final refreshedUser = _User();
    when(() => user.emailVerified).thenReturn(false);
    when(() => refreshedUser.uid).thenReturn('test-uid');
    when(() => refreshedUser.emailVerified).thenReturn(true);
    when(
      auth.userChanges,
    ).thenAnswer((_) => Stream.fromIterable([null, user, refreshedUser, null]));
    await expectLater(
      repository.userChanges(),
      emitsInOrder([
        isNull,
        const AuthUser(uid: 'test-uid', emailVerified: false),
        const AuthUser(uid: 'test-uid', emailVerified: true),
        isNull,
        emitsDone,
      ]),
    );
  });

  test('maps SDK stream errors before they reach consumers', () async {
    when(auth.userChanges).thenAnswer(
      (_) =>
          Stream.error(FirebaseAuthException(code: 'network-request-failed')),
    );
    await expectLater(
      repository.userChanges(),
      emitsError(const Failure.network()),
    );
  });

  for (final code in [
    'invalid-credential',
    'invalid-login-credentials',
    'wrong-password',
    'user-not-found',
    'invalid-email',
    'email-already-in-use',
    'weak-password',
    'too-many-requests',
    'network-request-failed',
    'user-disabled',
    'requires-recent-login',
    'operation-not-allowed',
    'unknown-code',
  ]) {
    test('maps $code without exposing the SDK exception', () async {
      when(
        () => auth.signInWithEmailAndPassword(email: email, password: password),
      ).thenThrow(FirebaseAuthException(code: code));
      final failure = code == 'network-request-failed'
          ? const Failure.network()
          : Failure.auth(code);
      await expectLater(
        repository.signIn(email: email, password: password),
        throwsA(failure),
      );
    });
  }
}
