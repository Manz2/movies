import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/settings/application/legacy_user_prefs_migration.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/offline_firestore.dart';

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
        'settings': {'currentWatchlistId': 'legacy-list'},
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
      final firestore = OfflineFirestore();
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      const a = AuthUser(uid: 'a', emailVerified: true);
      const b = AuthUser(uid: 'b', emailVerified: true);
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

  test('keeps an existing watchlist and former sort fields', () async {
    final firestore = FakeFirebaseFirestore();
    final user = firestore.doc('users/a');
    await user.set({
      'settings': {'currentWatchlistId': 'remote', 'defaultSort': 'year'},
    });
    final container = ProviderContainer.test(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        currentUidProvider.overrideWith((ref) => 'a'),
      ],
    );
    await container.read(legacyUserPrefsMigrationProvider.future);
    expect((await user.get()).data(), {
      'settings': {'currentWatchlistId': 'remote', 'defaultSort': 'year'},
    });
  });

  test('writes nothing without a legacy watchlist', () async {
    SharedPreferences.setMockInitialValues({
      'flutter.current_watchlist': '',
      'flutter.default_sort_by': 'Alphabetisch',
    });
    final firestore = FakeFirebaseFirestore();
    final container = ProviderContainer.test(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        currentUidProvider.overrideWith((ref) => 'a'),
      ],
    );
    await container.read(legacyUserPrefsMigrationProvider.future);
    expect((await firestore.doc('users/a').get()).exists, isFalse);
  });
}
