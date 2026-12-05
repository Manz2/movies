import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/settings/application/user_settings_providers.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';
import 'package:movies/features/watchlists/application/watchlist_actions.dart';
import 'package:movies/features/watchlists/application/watchlist_providers.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/features/watchlists/domain/watchlist.dart';

import '../../../helpers/offline_firestore.dart';

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _SilentLogger implements AppLogger {
  final warnings = <String>[];
  final errors = <Object>[];

  @override
  void info(String message) {}

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {
    warnings.add(message);
  }

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) {
    errors.add(error);
  }
}

WatchlistItem _sampleItem({
  required int id,
  required String title,
  MediaType type = MediaType.movie,
  DateTime? addedAt,
}) => WatchlistItem(
  ref: MediaRef(type: type, tmdbId: id),
  title: title,
  posterPath: '/poster_$id.jpg',
  addedAt: addedAt ?? DateTime.utc(2026, 1, id),
);

Future<void> _settle(ProviderContainer container) async {
  await Future<void>.delayed(Duration.zero);
  await container.pump();
  await Future<void>.delayed(Duration.zero);
}

void main() {
  setUpAll(() {
    registerFallbackValue(const MediaRef(type: MediaType.movie, tmdbId: 1));
    registerFallbackValue(_sampleItem(id: 1, title: 'Fallback'));
  });

  test(
    'activeWatchlist uses currentWatchlistId, respects requestedId, and falls back to first list',
    () async {
      final firestore = OfflineFirestore();
      final repo = WatchlistRepository(firestore, 'a');
      final first = await repo.create(
        'Erste Liste',
        DateTime.utc(2026, 1, 1).toLocal(),
      );
      final second = await repo.create(
        'Zweite Liste',
        DateTime.utc(2026, 1, 2).toLocal(),
      );

      final container = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('a'),
        ],
      );
      container.listen(activeWatchlistProvider(), (_, _) {});
      container.listen(activeWatchlistProvider(requestedId: second.id), (_, _) {});
      container.listen(userSettingsProvider, (_, _) {});
      await _settle(container);

      // Without currentWatchlistId, falls back to the first watchlist.
      expect(container.read(activeWatchlistProvider()).requireValue, first);
      // Direct requestedId selects that watchlist.
      expect(
        container
            .read(activeWatchlistProvider(requestedId: second.id))
            .requireValue,
        second,
      );

      // Setting currentWatchlistId to second selects second by default.
      await UserSettingsRepository(firestore, 'a').setCurrentWatchlist(
        second.id,
        current: const UserSettings(),
      );
      await _settle(container);
      expect(container.read(activeWatchlistProvider()).requireValue, second);

      // Pointing currentWatchlistId to a deleted/non-existent ID falls back to first.
      await UserSettingsRepository(firestore, 'a').setCurrentWatchlist(
        'deleted-id',
        current: const UserSettings(),
      );
      await _settle(container);
      expect(container.read(activeWatchlistProvider()).requireValue, first);
    },
  );

  test(
    'create, rename, and delete update watchlists and advance currentWatchlistId while preserving former sort fields',
    () async {
      final firestore = OfflineFirestore();
      await firestore.doc('users/a').set({
        'settings': {
          'defaultSort': 'year',
          'ascending': true,
          'currentWatchlistId': null,
        },
      });
      var now = DateTime.utc(2026, 3, 1, 10);

      final container = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('a'),
          clockProvider.overrideWithValue(Clock(() => now)),
        ],
      );
      container.listen(visibleWatchlistsProvider, (_, _) {});
      container.listen(activeWatchlistProvider(), (_, _) {});
      container.listen(userSettingsProvider, (_, _) {});
      container.listen(watchlistActionsProvider, (_, _) {});
      await _settle(container);

      final actions = container.read(watchlistActionsProvider.notifier);

      // Whitespace-only names are rejected.
      expect(actions.createWatchlist('   '), isFalse);

      // Create first watchlist (trimmed, uses clockProvider, becomes active).
      expect(actions.createWatchlist('  Kinoabende  '), isTrue);
      await _settle(container);

      final listsAfterFirst = container
          .read(visibleWatchlistsProvider)
          .requireValue;
      expect(listsAfterFirst, hasLength(1));
      final first = listsAfterFirst.single;
      expect(first.name, 'Kinoabende');
      expect(first.createdAt.toUtc(), now);
      expect(container.read(activeWatchlistProvider()).requireValue, first);
      expect(
        container.read(userSettingsProvider).requireValue,
        UserSettings(currentWatchlistId: first.id),
      );

      // Create second watchlist; it becomes active.
      now = DateTime.utc(2026, 3, 2, 12);
      expect(actions.createWatchlist('Serien'), isTrue);
      await _settle(container);

      final listsAfterSecond = container
          .read(visibleWatchlistsProvider)
          .requireValue;
      expect(listsAfterSecond, hasLength(2));
      final second = listsAfterSecond[1];
      expect(container.read(activeWatchlistProvider()).requireValue, second);
      expect(
        container.read(userSettingsProvider).requireValue.currentWatchlistId,
        second.id,
      );

      // Rename second watchlist (whitespace ignored, valid trimmed).
      expect(actions.renameWatchlist(second.id, '   '), isFalse);
      expect(actions.renameWatchlist(second.id, '  Serien 2026  '), isTrue);
      await _settle(container);
      expect(
        container.read(activeWatchlistProvider()).requireValue?.name,
        'Serien 2026',
      );

      // Delete active second watchlist -> currentWatchlistId advances to first.
      actions.deleteWatchlist(
        second.copyWith(name: 'Serien 2026'),
        activeWatchlistId: second.id,
      );
      await _settle(container);

      expect(container.read(visibleWatchlistsProvider).requireValue, [first]);
      expect(container.read(activeWatchlistProvider()).requireValue, first);
      expect(
        container.read(userSettingsProvider).requireValue,
        UserSettings(currentWatchlistId: first.id),
      );

      // Delete last remaining watchlist -> currentWatchlistId resets to null.
      actions.deleteWatchlist(first, activeWatchlistId: first.id);
      await _settle(container);

      expect(container.read(visibleWatchlistsProvider).requireValue, isEmpty);
      expect(container.read(activeWatchlistProvider()).requireValue, isNull);
      expect(
        container.read(userSettingsProvider).requireValue,
        const UserSettings(),
      );
      // The former sort fields stay in the document (ADR-0020).
      expect((await firestore.doc('users/a').get()).data(), {
        'settings': {
          'defaultSort': 'year',
          'ascending': true,
          'currentWatchlistId': null,
        },
      });
    },
  );

  test(
    'removeItem and undo work offline with open write futures and roll back on failure',
    () async {
      final repo = _MockWatchlistRepository();
      final logger = _SilentLogger();
      final itemsController = StreamController<List<WatchlistItem>>.broadcast();
      addTearDown(itemsController.close);

      final item1 = _sampleItem(id: 268, title: 'Batman');
      final item2 = _sampleItem(id: 1399, title: 'Game of Thrones', type: MediaType.tv);
      final remove1 = Completer<void>();
      final put1 = Completer<void>();
      final remove2 = Completer<void>();

      when(repo.watchAll).thenAnswer(
        (_) => Stream.value([
          Watchlist(id: 'wl-1', name: 'Favoriten', createdAt: DateTime.utc(2026)),
        ]),
      );
      when(() => repo.watchItems('wl-1')).thenAnswer((_) async* {
        yield [item1, item2];
        yield* itemsController.stream;
      });
      when(() => repo.removeItem('wl-1', item1.ref)).thenAnswer((_) => remove1.future);
      when(() => repo.putItem('wl-1', item1)).thenAnswer((_) => put1.future);
      when(() => repo.removeItem('wl-1', item2.ref)).thenAnswer((_) => remove2.future);

      final container = ProviderContainer.test(
        overrides: [
          currentUidProvider.overrideWithValue('a'),
          appLoggerProvider.overrideWithValue(logger),
          watchlistRepositoryProvider.overrideWithValue(repo),
        ],
      );
      container.listen(visibleWatchlistItemsProvider('wl-1'), (_, _) {});
      container.listen(watchlistActionsProvider, (_, _) {});
      await _settle(container);

      expect(
        container.read(visibleWatchlistItemsProvider('wl-1')).requireValue,
        hasLength(2),
      );

      // Remove item1 while its write future stays open (offline).
      container.read(watchlistActionsProvider.notifier).removeItem('wl-1', item1);
      expect(
        container.read(visibleWatchlistItemsProvider('wl-1')).requireValue,
        [item2],
      );
      final undo = container.read(watchlistActionsProvider).pendingUndo!;
      expect(undo.uid, 'a');
      expect(undo.watchlistId, 'wl-1');
      expect(undo.item, item1);

      // Undo immediately restores item1 and calls putItem while remove1 is still open.
      container.read(watchlistActionsProvider.notifier).undoRemoveItem(undo);
      expect(
        container.read(visibleWatchlistItemsProvider('wl-1')).requireValue,
        hasLength(2),
      );
      expect(container.read(watchlistActionsProvider).pendingUndo, isNull);
      verify(() => repo.putItem('wl-1', item1)).called(1);

      // Remove item2, then fail its write future -> rolls back hiding and reports Failure.
      container.read(watchlistActionsProvider.notifier).removeItem('wl-1', item2);
      expect(
        container.read(visibleWatchlistItemsProvider('wl-1')).requireValue,
        [item1],
      );
      remove2.completeError(const Failure.permission());
      await _settle(container);

      expect(
        container.read(visibleWatchlistItemsProvider('wl-1')).requireValue,
        hasLength(2),
      );
      expect(container.read(watchlistActionsProvider).pendingUndo, isNull);
      expect(
        container.read(watchlistActionsProvider).lastError?.failure,
        const Failure.permission(),
      );
      expect(logger.warnings, isNotEmpty);
    },
  );

  test(
    'UID switch A -> B discards open undo, blocks cross-UID writes and errors, and isolates watchlists',
    () async {
      final firestore = FakeFirebaseFirestore();
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      const userA = AuthUser(uid: 'a', emailVerified: true);
      const userB = AuthUser(uid: 'b', emailVerified: true);

      final repoA = WatchlistRepository(firestore, 'a');
      final repoB = WatchlistRepository(firestore, 'b');
      final listA = await repoA.create(
        'Liste A',
        DateTime.utc(2026, 1, 1).toLocal(),
      );
      final listB = await repoB.create(
        'Liste B',
        DateTime.utc(2026, 1, 1).toLocal(),
      );
      final itemA = _sampleItem(id: 10, title: 'Film A');
      final itemB = _sampleItem(id: 20, title: 'Film B');
      await repoA.putItem(listA.id, itemA);
      await repoB.putItem(listB.id, itemB);

      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          firestoreProvider.overrideWithValue(firestore),
        ],
      );
      container.listen(visibleWatchlistsProvider, (_, _) {});
      container.listen(activeWatchlistProvider(), (_, _) {});
      container.listen(watchlistActionsProvider, (_, _) {});

      auth.add(userA);
      await _settle(container);
      expect(container.read(visibleWatchlistsProvider).requireValue, [listA]);

      container
          .read(watchlistActionsProvider.notifier)
          .removeItem(listA.id, itemA);
      final undoFromA = container.read(watchlistActionsProvider).pendingUndo!;
      expect(undoFromA.uid, 'a');

      // Switch directly to B.
      auth.add(userB);
      await _settle(container);

      expect(container.read(watchlistActionsProvider).pendingUndo, isNull);
      expect(container.read(visibleWatchlistsProvider).requireValue, [listB]);
      expect(container.read(activeWatchlistProvider()).requireValue, listB);

      // Stale undo from A must never write to B.
      container.read(watchlistActionsProvider.notifier).undoRemoveItem(undoFromA);
      await _settle(container);
      expect(
        (await firestore
                .doc('users/b/watchlists/${listA.id}/items/${itemA.ref.key}')
                .get())
            .exists,
        isFalse,
      );

      // Sign out resets everything.
      auth.add(null);
      await _settle(container);
      expect(container.read(visibleWatchlistsProvider).requireValue, isEmpty);
      expect(container.read(activeWatchlistProvider()).requireValue, isNull);
    },
  );

  test(
    'changing accounts invalidates watchlist undo and prevents restoration',
    () async {
      final firestore = OfflineFirestore();
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      final repo = WatchlistRepository(firestore, 'a');
      final list = await repo.create('Liste A', DateTime.utc(2026));
      final item = _sampleItem(
        id: 1,
        title: 'Film A',
        addedAt: DateTime.utc(2026).toLocal(),
      );
      await repo.putItem(list.id, item);
      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((_) => auth.stream),
          firestoreProvider.overrideWithValue(firestore),
        ],
      );
      container.listen(watchlistActionsProvider, (_, _) {});
      container.listen(visibleWatchlistItemsProvider(list.id), (_, _) {});
      container.listen(userSettingsProvider, (_, _) {});

      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await _settle(container);
      container
          .read(watchlistActionsProvider.notifier)
          .deleteWatchlistWithUndo(list);
      final undo = container.read(watchlistActionsProvider).pendingDeleteUndo!;
      expect(undo.items, [item]);

      auth.add(const AuthUser(uid: 'b', emailVerified: true));
      await _settle(container);
      expect(
        container.read(watchlistActionsProvider).pendingDeleteUndo,
        isNull,
      );
      container
          .read(watchlistActionsProvider.notifier)
          .undoDeleteWatchlist(undo);
      await _settle(container);

      expect(await repo.watchAll().first, isEmpty);
      expect(
        await WatchlistRepository(firestore, 'b').watchAll().first,
        isEmpty,
      );
      expect(
        container.read(userSettingsProvider).requireValue.currentWatchlistId,
        isNull,
      );
    },
  );

  test(
    'async write failure from UID A after switching to UID B is not surfaced to B',
    () async {
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      final repoA = _MockWatchlistRepository();
      final repoB = _MockWatchlistRepository();
      final logger = _SilentLogger();
      final removeA = Completer<void>();
      final itemA = _sampleItem(id: 99, title: 'Offline Film');

      when(repoA.watchAll).thenAnswer((_) => Stream.value(const []));
      when(repoB.watchAll).thenAnswer((_) => Stream.value(const []));
      when(
        () => repoA.removeItem('wl-a', itemA.ref),
      ).thenAnswer((_) => removeA.future);

      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          appLoggerProvider.overrideWithValue(logger),
          watchlistRepositoryProvider.overrideWith(
            (ref) => switch (ref.watch(currentUidProvider)) {
              'a' => repoA,
              'b' => repoB,
              _ => null,
            },
          ),
        ],
      );
      container.listen(watchlistActionsProvider, (_, _) {});

      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await _settle(container);

      container.read(watchlistActionsProvider.notifier).removeItem('wl-a', itemA);
      final undoA = container.read(watchlistActionsProvider).pendingUndo!;

      // Switch to B while A's write is still pending.
      auth.add(const AuthUser(uid: 'b', emailVerified: true));
      await _settle(container);

      // Stale undo from A must not touch repoB.
      container.read(watchlistActionsProvider.notifier).undoRemoveItem(undoA);
      verifyNever(() => repoB.putItem(any(), any()));

      // Failing A's write must not surface an error to B.
      removeA.completeError(const Failure.network());
      await _settle(container);
      expect(container.read(watchlistActionsProvider).lastError, isNull);
      expect(logger.warnings, isNotEmpty);
    },
  );
}
