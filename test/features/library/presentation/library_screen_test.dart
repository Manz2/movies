import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/library/presentation/library_cover_grid.dart';
import 'package:movies/features/library/presentation/library_list_view.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/features/settings/application/user_settings_providers.dart';
import 'package:movies/features/settings/domain/user_settings.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/l10n/app_localizations_de.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prefs extends Mock implements SharedPreferencesWithCache {}

class _SilentLogger implements AppLogger {
  @override
  void info(String message) {}

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {}

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) {}
}

/// Fake-Repository mit lokalem Stream (Latency Compensation) und steuerbaren,
/// bewusst offenen Schreib-Futures.
class _PendingWriteLibraryRepository implements LibraryRepository {
  _PendingWriteLibraryRepository(
    List<LibraryEntry> initial, {
    this.deferLocalSnapshot = false,
  }) : _entries = [...initial];

  final List<LibraryEntry> _entries;
  final bool deferLocalSnapshot;
  final _controller = StreamController<List<LibraryEntry>>.broadcast();
  final deletedRefs = <MediaRef>[];
  final restoredEntries = <LibraryEntry>[];
  final deleteCompleters = <Completer<void>>[];
  final putCompleters = <Completer<void>>[];
  Failure? watchError;
  var watchAllCalls = 0;

  void emitCurrent() => _controller.add(List<LibraryEntry>.unmodifiable(_entries));

  void emitError(Failure failure) => _controller.addError(failure);

  void restoreLocally(LibraryEntry entry) {
    _entries.removeWhere((item) => item.ref == entry.ref);
    _entries.add(entry);
    emitCurrent();
  }

  @override
  Stream<List<LibraryEntry>> watchAll() async* {
    watchAllCalls++;
    if (watchError case final failure?) {
      yield* Stream<List<LibraryEntry>>.error(failure);
      return;
    }
    yield List<LibraryEntry>.unmodifiable(_entries);
    yield* _controller.stream;
  }

  @override
  Stream<LibraryEntry?> watchEntry(MediaRef ref) => watchAll().map(
    (items) => items.where((item) => item.ref == ref).firstOrNull,
  );

  @override
  Future<void> delete(MediaRef ref) {
    deletedRefs.add(ref);
    if (!deferLocalSnapshot) {
      _entries.removeWhere((item) => item.ref == ref);
      emitCurrent();
    }
    final completer = Completer<void>();
    deleteCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> put(LibraryEntry entry) {
    restoredEntries.add(entry);
    if (!deferLocalSnapshot) {
      _entries.removeWhere((item) => item.ref == entry.ref);
      _entries.add(entry);
      emitCurrent();
    }
    final completer = Completer<void>();
    putCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> rate(MediaRef ref, double rating) async {}

  @override
  Future<void> updateSummary(MediaRef ref, TitleSummary summary) async {}

  Future<void> dispose() => _controller.close();
}

LibraryEntry _entry({
  required int id,
  required String title,
  MediaType type = MediaType.movie,
  String? posterPath,
  int? year,
  int? runtimeMinutes,
  String? fsk,
  double privateRating = 4.0,
  List<int> genreIds = const [],
  DateTime? addedAt,
  DateTime? tmdbFetchedAt,
}) {
  final added = addedAt ?? DateTime.utc(2025, 1, id);
  return LibraryEntry(
    ref: MediaRef(type: type, tmdbId: id),
    privateRating: privateRating,
    addedAt: added,
    updatedAt: added,
    summary: TitleSummary(
      title: title,
      posterPath: posterPath,
      year: year,
      runtimeMinutes: runtimeMinutes,
      genreIds: genreIds,
      fsk: fsk,
      voteAverage: 7.5,
      tmdbFetchedAt: tmdbFetchedAt,
    ),
  );
}

void main() {
  final l10n = AppLocalizationsDe();
  late _Prefs prefs;
  late Map<String, Object> prefValues;

  setUp(() {
    prefs = _Prefs();
    prefValues = {};
    when(() => prefs.getString(any())).thenAnswer(
      (call) => prefValues[call.positionalArguments.single as String] as String?,
    );
    when(() => prefs.getDouble(any())).thenAnswer(
      (call) => prefValues[call.positionalArguments.single as String] as double?,
    );
    when(() => prefs.setString(any(), any())).thenAnswer((call) async {
      prefValues[call.positionalArguments[0] as String] =
          call.positionalArguments[1] as String;
    });
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required Stream<AuthUser?> authStream,
    required Map<String, LibraryRepository> repositories,
    AsyncValue<UserSettings> settings = const AsyncData(UserSettings()),
  }) => tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        authStateProvider.overrideWith((ref) => authStream),
        sharedPreferencesProvider.overrideWithValue(prefs),
        appLoggerProvider.overrideWithValue(_SilentLogger()),
        userSettingsProvider.overrideWithValue(settings),
        libraryRepositoryProvider.overrideWith(
          (ref) => repositories[ref.watch(currentUidProvider)],
        ),
      ],
      child: const MaterialApp(
        locale: Locale('de'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: LibraryScreen(),
      ),
    ),
  );

