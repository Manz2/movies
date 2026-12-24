import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/sort_option.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/l10n/app_localizations_de.dart';
import 'package:movies/shared/widgets/fsk_logo.dart';
import 'package:movies/shared/widgets/poster_title_tile.dart';
import 'package:movies/shared/widgets/undo_poster_tile.dart';

import '../../../helpers/fake_prefs.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

/// Katalog ohne Treffer: Die Bibliothekssuche schwenkt bei null Treffern um.
TmdbClient _emptyCatalog() {
  final client = _MockTmdbClient();
  when(() => client.searchMulti(any())).thenAnswer((_) async => const []);
  return client;
}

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

  void emitCurrent() =>
      _controller.add(List<LibraryEntry>.unmodifiable(_entries));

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
  late FakePrefs prefs;

  setUp(
    () => prefs = FakePrefs()
      // Der Einführungshinweis der KI-Suche gilt als gesehen.
      ..values[DeviceSettingsKeys.alertExplanationSeen] = true,
  );

  Future<void> deleteViaLongPress(WidgetTester tester, String title) async {
    await tester.longPress(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(FilledButton, l10n.libraryDeleteAction),
    );
    // Kein pumpAndSettle: Die Rückgängig-Kachel läuft sonst vollständig ab.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Future<void> pumpApp(
    WidgetTester tester, {
    required Stream<AuthUser?> authStream,
    required Map<String, LibraryRepository> repositories,
    // Handyformat: Im Standardfenster (800×600) liegt der Text der Kacheln
    // außerhalb des Bildschirms.
    Size size = const Size(400, 900),
    TmdbClient? tmdb,
    void Function(MediaRef ref)? onSelectCatalogTitle,
  }) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authStateProvider.overrideWith((ref) => authStream),
          sharedPreferencesProvider.overrideWithValue(prefs),
          appLoggerProvider.overrideWithValue(_SilentLogger()),
          libraryRepositoryProvider.overrideWith(
            (ref) => repositories[ref.watch(currentUidProvider)],
          ),
          if (tmdb != null) tmdbClientProvider.overrideWith((_) async => tmdb),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: LibraryScreen(onSelectCatalogTitle: onSelectCatalogTitle),
        ),
      ),
    );
  }

  testWidgets('shows a grid with two titles per row and w500 posters', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repo = _PendingWriteLibraryRepository([
      _entry(id: 1, title: 'One', posterPath: '/one.jpg', year: 1989),
      _entry(id: 2, title: 'Two'),
      _entry(id: 3, title: 'Three'),
      _entry(id: 4, title: 'Four'),
    ]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });

    await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();

    // Newest first: Four and Three in the first row, Two and One below.
    Offset position(int id) =>
        tester.getTopLeft(find.byKey(ValueKey('movie_$id')));
    expect(position(3).dy, position(4).dy);
    expect(position(2).dy, greaterThan(position(4).dy));
    expect(position(1).dy, position(2).dy);
    expect(position(2).dx, position(4).dx);

    // Das Poster und seine weichgezeichnete Kopie; Titel ohne Poster haben
    // keine.
    final images = tester.widgetList<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(images, hasLength(2));
    for (final image in images) {
      expect(image.imageUrl, 'https://image.tmdb.org/t/p/w500/one.jpg');
      expect(image.memCacheWidth, isNotNull);
    }
    expect(find.byType(ImageFiltered), findsOneWidget);
  });

  for (final scale in [25 / 16, 3.0]) {
    testWidgets('grid does not overflow when narrow at text scale $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final auth = StreamController<AuthUser?>.broadcast();
      final repo = _PendingWriteLibraryRepository([
        _entry(
          id: 1,
          title: 'A very long title that cannot fit',
          year: 1989,
          privateRating: 3.5,
        ),
        _entry(id: 2, title: 'Two', year: 2010),
      ]);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
        size: const Size(320, 640),
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('movie_1')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('header and search hide on scroll down and return on scroll up', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repo = _PendingWriteLibraryRepository([
      for (var id = 1; id <= 28; id++) _entry(id: id, title: 'Title $id'),
    ]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });

    await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();
    final search = find.byType(TextField).hitTestable();
    expect(search, findsOneWidget);
    final count = find.text(l10n.libraryTotalCount(28)).hitTestable();
    final settings = find.byTooltip(l10n.settingsOpenAction).hitTestable();
    expect(count, findsOneWidget);
    expect(find.text(l10n.libraryTitle), findsNothing);
    final countStyle = tester.widget<Text>(count).style;
    final settingsIcon = tester.element(find.byIcon(Icons.settings_outlined));
    expect(countStyle?.fontWeight, FontWeight.normal);
    expect(countStyle?.color, IconTheme.of(settingsIcon).color);
    final searchBounds = tester.getRect(search);
    expect(searchBounds.height, lessThanOrEqualTo(48));
    expect(
      searchBounds.top - tester.getRect(settings).bottom,
      // 12 dp Abstand plus 1,5 dp Rahmen des KI-Rands.
      lessThanOrEqualTo(13.5),
    );

    final grid = find.byType(CustomScrollView);
    await tester.drag(grid, const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(search, findsNothing);
    expect(count, findsNothing);
    expect(settings, findsNothing);

    // A short way up is enough; there is no need to reach the top.
    await tester.drag(grid, const Offset(0, 240));
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(count, findsOneWidget);
    expect(settings, findsOneWidget);
    expect(find.byKey(const ValueKey('movie_28')), findsNothing);

    // Mit Fokus im Suchfeld bleibt der Kopf auch beim Weiterscrollen stehen.
    await tester.tap(search);
    await tester.pump();
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    position.jumpTo(position.pixels + 300);
    await tester.pumpAndSettle();
    expect(search, findsOneWidget);
    expect(count, findsOneWidget);
    expect(settings, findsOneWidget);
  });

  testWidgets('long press asks before deleting', (tester) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final batman = _entry(id: 268, title: 'Batman');
    final repo = _PendingWriteLibraryRepository([batman]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });

    await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();

    // Screen readers get the same action without the gesture.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            (widget.properties.customSemanticsActions?.keys.any(
                  (action) => action.label == l10n.libraryDeleteAction,
                ) ??
                false),
      ),
      findsOneWidget,
    );

    await tester.longPress(find.text('Batman'));
    await tester.pumpAndSettle();
    expect(find.text('Möchtest du „Batman“ wirklich löschen?'), findsOneWidget);

    await tester.tap(find.text(l10n.libraryDeleteCancel));
    await tester.pumpAndSettle();
    expect(repo.deletedRefs, isEmpty);
    expect(find.text('Batman'), findsOneWidget);

    await deleteViaLongPress(tester, 'Batman');
    expect(repo.deletedRefs, [batman.ref]);
    expect(find.text(l10n.libraryUndo), findsOneWidget);
  });

  testWidgets('an account switch closes the delete dialog without deleting', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repoA = _PendingWriteLibraryRepository([
      _entry(id: 268, title: 'User A Batman'),
    ]);
    final repoB = _PendingWriteLibraryRepository([
      _entry(id: 268, title: 'User B Batman'),
    ]);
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
    await tester.longPress(find.text('User A Batman'));
    await tester.pumpAndSettle();

    auth.add(const AuthUser(uid: 'b', emailVerified: true));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(repoA.deletedRefs, isEmpty);
    expect(repoB.deletedRefs, isEmpty);
  });

  testWidgets(
    'shows empty library, no-matches search state with unfiltered count, and load error with retry',
    (tester) async {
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
        tmdb: _emptyCatalog(),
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
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      // Ohne Treffer schwenkt die Suche in den Katalog; Leeren zeigt die
      // Bibliothek wieder.
      expect(find.text('Inception'), findsNothing);
      await tester.enterText(find.byType(TextField), '');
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
    },
  );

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

      await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      expect(find.text(l10n.libraryTotalCount(2)), findsOneWidget);
      await tester.tap(find.byTooltip(l10n.libraryOpenFilters));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l10n.libraryFilterMediaType));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryMediaTypeTvPlural));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryFilterApply));
      await tester.pumpAndSettle();

      expect(find.text('Game of Thrones'), findsOneWidget);
      expect(find.text('Batman'), findsNothing);
      // Die Kopfzeile nennt die Zahl der sichtbaren Titel.
      expect(find.text(l10n.libraryTotalCount(1)), findsOneWidget);
    },
  );

  testWidgets(
    'delete and undo work while write futures remain open and surface async failures',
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

      await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      // Delete.
      await deleteViaLongPress(tester, 'Batman');

      expect(repo.deletedRefs, [batman.ref]);
      expect(repo.deleteCompleters.single.isCompleted, isFalse);
      // The deleted cover turns into an undo tile at the same place.
      expect(find.text(l10n.libraryDeletedTileLabel), findsOneWidget);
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

  group('Umschwenken in den Katalog', () {
    const andor = DiscoverTitle(
      ref: MediaRef(type: MediaType.tv, tmdbId: 83867),
      summary: TitleSummary(title: 'Andor', year: 2022, voteAverage: 8.1),
    );
    late _MockTmdbClient tmdb;
    late StreamController<AuthUser?> auth;
    late _PendingWriteLibraryRepository repo;

    setUp(() {
      tmdb = _MockTmdbClient();
      when(() => tmdb.searchMulti(any()))
          .thenAnswer((_) async => const [andor]);
      auth = StreamController<AuthUser?>.broadcast();
      repo = _PendingWriteLibraryRepository([
        _entry(id: 268, title: 'Batman', year: 1989),
      ]);
    });

    tearDown(() async {
      await auth.close();
      await repo.dispose();
    });

    Future<void> search(WidgetTester tester, String query) async {
      await tester.enterText(find.byType(TextField), query);
      // 300 ms Debounce der Katalogsuche.
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
    }

    Future<void> openLibrary(
      WidgetTester tester, {
      void Function(MediaRef ref)? onSelect,
    }) async {
      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
        tmdb: tmdb,
        onSelectCatalogTitle: onSelect,
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();
    }

    testWidgets('zeigt Katalogtreffer, wenn die Bibliothek nichts findet', (
      tester,
    ) async {
      final selected = <MediaRef>[];
      await openLibrary(tester, onSelect: selected.add);

      await search(tester, 'Andor');

      verify(() => tmdb.searchMulti('Andor')).called(1);
      expect(find.byKey(const ValueKey('tv_83867')), findsOneWidget);
      expect(
        find.text('Nicht in deiner Bibliothek, Treffer aus TMDB'),
        findsOneWidget,
      );
      expect(find.text('Batman'), findsNothing);
      expect(find.text('Andor', skipOffstage: false), findsWidgets);
      expect(find.byIcon(Icons.public), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('tv_83867')));
      expect(selected, [andor.ref]);
    });

    testWidgets('hat keinen Plus-Button mehr, die Suche ersetzt ihn', (
      tester,
    ) async {
      await openLibrary(tester);

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.text(l10n.librarySearchHint), findsOneWidget);
    });

    testWidgets('leere Bibliothek: Suche zeigt sofort Katalogtreffer', (
      tester,
    ) async {
      repo = _PendingWriteLibraryRepository(const []);
      await openLibrary(tester);
      expect(find.byType(TextField), findsOneWidget);

      await search(tester, 'Andor');

      verify(() => tmdb.searchMulti('Andor')).called(1);
      expect(find.byKey(const ValueKey('tv_83867')), findsOneWidget);
    });

    testWidgets(
      'Absenden blendet die Tastatur aus, der Knopf holt sie zurück',
      (tester) async {
        await openLibrary(tester);
        await search(tester, 'Batman');
        final field = find.byType(TextField);
        expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
        expect(find.byTooltip(l10n.librarySearchShowKeyboard), findsNothing);

        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(field).focusNode!.hasFocus, isFalse);

        await tester.tap(find.byTooltip(l10n.librarySearchShowKeyboard));
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
      },
    );

    testWidgets('fragt den Katalog nicht, solange die Bibliothek trifft', (
      tester,
    ) async {
      await openLibrary(tester);

      await search(tester, 'Batman');

      verifyNever(() => tmdb.searchMulti(any()));
      expect(find.byKey(const ValueKey('movie_268')), findsOneWidget);
    });

    testWidgets('Filter ruhen, wenn die Suche nur ohne sie trifft, und kommen '
        'mit leerer Suche zurück', (tester) async {
      await openLibrary(tester);
      await tester.tap(find.byTooltip(l10n.libraryOpenFilters));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryFilterMediaType));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryMediaTypeTvPlural));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.libraryFilterApply));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('movie_268')), findsNothing);

      // Batman ist ein Film: Mit dem Serien-Filter gäbe es keinen Treffer.
      await search(tester, 'Batman');
      expect(find.byKey(const ValueKey('movie_268')), findsOneWidget);
      verifyNever(() => tmdb.searchMulti(any()));

      await tester.enterText(find.byType(TextField), '');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('movie_268')), findsNothing);
    });

    testWidgets('zeigt einen Hinweis, wenn auch der Katalog nichts findet', (
      tester,
    ) async {
      when(() => tmdb.searchMulti(any())).thenAnswer((_) async => const []);
      await openLibrary(tester);

      await search(tester, 'Zzzz');

      expect(find.text(l10n.discoverNoResultsTitle), findsOneWidget);
    });
  });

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

      // Delete in account A (write future remains open).
      await deleteViaLongPress(tester, 'User A Batman');
      expect(repoA.deleteCompleters.single.isCompleted, isFalse);
      expect(find.text(l10n.libraryUndo), findsOneWidget);

      // Capture the undo button callback before switching UIDs to simulate
      // a late tap racing with account switch.
      final undoAction = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, l10n.libraryUndo),
      );

      // Switch to account B while Undo is open.
      auth.add(const AuthUser(uid: 'b', emailVerified: true));
      await tester.pumpAndSettle();

      expect(find.text('User B Knight'), findsOneWidget);
      expect(find.text('User A Batman'), findsNothing);
      expect(find.text(l10n.libraryUndo), findsNothing);

      // Even invoking the captured Undo callback must not write to B (or A).
      undoAction.onPressed!();
      await tester.pumpAndSettle();
      expect(repoB.restoredEntries, isEmpty);
      expect(repoA.restoredEntries, isEmpty);

      // Sign-out with an open Undo in account B also cancels Undo safely.
      await deleteViaLongPress(tester, 'User B Knight');
      expect(find.text(l10n.libraryUndo), findsOneWidget);
      final undoB = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, l10n.libraryUndo),
      );

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.text(l10n.libraryUndo), findsNothing);
      undoB.onPressed!();
      await tester.pumpAndSettle();
      expect(repoB.restoredEntries, isEmpty);
    },
  );

  testWidgets(
    'delayed local snapshot after delete survives rebuilds and handles undo and async write failure',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      final batman = _entry(id: 268, title: 'Batman', year: 1989);
      final inception = _entry(id: 27205, title: 'Inception', year: 2010);
      final repo = _PendingWriteLibraryRepository([
        batman,
        inception,
      ], deferLocalSnapshot: true);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });

      await pumpApp(
        tester,
        authStream: auth.stream,
        repositories: {'a': repo},
        tmdb: _emptyCatalog(),
      );
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      // Delete Batman: write future stays open AND no local snapshot arrives yet.
      await deleteViaLongPress(tester, 'Batman');
      expect(repo.deletedRefs, [batman.ref]);
      expect(repo.deleteCompleters.single.isCompleted, isFalse);
      expect(find.text(l10n.libraryDeletedTileLabel), findsOneWidget);
      expect(find.text('Inception'), findsOneWidget);

      // Trigger rebuilds via search before any local snapshot arrives.
      await tester.enterText(find.byType(TextField), 'Inc');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.text('Inception'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.libraryDeletedTileLabel), findsOneWidget);

      // Undo while both the snapshot and delete future are still pending.
      await tester.tap(find.text(l10n.libraryUndo));
      await tester.pumpAndSettle();
      expect(repo.restoredEntries, [batman]);
      expect(find.text('Batman'), findsOneWidget);

      // Delete again and fail the delayed delete future -> entry reappears with error.
      await deleteViaLongPress(tester, 'Batman');
      expect(find.text(l10n.libraryDeletedTileLabel), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Bat');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);

      repo.deleteCompleters.last.completeError(const Failure.permission());
      await tester.pumpAndSettle();
      expect(find.text('Batman'), findsOneWidget);
      expect(find.text(l10n.errorPermission), findsOneWidget);
    },
  );

  testWidgets(
    'the undo tile takes the place of the deleted cover and expires',
    (tester) async {
      final auth = StreamController<AuthUser?>.broadcast();
      // Standardsortierung: zuletzt hinzugefügt zuerst, also Three, Two, One.
      final repo = _PendingWriteLibraryRepository([
        _entry(id: 1, title: 'One'),
        _entry(id: 2, title: 'Two'),
        _entry(id: 3, title: 'Three'),
      ]);
      addTearDown(() async {
        await auth.close();
        await repo.dispose();
      });
      await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
      auth.add(const AuthUser(uid: 'a', emailVerified: true));
      await tester.pumpAndSettle();

      final cover = find.ancestor(
        of: find.text('Two'),
        matching: find.byType(PosterTitleTile),
      );
      final slot = tester.getRect(cover);

      await deleteViaLongPress(tester, 'Two');

      expect(find.byType(UndoPosterTile), findsOneWidget);
      expect(tester.getRect(find.byType(UndoPosterTile)), slot);
      expect(find.text('Three'), findsOneWidget);
      expect(find.text('One'), findsOneWidget);

      await tester.pump(const Duration(seconds: 7));
      expect(find.byType(UndoPosterTile), findsNothing);
      expect(repo.restoredEntries, isEmpty);
    },
  );

  testWidgets('a failed delete shows a dismissible notice in the content', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repo = _PendingWriteLibraryRepository([
      _entry(id: 268, title: 'Batman'),
    ]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });
    await pumpApp(tester, authStream: auth.stream, repositories: {'a': repo});
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();

    await deleteViaLongPress(tester, 'Batman');
    repo.deleteCompleters.single.completeError(const Failure.permission());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(l10n.errorPermission), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.byTooltip(l10n.noticeDismiss));
    await tester.pump();
    expect(find.text(l10n.errorPermission), findsNothing);
  });

  Future<void> openFilterSheet(
    WidgetTester tester, {
    Size size = const Size(800, 1800),
  }) async {
    final auth = StreamController<AuthUser?>.broadcast();
    final repo = _PendingWriteLibraryRepository([
      _entry(id: 1, title: 'Twelve', fsk: '12', privateRating: 3),
      _entry(id: 2, title: 'Sixteen', fsk: '16', privateRating: 4.5),
    ]);
    addTearDown(() async {
      await auth.close();
      await repo.dispose();
    });
    await pumpApp(
      tester,
      authStream: auth.stream,
      repositories: {'a': repo},
      size: size,
    );
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(l10n.libraryOpenFilters));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  testWidgets('rows expand one at a time and show the chosen value', (
    tester,
  ) async {
    await openFilterSheet(tester);
    expect(find.text(l10n.libraryFilterPrivateRatingMax), findsNothing);

    await tapText(tester, l10n.libraryFilterPrivateRating);
    await tapText(tester, l10n.libraryFilterPrivateRatingMax);
    expect(find.text(l10n.libraryFilterTabWithCount(1)), findsOneWidget);

    await tapText(tester, l10n.libraryFilterRuntime);
    // Die Bewertungszeile ist zu, ihr Wert bleibt sichtbar.
    expect(find.text(l10n.libraryFilterPrivateRatingFrom('3')), findsNothing);
    expect(find.text(l10n.libraryFilterPrivateRatingMax), findsOneWidget);

    await tapText(tester, l10n.libraryFilterReset);
    expect(find.text(l10n.libraryFilterTabWithCount(1)), findsNothing);
  });

  testWidgets('row symbols sit at the right edge of the sheet', (tester) async {
    await openFilterSheet(tester, size: const Size(390, 900));

    final symbols = find.byIcon(Icons.add);
    // Die sechs Zeilen und der FAB der Startseite dahinter.
    final inRows = [
      for (var i = 0; i < symbols.evaluate().length; i++)
        tester.getRect(symbols.at(i)),
    ].where((rect) => rect.width == 20);
    expect(inRows, hasLength(6));
    for (final rect in inRows) {
      expect(rect.right, moreOrLessEquals(390 - 32, epsilon: 1));
    }
  });

  testWidgets('FSK is chosen with logos, colored when active', (tester) async {
    final semantics = tester.ensureSemantics();
    await openFilterSheet(tester);
    await tapText(tester, l10n.libraryFilterFsk);

    FskLogo logo(String rating) => tester.widget<FskLogo>(
      find.byWidgetPredicate((w) => w is FskLogo && w.rating == rating),
    );
    expect(find.byType(FskLogo), findsNWidgets(5));
    expect(logo('12').active, isFalse);

    await tester.tap(find.bySemanticsLabel(l10n.libraryFskBadge('12')).last);
    await tester.pumpAndSettle();
    expect(logo('12').active, isTrue);
    expect(logo('16').active, isFalse);

    await tapText(tester, l10n.libraryFilterApply);
    expect(find.text('Twelve'), findsOneWidget);
    expect(find.text('Sixteen'), findsNothing);
    semantics.dispose();
  });

  testWidgets('a minimum rating filters the library', (tester) async {
    await openFilterSheet(tester);
    await tapText(tester, l10n.libraryFilterPrivateRating);
    await tapText(tester, l10n.libraryFilterPrivateRatingFrom('3,5'));
    await tapText(tester, l10n.libraryFilterApply);

    expect(find.text('Sixteen'), findsOneWidget);
    expect(find.text('Twelve'), findsNothing);
  });

  testWidgets('choosing a runtime switches the type to movies', (tester) async {
    await openFilterSheet(tester);
    await tapText(tester, l10n.libraryFilterMediaType);
    await tapText(tester, l10n.libraryMediaTypeTvPlural);

    await tapText(tester, l10n.libraryFilterRuntime);
    await tapText(tester, l10n.libraryFilterRuntimeShort);

    // Der Wert der zugeklappten Typzeile.
    expect(find.text(l10n.libraryMediaTypeMoviesPlural), findsOneWidget);
    expect(find.text(l10n.libraryMediaTypeTvPlural), findsNothing);
  });

  for (final scale in [25 / 16, 3.0]) {
    testWidgets('filter sheet does not overflow at text scale $scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openFilterSheet(tester, size: const Size(320, 640));

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.libraryFilterApply), findsOneWidget);
    });
  }

  testWidgets('saving the default sort writes to this device', (tester) async {
    await openFilterSheet(tester);
    await tapText(tester, l10n.libraryFilterSort);

    // Standard ist „Hinzugefügt“ absteigend; erneutes Antippen dreht um.
    await tapText(tester, l10n.sortOptionAdded);
    await tester.tap(find.text(l10n.librarySortSaveDefault));
    // Kein pumpAndSettle: Die Quittung läuft sonst vollständig ab.
    await tester.pump();

    expect(prefs.values[DeviceSettingsKeys.defaultSort], SortOption.added.name);
    expect(prefs.values[DeviceSettingsKeys.sortAscending], isTrue);
    // The button confirms itself and offers to undo.
    expect(find.text(l10n.librarySortSaved), findsOneWidget);
    expect(find.text(l10n.librarySortUndo), findsOneWidget);
  });

  testWidgets('undoing the saved default sort restores the previous one', (
    tester,
  ) async {
    await openFilterSheet(tester);
    await tapText(tester, l10n.libraryFilterSort);
    await tapText(tester, l10n.sortOptionAdded);
    await tester.tap(find.text(l10n.librarySortSaveDefault));
    // Kein pumpAndSettle: Die Quittung läuft sonst vollständig ab.
    await tester.pump();
    expect(prefs.values[DeviceSettingsKeys.sortAscending], isTrue);

    await tester.tap(find.text(l10n.librarySortUndo));
    await tester.pump();

    expect(prefs.values[DeviceSettingsKeys.sortAscending], isFalse);
    expect(find.text(l10n.librarySortSaved), findsNothing);
  });
}
