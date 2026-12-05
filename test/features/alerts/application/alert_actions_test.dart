import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/features/alerts/application/alert_actions.dart';
import 'package:movies/features/alerts/application/alert_providers.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/title/application/title_providers.dart';

import '../../../helpers/pending_firestore.dart';

class _Tokens implements MessagingTokenService {
  @override
  Future<String?> getToken({bool requestPermission = false}) async => 'device';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

MediaRef _media(int id) => MediaRef(type: MediaType.movie, tmdbId: id);

void main() {
  late PendingWriteFirestore firestore;
  late StreamController<AuthUser?> auth;
  late ProviderContainer container;

  Future<void> seed(String uid, int count) async {
    for (var id = 1; id <= count; id++) {
      await firestore.doc('users/$uid/alerts/movie_$id').set({
        'type': 'movie',
        'tmdbId': id,
        'title': 'Titel $id',
        'tokens': ['device'],
        'createdAt': Timestamp.fromDate(DateTime.utc(2026)),
      });
    }
  }

  Future<int> stored(String uid) async =>
      (await firestore.collection('users/$uid/alerts').get()).size;

  Future<void> signIn(String uid) async {
    auth.add(AuthUser(uid: uid, emailVerified: true));
    await pumpEventQueue();
  }

  setUp(() {
    firestore = PendingWriteFirestore();
    auth = StreamController<AuthUser?>.broadcast();
    container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        authStateProvider.overrideWith((ref) => auth.stream),
        messagingTokenServiceProvider.overrideWithValue(_Tokens()),
      ],
    );
    container.listen(alertsProvider, (_, _) {});
    container.listen(alertActionsProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await auth.close();
  });

  Future<void> start(String uid) async {
    auth.add(AuthUser(uid: uid, emailVerified: true));
    await pumpEventQueue();
  }

  AlertActions actions() => container.read(alertActionsProvider.notifier);

  test('deletes more than 500 alerts in batches without waiting', () async {
    await seed('a', 501);
    await seed('b', 2);
    await start('a');

    expect(actions().deleteAll(expectedUid: 'a'), isTrue);
    await pumpEventQueue(times: 5000);

    expect(firestore.batches.length, greaterThan(1));
    expect(
      firestore.batches.map((batch) => batch.writes),
      everyElement(lessThanOrEqualTo(500)),
    );
    expect(
      firestore.batches.map((batch) => batch.server.isCompleted),
      everyElement(isFalse),
    );
    expect(await stored('a'), 0);
    expect(await stored('b'), 2);
    expect(container.read(alertsProvider).value, isEmpty);
    expect(container.read(alertActionsProvider), isNull);
  });

  test('the detail page sees the alert as inactive afterwards', () async {
    await seed('a', 1);
    await start('a');
    final active = isTitleAlertActiveProvider(_media(1));
    container.listen(active, (_, _) {});
    await pumpEventQueue();
    expect(container.read(active), isTrue);

    actions().deleteAll(expectedUid: 'a');
    await pumpEventQueue();

    expect(container.read(active), isFalse);
  });

  test('a later server error is reported as a Failure', () async {
    await seed('a', 1);
    await start('a');
    actions().deleteAll(expectedUid: 'a');
    await pumpEventQueue();

    firestore.batches.single.server.completeError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await pumpEventQueue();

    expect(container.read(alertActionsProvider)?.failure, isA<Failure>());
  });

  test('an account change blocks the deletion and drops errors', () async {
    await seed('a', 1);
    await seed('b', 1);
    await start('a');
    await signIn('b');

    expect(actions().deleteAll(expectedUid: 'a'), isFalse);
    expect(firestore.batches, isEmpty);
    expect(await stored('a'), 1);
    expect(await stored('b'), 1);

    expect(actions().deleteAll(expectedUid: 'b'), isTrue);
    await pumpEventQueue();
    await signIn('a');
    firestore.batches.single.server.completeError(
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    );
    await pumpEventQueue();
    expect(container.read(alertActionsProvider), isNull);
  });

  test('does nothing without alerts', () async {
    await start('a');
    expect(actions().deleteAll(expectedUid: 'a'), isFalse);
    expect(firestore.batches, isEmpty);
  });
}
