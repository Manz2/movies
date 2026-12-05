import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/application/library_actions.dart';
import 'package:movies/features/library/application/library_filter_providers.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/settings/application/user_settings_providers.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';

import '../../../helpers/offline_firestore.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository {}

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

LibraryEntry _sampleEntry({
  required int id,
  required String title,
  MediaType type = MediaType.movie,
  double privateRating = 4,
  DateTime? addedAt,
  int? year,
}) {
  final added = addedAt ?? DateTime.utc(2025, 1, id);
  return LibraryEntry(
    ref: MediaRef(type: type, tmdbId: id),
    privateRating: privateRating,
    addedAt: added,
    updatedAt: added,
    summary: TitleSummary(title: title, year: year),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const MediaRef(type: MediaType.movie, tmdbId: 1));
    registerFallbackValue(_sampleEntry(id: 1, title: 'Fallback'));
  });

  test(
    'derives filtered list, keeps total count unfiltered, respects UserSettings default sort',
    () async {
      final firestore = FakeFirebaseFirestore();
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      const userA = AuthUser(uid: 'a', emailVerified: true);

      final repoA = LibraryRepository(firestore, 'a');
      await repoA.put(_sampleEntry(id: 1, title: 'Zorro', year: 1998));
      await repoA.put(_sampleEntry(id: 2, title: 'Alien', year: 1979));
      await repoA.put(
        _sampleEntry(
          id: 3,
          type: MediaType.tv,
          title: 'Dark',
          // Missing year (migrated entry).
        ),
      );
      await UserSettingsRepository(firestore, 'a').setSort(
        SortOption.title,
        ascending: true,
        current: const UserSettings(),
      );

      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          firestoreProvider.overrideWithValue(firestore),
        ],
      );
      container.listen(filteredLibraryProvider, (_, _) {});
      container.listen(libraryTotalCountProvider, (_, _) {});

      auth.add(userA);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(libraryTotalCountProvider), 3);
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Alien', 'Dark', 'Zorro'],
      );

      // Search narrows filtered list, total count stays at 3.
      container.read(libraryFilterProvider.notifier).setSearchQuery('alien');
      expect(container.read(libraryTotalCountProvider), 3);
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Alien'],
      );

      // Changing search queries the full source list again.
      container.read(libraryFilterProvider.notifier).setSearchQuery('dark');
      expect(container.read(libraryTotalCountProvider), 3);
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Dark'],
      );

      // Explicit sort override takes precedence over UserSettings until reset.
      container.read(libraryFilterProvider.notifier)
        ..clearSearch()
        ..setSortOption(SortOption.year)
        ..setAscending(false);
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Zorro', 'Alien', 'Dark'],
      );

      container.read(libraryFilterProvider.notifier).resetFilters();
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Alien', 'Dark', 'Zorro'],
      );
    },
  );

  test(
    'resets library data, filters, total count, and pending undo across UID switch and logout',
    () async {
      final firestore = FakeFirebaseFirestore();
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      const userA = AuthUser(uid: 'a', emailVerified: true);
      const userB = AuthUser(uid: 'b', emailVerified: true);

      final entryA = _sampleEntry(id: 1, title: 'Account A Film');
      final entryB = _sampleEntry(id: 2, title: 'Account B Film');
      await LibraryRepository(firestore, 'a').put(entryA);
      await LibraryRepository(firestore, 'b').put(entryB);

      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          firestoreProvider.overrideWithValue(firestore),
        ],
      );
      container.listen(filteredLibraryProvider, (_, _) {});
      container.listen(libraryActionsProvider, (_, _) {});

      auth.add(userA);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      await Future<void>.delayed(Duration.zero);

      container.read(libraryFilterProvider.notifier)
        ..setSearchQuery('Account A')
        ..setMediaType(MediaType.movie);
      expect(container.read(libraryFilterProvider).hasActiveCriteria, isTrue);

      // Start delete for user A so an Undo token is open.
      container.read(libraryActionsProvider.notifier).deleteEntry(entryA);
      final undoFromA = container.read(libraryActionsProvider).pendingUndo!;
      expect(undoFromA.uid, 'a');

      // Switch directly to user B.
      auth.add(userB);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      await Future<void>.delayed(Duration.zero);

      expect(container.read(libraryFilterProvider).hasActiveCriteria, isFalse);
      expect(container.read(libraryActionsProvider).pendingUndo, isNull);
      expect(container.read(libraryTotalCountProvider), 1);
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Account B Film'],
      );

      // Calling undoDelete with A's token while B is active must not write to B.
      container.read(libraryActionsProvider.notifier).undoDelete(undoFromA);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(
        container
            .read(filteredLibraryProvider)
            .requireValue
            .map((e) => e.summary.title),
        ['Account B Film'],
      );
      expect(
        (await firestore.doc('users/b/library/${entryA.ref.key}').get()).exists,
        isFalse,
      );

      // Sign out resets everything cleanly.
      auth.add(null);
      await Future<void>.delayed(Duration.zero);
      await container.pump();
      expect(container.read(libraryTotalCountProvider), 0);
      expect(container.read(filteredLibraryProvider).requireValue, isEmpty);
    },
  );

  test(
    'handles pending offline write futures, async failures, and blocks cross-UID errors',
    () async {
      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);
      final repoA = _MockLibraryRepository();
      final repoB = _MockLibraryRepository();
      final logger = _SilentLogger();
      final deleteA = Completer<void>();
      final entryA = _sampleEntry(id: 10, title: 'Offline Film');

      when(() => repoA.delete(entryA.ref)).thenAnswer((_) => deleteA.future);

      final container = ProviderContainer.test(
        overrides: [
          authStateProvider.overrideWith((ref) => auth.stream),
          appLoggerProvider.overrideWithValue(logger),
          libraryRepositoryProvider.overrideWith((ref) {
            return switch (ref.watch(currentUidProvider)) {
              'a' => repoA,
              'b' => repoB,
              _ => null,
            };
          }),
        ],
      );
      container.listen(libraryActionsProvider, (_, _) {});

      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await Future<void>.delayed(Duration.zero);

      container.read(libraryActionsProvider.notifier).deleteEntry(entryA);
      final undoA = container.read(libraryActionsProvider).pendingUndo!;

      // Switch to B while A's delete future is still open.
      auth.add(const AuthUser(uid: 'b', emailVerified: true));
      await Future<void>.delayed(Duration.zero);

      // Stale undo from A must never touch repoB.
      container.read(libraryActionsProvider.notifier).undoDelete(undoA);
      verifyNever(() => repoB.put(any()));

      // Failing A's pending write must not show an error to B.
      deleteA.completeError(const Failure.permission());
      await Future<void>.delayed(Duration.zero);
      expect(container.read(libraryActionsProvider).lastError, isNull);
      expect(logger.warnings, isNotEmpty);
    },
  );

  test(
    'saveDefaultSort skips writes without loaded settings and preserves currentWatchlistId offline',
    () async {
      final firestore = OfflineFirestore();
      await firestore.doc('users/a').set({
        'settings': {
          'defaultSort': 'added',
          'ascending': false,
          'currentWatchlistId': 'wl-active',
        },
      });

      // Pending (loading) settings must not overwrite currentWatchlistId.
      final loadingContainer = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('a'),
          userSettingsProvider.overrideWithValue(const AsyncLoading()),
        ],
      );
      loadingContainer.listen(libraryActionsProvider, (_, _) {});
      expect(
        loadingContainer
            .read(libraryActionsProvider.notifier)
            .saveDefaultSort(SortOption.year, ascending: true),
        isFalse,
      );
      await Future<void>.delayed(Duration.zero);
      expect((await firestore.doc('users/a').get()).data(), {
        'settings': {
          'defaultSort': 'added',
          'ascending': false,
          'currentWatchlistId': 'wl-active',
        },
      });

      // Failed settings without value must not overwrite currentWatchlistId.
      final errorContainer = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('a'),
          userSettingsProvider.overrideWithValue(
            const AsyncError(Failure.network(), StackTrace.empty),
          ),
        ],
      );
      errorContainer.listen(libraryActionsProvider, (_, _) {});
      expect(
        errorContainer
            .read(libraryActionsProvider.notifier)
            .saveDefaultSort(SortOption.year, ascending: true),
        isFalse,
      );
      await Future<void>.delayed(Duration.zero);
      expect((await firestore.doc('users/a').get()).data(), {
        'settings': {
          'defaultSort': 'added',
          'ascending': false,
          'currentWatchlistId': 'wl-active',
        },
      });

      // Loaded settings from Firestore save offline and preserve currentWatchlistId.
      final loadedContainer = ProviderContainer.test(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('a'),
        ],
      );
      loadedContainer.listen(userSettingsProvider, (_, _) {});
      loadedContainer.listen(libraryActionsProvider, (_, _) {});
      await Future<void>.delayed(Duration.zero);
      await loadedContainer.pump();

      expect(
        loadedContainer
            .read(libraryActionsProvider.notifier)
            .saveDefaultSort(SortOption.year, ascending: true),
        isTrue,
      );
      await Future<void>.delayed(Duration.zero);

      expect((await firestore.doc('users/a').get()).data(), {
        'settings': {
          'defaultSort': 'year',
          'ascending': true,
          'currentWatchlistId': 'wl-active',
        },
      });
      expect(loadedContainer.read(libraryActionsProvider).lastError, isNull);
    },
  );
}
