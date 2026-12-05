import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/features/settings/application/legacy_user_prefs_migration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User extends Mock implements User {}

class _OfflineFirestore extends FakeFirebaseFirestore {
  bool offline = true;

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return super.runTransaction(
      transactionHandler,
      timeout: timeout,
      maxAttempts: maxAttempts,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'flutter.current_watchlist': 'legacy-list',
      'flutter.default_sort_by': 'Bewertung',
      'flutter.default_accending': true,
    });
  });

  test(
    'imports once, preserves settings changes, skips a second UID',
    () async {
      final firestore = FakeFirebaseFirestore();
      final container = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWith((ref) => 'a'),
        ],
      );
      await container.read(legacyUserPrefsMigrationProvider.future);
      final user = firestore.doc('users/a');
      expect((await user.get()).data(), {
        'settings': {
          'defaultSort': 'privateRating',
          'ascending': false,
          'currentWatchlistId': 'legacy-list',
        },
      });

      await user.delete();
      final restarted = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWith((ref) => 'a'),
        ],
      );
      await restarted.read(legacyUserPrefsMigrationProvider.future);
      expect((await user.get()).exists, isFalse);

      final otherAccount = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWith((ref) => 'b'),
        ],
      );
      await otherAccount.read(legacyUserPrefsMigrationProvider.future);
      expect((await firestore.doc('users/b').get()).exists, isFalse);
    },
  );

  test(
    'a failed import retries for its original account after switching',
    () async {
      final firestore = _OfflineFirestore();
      final auth = StreamController<User?>.broadcast();
      addTearDown(auth.close);
      final a = _User();
      final b = _User();
      when(() => a.uid).thenReturn('a');
      when(() => b.uid).thenReturn('b');
      final container = ProviderContainer.test(
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          firestoreProvider.overrideWithValue(firestore),
        ],
      );
      container.listen(legacyUserPrefsMigrationProvider, (_, _) {});
      await container.read(legacyUserPrefsMigrationProvider.future);

      auth.add(a);
      await Future<void>.delayed(Duration.zero);
      await expectLater(
        container.read(legacyUserPrefsMigrationProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      firestore.offline = false;
      auth.add(b);
      await Future<void>.delayed(Duration.zero);
      await container.read(legacyUserPrefsMigrationProvider.future);
      expect((await firestore.doc('users/b').get()).exists, isFalse);

      auth.add(a);
      await Future<void>.delayed(Duration.zero);
      await container.read(legacyUserPrefsMigrationProvider.future);
      expect((await firestore.doc('users/a').get()).exists, isTrue);
    },
  );

  test('imports only missing fields and ignores an empty watchlist', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.current_watchlist': '',
      'flutter.default_sort_by': 'Alphabetisch',
      'flutter.default_accending': true,
    });
    final firestore = FakeFirebaseFirestore();
    final user = firestore.doc('users/a');
    await user.set({
      'settings': {'currentWatchlistId': 'remote'},
    });
    final container = ProviderContainer.test(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        currentUidProvider.overrideWith((ref) => 'a'),
      ],
    );
    await container.read(legacyUserPrefsMigrationProvider.future);
    expect((await user.get()).data(), {
      'settings': {
        'defaultSort': 'title',
        'ascending': true,
        'currentWatchlistId': 'remote',
      },
    });
  });
}
