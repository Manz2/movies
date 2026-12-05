import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/firestore_session.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/features/alerts/data/alert_repository.dart';
import 'package:movies/features/alerts/domain/alert.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_repository.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/settings/application/account_actions.dart';

class _Auth extends Mock implements AuthRepository {}

class _Tokens extends Mock implements MessagingTokenService {}

class _Session implements FirestoreSession {
  _Session(this.log);

  final List<String> log;
  Future<void> pending = Future.value();
  String? Function()? uidWhileClearing;
  String? clearedWithUid = 'not cleared';

  @override
  Future<void> waitForPendingWrites() => pending;

  @override
  Future<void> clearLocalCache() async {
    clearedWithUid = uidWhileClearing?.call();
    log.add('clear');
  }
}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);

  late FakeFirebaseFirestore firestore;
  late StreamController<AuthUser?> auth;
  late _Auth repository;
  late _Tokens tokens;
  late _Session session;
  late List<String> log;
  late ProviderContainer container;

  setUp(() async {
    firestore = FakeFirebaseFirestore();
    auth = StreamController<AuthUser?>.broadcast();
    repository = _Auth();
    tokens = _Tokens();
    log = [];
    session = _Session(log);

    await AlertRepository(firestore, 'a').put(
      Alert(
        ref: media,
        title: 'Batman',
        tokens: const ['this-device', 'other-device'],
        createdAt: DateTime.utc(2026),
      ),
    );

    when(repository.userChanges).thenAnswer((_) => auth.stream);
    when(repository.signOut).thenAnswer((_) async {
      log.add('signOut');
      auth.add(null);
    });
    when(() => repository.reauthenticate(uid: 'a', password: 'secret'))
        .thenAnswer((_) async => log.add('reauthenticate'));
    when(() => repository.deleteAccount('a')).thenAnswer((_) async {
      log.add('delete');
      auth.add(null);
    });
    when(tokens.getToken).thenAnswer((_) async => 'this-device');

    container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        firestoreProvider.overrideWithValue(firestore),
        firestoreSessionProvider.overrideWithValue(session),
        messagingTokenServiceProvider.overrideWithValue(tokens),
        signOutSyncTimeoutProvider.overrideWithValue(
          const Duration(milliseconds: 20),
        ),
      ],
    );
    session.uidWhileClearing = () => container.read(currentUidProvider);
    container.listen(currentUidProvider, (_, _) {});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await pumpEventQueue();
    expect(container.read(currentUidProvider), 'a');
  });

  tearDown(() async {
    container.dispose();
    await auth.close();
  });

  Future<Object?> storedTokens() async =>
      (await firestore.doc('users/a/alerts/movie_268').get()).data()?['tokens'];

  AccountActions actions() => container.read(accountActionsProvider.notifier);

  test('sign-out removes this token, closes listeners, clears the cache and '
      'then signs out', () async {
    final result = await actions().signOut();

    expect(result.status, SignOutStatus.signedOut);
    expect(await storedTokens(), ['other-device']);
    expect(session.clearedWithUid, isNull);
    expect(log, ['clear', 'signOut']);
    expect(container.read(currentUidProvider), isNull);
    expect(container.read(sessionClosingProvider), isFalse);
  });

  test('keeps the session when the server does not confirm in time', () async {
    session.pending = Completer<void>().future;

    final result = await actions().signOut();

    expect(result.status, SignOutStatus.unsynced);
    expect(log, isEmpty);
    expect(container.read(currentUidProvider), 'a');
    // Wer abbricht, behält die Alerts auf diesem Gerät.
    expect(await storedTokens(), ['this-device', 'other-device']);

    final forced = await actions().signOut(force: true);
    expect(forced.status, SignOutStatus.signedOut);
    expect(log, ['clear', 'signOut']);
  });

  test('a failed sign-out reopens the session', () async {
    when(repository.signOut).thenThrow(const Failure.network());

    final result = await actions().signOut();

    expect(result.status, SignOutStatus.failed);
    expect(result.failure, const Failure.network());
    expect(container.read(currentUidProvider), 'a');
  });

  test('account deletion re-authenticates before deleting', () async {
    final failure = await actions().deleteAccount('secret');

    expect(failure, isNull);
    expect(log, ['reauthenticate', 'delete', 'clear']);
    expect(session.clearedWithUid, isNull);
    expect(container.read(currentUidProvider), isNull);
  });

  test('a wrong password deletes nothing', () async {
    when(() => repository.reauthenticate(uid: 'a', password: 'wrong'))
        .thenThrow(const Failure.auth('wrong-password'));

    final failure = await actions().deleteAccount('wrong');

    expect(failure, const Failure.auth('wrong-password'));
    verifyNever(() => repository.deleteAccount(any()));
    expect(log, isEmpty);
    expect(container.read(currentUidProvider), 'a');
  });
}
