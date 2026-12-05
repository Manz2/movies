import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/features/alerts/application/alert_providers.dart';
import 'package:movies/features/alerts/data/alert_repository.dart';
import 'package:movies/features/alerts/domain/alert.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/settings/application/user_settings_providers.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';
import 'package:movies/features/watchlists/application/watchlist_providers.dart';

class _User extends Mock implements User {}

void main() {
  test('the same subscriptions expose only the current tenant', () async {
    final firestore = FakeFirebaseFirestore();
    final auth = StreamController<User?>.broadcast();
    addTearDown(auth.close);
    var firestoreReads = 0;
    final container = ProviderContainer.test(
      overrides: [
        authStateProvider.overrideWith((ref) => auth.stream),
        firestoreProvider.overrideWith((ref) {
          firestoreReads++;
          return firestore;
        }),
      ],
    );
    final a = _User();
    final b = _User();
    when(() => a.uid).thenReturn('a');
    when(() => b.uid).thenReturn('b');
    final now = DateTime.utc(2026);
    const media = MediaRef(type: MediaType.movie, tmdbId: 268);
    final entry = libraryEntryProvider(media);
    final items = watchlistItemsProvider('same-id');

    for (final uid in ['a', 'b']) {
      await LibraryRepository(firestore, uid).put(
        LibraryEntry(
          ref: media,
          privateRating: 4,
          addedAt: now,
          updatedAt: now,
          summary: TitleSummary(title: uid),
        ),
      );
      await AlertRepository(
        firestore,
        uid,
      ).put(Alert(ref: media, title: uid, tokens: [uid], createdAt: now));
      await UserSettingsRepository(
        firestore,
        uid,
      ).setCurrentWatchlist(uid, current: const UserSettings());
      final parent = firestore.doc('users/$uid/watchlists/same-id');
      await parent.set({'name': uid, 'createdAt': Timestamp.fromDate(now)});
      await parent.collection('items').doc(media.key).set({
        'type': media.type.name,
        'tmdbId': media.tmdbId,
        'title': uid,
        'addedAt': Timestamp.fromDate(now),
      });
    }

    final seenByB = <String>[];
    void record(String? title) {
      if (title != null && container.read(currentUidProvider) == 'b') {
        seenByB.add(title);
      }
    }

    container.listen(libraryProvider, (_, next) {
      for (final item in next.value ?? const <LibraryEntry>[]) {
        record(item.summary.title);
      }
    });
    container.listen(entry, (_, next) => record(next.value?.summary.title));
    container.listen(
      alertsProvider,
      (_, next) => record(next.value?.firstOrNull?.title),
    );
    container.listen(
      userSettingsProvider,
      (_, next) => record(next.value?.currentWatchlistId),
    );
    container.listen(
      watchlistsProvider,
      (_, next) => record(next.value?.firstOrNull?.name),
    );
    container.listen(
      items,
      (_, next) => record(next.value?.firstOrNull?.title),
    );

    expect(container.read(libraryProvider).value, isEmpty);
    expect(container.read(entry).value, isNull);
    expect(container.read(watchlistsProvider).value, isEmpty);
    expect(container.read(items).value, isEmpty);
    expect(container.read(alertsProvider).value, isEmpty);
    expect(container.read(userSettingsProvider).value, const UserSettings());
    expect(firestoreReads, 0);

    for (final (user, uid) in [(a, 'a'), (b, 'b')]) {
      auth.add(user);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(libraryProvider).requireValue.single.summary.title,
        uid,
      );
      expect(container.read(entry).requireValue?.summary.title, uid);
      expect(container.read(watchlistsProvider).requireValue.single.name, uid);
      expect(container.read(items).requireValue.single.title, uid);
      expect(container.read(alertsProvider).requireValue.single.title, uid);
      expect(
        container.read(userSettingsProvider).requireValue.currentWatchlistId,
        uid,
      );
    }
    expect(seenByB, isNotEmpty);
    expect(seenByB, everyElement('b'));

    auth.add(null);
    await Future<void>.delayed(Duration.zero);
    await container.pump();
    expect(container.read(libraryRepositoryProvider), isNull);
    expect(container.read(libraryProvider).requireValue, isEmpty);
    expect(container.read(items).requireValue, isEmpty);
    expect(
      container.read(userSettingsProvider).requireValue,
      const UserSettings(),
    );
  });
}