  testWidgets('toggles between lazy list (w185) and cover grid (w342) and persists mode', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repo = _PendingWriteLibraryRepository([
      _entry(
        id: 268,
        title: 'Batman',
        posterPath: '/batman.jpg',
        year: 1989,
        runtimeMinutes: 126,
        fsk: '12',
      ),
      _entry(
        id: 1399,
        type: MediaType.tv,
        title: 'Migrated Series',
        // Missing posterPath, year, runtimeMinutes, fsk, tmdbFetchedAt.
      ),
    ]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });

    await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();

    expect(find.byType(LibraryListView), findsOneWidget);
    expect(find.byType(LibraryCoverGrid), findsNothing);
    expect(find.text(l10n.libraryTotalCount(2)), findsOneWidget);
    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Migrated Series'), findsOneWidget);

    final listImage = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage).first,
    );
    expect(listImage.imageUrl, 'https://image.tmdb.org/t/p/w185/batman.jpg');
    expect(listImage.memCacheWidth, isNotNull);

    // Switch to cover grid.
    await tester.tap(find.byTooltip(l10n.librarySwitchToCoverView));
    await tester.pumpAndSettle();

    expect(find.byType(LibraryCoverGrid), findsOneWidget);
    expect(find.byType(LibraryListView), findsNothing);
    expect(
      prefValues[DeviceSettingsKeys.libraryViewMode],
      LibraryViewMode.cover.name,
    );
    final coverImage = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage).first,
    );
    expect(coverImage.imageUrl, 'https://image.tmdb.org/t/p/w342/batman.jpg');
    expect(coverImage.memCacheWidth, isNotNull);

    // Switch back to list view.
    await tester.tap(find.byTooltip(l10n.librarySwitchToListView));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryListView), findsOneWidget);
    expect(
      prefValues[DeviceSettingsKeys.libraryViewMode],
      LibraryViewMode.list.name,
    );
  });

  testWidgets('shows empty library, no-matches search state with unfiltered count, and load error with retry', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final emptyRepo = _PendingWriteLibraryRepository(const []);
    addTearDown(() async {
      await auth.close();
      await emptyRepo.dispose();
    });

    await pumpApp(
      tester,
      authStream: auth.stream,
      repositories: {'empty': emptyRepo},
    );
    auth.add(const AuthUser(uid: 'empty', emailVerified: true));
    await tester.pumpAndSettle();

    expect(find.text(l10n.libraryEmptyTitle), findsOneWidget);
    expect(find.text(l10n.libraryTotalCount(0)), findsOneWidget);

    // Populate locally -> search with no hits keeps total count = 1.
    emptyRepo.restoreLocally(_entry(id: 1, title: 'Inception', year: 2010));
    await tester.pumpAndSettle();
    expect(find.text('Inception'), findsOneWidget);
    expect(find.text(l10n.libraryTotalCount(1)), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Matrix');
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryNoMatchesTitle), findsOneWidget);
    expect(find.text(l10n.libraryTotalCount(1)), findsOneWidget);

    await tester.tap(find.text(l10n.libraryResetFilters));
    await tester.pumpAndSettle();
    expect(find.text('Inception'), findsOneWidget);

    // Emit load error -> shows localized error message and retry button.
    emptyRepo.watchError = const Failure.network();
    emptyRepo.emitError(const Failure.network());
    await tester.pumpAndSettle();
    expect(find.text(l10n.libraryLoadErrorTitle), findsOneWidget);
    expect(find.text(l10n.errorNetwork), findsOneWidget);

    emptyRepo.watchError = null;
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();
    expect(find.text('Inception'), findsOneWidget);
  });

  testWidgets(
    'filter sheet filters entries while keeping total count based on full source list',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final repo = _PendingWriteLibraryRepository([
        _entry(
          id: 268,
          title: 'Batman',
          type: MediaType.movie,
          year: 1989,
          fsk: '12',
          genreIds: const [28, 14],
        ),
        _entry(
          id: 1399,
          title: 'Game of Thrones',
          type: MediaType.tv,
          year: 2011,
          fsk: '16',
          genreIds: const [18, 10765],
        ),
      ]);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      expect(find.text(l10n.libraryTotalCount(2)), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.libraryOpenFilters));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.libraryMediaTypeTvPlural));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryFilterApply));
      await tester.pumpAndSettle();

      expect(find.text('Game of Thrones'), findsOneWidget);
      expect(find.text('Batman'), findsNothing);
      // Total count still reflects the full unmodified library.
      expect(find.text(l10n.libraryTotalCount(2)), findsOneWidget);
    },
  );

  testWidgets(
    'swipe-to-delete and undo work while write futures remain open and surface async failures',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final batman = _entry(
        id: 268,
        title: 'Batman',
        privateRating: 4.5,
        addedAt: DateTime.utc(2024, 6, 1),
        year: 1989,
        runtimeMinutes: 126,
        fsk: '12',
        genreIds: const [14, 28],
      );
      final repo = _PendingWriteLibraryRepository([batman]);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      // Swipe to delete.
      await tester.drag(find.text('Batman'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(repo.deletedRefs, [batman.ref]);
      expect(repo.deleteCompleters.single.isCompleted, isFalse);
      expect(find.text('Batman'), findsNothing);
      expect(find.text(l10n.libraryDeletedMessage('Batman')), findsOneWidget);
      expect(find.text(l10n.libraryUndo), findsOneWidget);

      // Tap Undo while delete write Future is STILL open!
      await tester.tap(find.text(l10n.libraryUndo));
      await tester.pumpAndSettle();

      expect(repo.restoredEntries, [batman]);
      expect(repo.putCompleters.single.isCompleted, isFalse);
      expect(find.text('Batman'), findsOneWidget);

      // When the pending put future later fails asynchronously, show localized Failure.
      repo.putCompleters.single.completeError(const Failure.permission());
      await tester.pumpAndSettle();
      expect(find.text(l10n.errorPermission), findsOneWidget);
    },
  );

  testWidgets(
    'UID switch with an open undo hides undo and never writes to the newly active account',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final entryA = _entry(id: 268, title: 'User A Batman', year: 1989);
      final entryB = _entry(id: 155, title: 'User B Knight', year: 2008);
      final repoA = _PendingWriteLibraryRepository([entryA]);
      final repoB = _PendingWriteLibraryRepository([entryB]);
      addTearDown(() async {
        await auth.close();
        await repoA.dispose();
        await repoB.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repoA, 'b': repoB},
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      // Swipe to delete in account A (write future remains open).
      await tester.drag(find.text('User A Batman'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(repoA.deleteCompleters.single.isCompleted, isFalse);
      expect(find.text(l10n.libraryUndo), findsOneWidget);

      // Capture the SnackBarAction callback before switching UIDs to simulate
      // a late tap racing with account switch.
      final undoAction = tester.widget<SnackBarAction>(
        find.byType(SnackBarAction),
      );

      // Switch to account B while Undo is open.
      auth.add(const AuthUser(uid: 'b', emailVerified: true));
      await tester.pumpAndSettle();

      expect(find.text('User B Knight'), findsOneWidget);
      expect(find.text('User A Batman'), findsNothing);
      expect(find.text(l10n.libraryUndo), findsNothing);

      // Even invoking the captured Undo callback must not write to B (or A).
      undoAction.onPressed();
      await tester.pumpAndSettle();
      expect(repoB.restoredEntries, isEmpty);
      expect(repoA.restoredEntries, isEmpty);

      // Sign-out with an open Undo in account B also cancels Undo safely.
      await tester.drag(find.text('User B Knight'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryUndo), findsOneWidget);
      final undoB = tester.widget<SnackBarAction>(find.byType(SnackBarAction));

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryUndo), findsNothing);
      undoB.onPressed();
      await tester.pumpAndSettle();
      expect(repoB.restoredEntries, isEmpty);
    },
  );

  testWidgets(
    'delayed local snapshot after swipe survives rebuilds and handles undo and async write failure',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final batman = _entry(id: 268, title: 'Batman', year: 1989);
      final inception = _entry(id: 27205, title: 'Inception', year: 2010);
      final repo = _PendingWriteLibraryRepository(
        [batman, inception],
        deferLocalSnapshot: true,
      );
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      // Swipe Batman away: write future stays open AND no local snapshot arrives yet.
      await tester.drag(find.text('Batman'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(repo.deletedRefs, [batman.ref]);
      expect(repo.deleteCompleters.single.isCompleted, isFalse);
      expect(find.text('Batman'), findsNothing);
      expect(find.text('Inception'), findsOneWidget);

      // Trigger rebuilds via search before any local snapshot arrives.
      await tester.enterText(find.byType(TextField), 'Inc');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Batman'), findsNothing);
      expect(find.text('Inception'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Batman'), findsNothing);

      // Undo while both the snapshot and delete future are still pending.
      await tester.tap(find.text(l10n.libraryUndo));
      await tester.pumpAndSettle();
      expect(repo.restoredEntries, [batman]);
      expect(find.text('Batman'), findsOneWidget);

      // Swipe again and fail the delayed delete future -> entry reappears with error.
      await tester.drag(find.text('Batman'), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('Batman'), findsNothing);

      await tester.enterText(find.byType(TextField), 'Bat');
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Batman'), findsNothing);

      repo.deleteCompleters.last.completeError(const Failure.permission());
      await tester.pumpAndSettle();
      expect(find.text('Batman'), findsOneWidget);
      expect(find.text(l10n.errorPermission), findsOneWidget);
    },
  );

  testWidgets(
    'filter sheet disables saving default sort while user settings are unavailable',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final repo = _PendingWriteLibraryRepository([
        _entry(id: 268, title: 'Batman', year: 1989),
      ]);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
        settings: const AsyncLoading(),
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(l10n.libraryOpenFilters));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(l10n.librarySortSaveDefault),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      final saveButton = tester.widget<OutlinedButton>(
        find.ancestor(
          of: find.text(l10n.librarySortSaveDefault),
          matching: find.byType(OutlinedButton),
        ),
      );
      expect(saveButton.onPressed, isNull);
      expect(find.text(l10n.librarySortDefaultLoading), findsOneWidget);
      expect(find.text(l10n.librarySortDefaultSaved), findsNothing);
    },
  );
}
