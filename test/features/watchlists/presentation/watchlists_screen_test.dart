import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/error/app_logger.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/features/watchlists/application/watchlist_providers.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/features/watchlists/domain/watchlist.dart';
import 'package:movies/features/watchlists/presentation/watchlists_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/l10n/app_localizations_de.dart';
import 'package:movies/shared/widgets/poster_title_tile.dart';
import 'package:movies/shared/widgets/undo_poster_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_prefs.dart';

class _Prefs extends Mock implements SharedPreferencesWithCache {}

class _SilentLogger implements AppLogger {
  @override
  void info(String message) {}

  @override
  void warning(String message, [Object? error, StackTrace? stackTrace]) {}

  @override
  void error(String message, Object error, [StackTrace? stackTrace]) {}
}

/// Fake-Repository mit lokalem Stream (Latency Compensation) und bewusst
/// offenen Schreib-Futures (Offline-Verhalten nach ADR-0016).
class _FakeWatchlistRepository extends Fake implements WatchlistRepository {
  _FakeWatchlistRepository({
    List<Watchlist> initialLists = const [],
    Map<String, List<WatchlistItem>> initialItems = const {},
  }) : _lists = [...initialLists],
       _items = {
         for (final entry in initialItems.entries) entry.key: [...entry.value],
       };

  final List<Watchlist> _lists;
  final Map<String, List<WatchlistItem>> _items;
  final _listsController = StreamController<List<Watchlist>>.broadcast();
  final _itemControllers = <String, StreamController<List<WatchlistItem>>>{};

  final createCompleters = <Completer<Watchlist>>[];
  final renameCompleters = <Completer<void>>[];
  final deleteCompleters = <Completer<void>>[];
  final deleteCleanup = <String, Future<bool>>{};
  final restoreCompleters = <Completer<void>>[];
  final removeCompleters = <Completer<void>>[];
  final putCompleters = <Completer<void>>[];

  final renamedCalls = <(String, String)>[];
  final deletedIds = <String>[];
  final removedItems = <(String, MediaRef)>[];
  final restoredItems = <(String, WatchlistItem)>[];

  Failure? watchListsError;
  Failure? watchItemsError;
  var watchListsCalls = 0;
  var watchItemsCalls = 0;
  var _nextId = 1;

  StreamController<List<WatchlistItem>> _controllerFor(String id) =>
      _itemControllers.putIfAbsent(
        id,
        StreamController<List<WatchlistItem>>.broadcast,
      );

  void emitLists() =>
      _listsController.add(List<Watchlist>.unmodifiable(_lists));

  void emitItems(String id) =>
      _controllerFor(id)
          .add(List<WatchlistItem>.unmodifiable(_items[id] ?? const []));

  @override
  Stream<List<Watchlist>> watchAll() async* {
    watchListsCalls++;
    if (watchListsError case final failure?) {
      yield* Stream<List<Watchlist>>.error(failure);
      return;
    }
    yield List<Watchlist>.unmodifiable(_lists);
    yield* _listsController.stream;
  }

  @override
  Stream<List<WatchlistItem>> watchItems(String watchlistId) async* {
    watchItemsCalls++;
    if (watchItemsError case final failure?) {
      yield* Stream<List<WatchlistItem>>.error(failure);
      return;
    }
    yield List<WatchlistItem>.unmodifiable(_items[watchlistId] ?? const []);
    yield* _controllerFor(watchlistId).stream;
  }

  @override
  Future<Watchlist> create(String name, DateTime createdAt) {
    final created = Watchlist(
      id: 'wl-new-${_nextId++}',
      name: name,
      createdAt: createdAt,
    );
    _lists.add(created);
    _items.putIfAbsent(created.id, () => []);
    emitLists();
    final completer = Completer<Watchlist>();
    createCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> rename(String watchlistId, String name) {
    renamedCalls.add((watchlistId, name));
    final index = _lists.indexWhere((list) => list.id == watchlistId);
    if (index != -1) {
      _lists[index] = _lists[index].copyWith(name: name);
      emitLists();
    }
    final completer = Completer<void>();
    renameCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> delete(String watchlistId) {
    deletedIds.add(watchlistId);
    _lists.removeWhere((list) => list.id == watchlistId);
    _items.remove(watchlistId);
    emitLists();
    final completer = Completer<void>();
    deleteCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> deleteWithUndo(
    String watchlistId,
    List<WatchlistItem> items, {
    required Future<bool> cleanUp,
  }) {
    deleteCleanup[watchlistId] = cleanUp;
    return delete(watchlistId);
  }

  @override
  Future<void> restore(
    Watchlist watchlist,
    List<WatchlistItem> items, {
    bool Function()? canStart,
  }) {
    if (canStart?.call() == false) return Future.value();
    _lists.add(watchlist);
    _items[watchlist.id] = [...items];
    emitLists();
    emitItems(watchlist.id);
    final completer = Completer<void>();
    restoreCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> putItem(String watchlistId, WatchlistItem item) {
    restoredItems.add((watchlistId, item));
    final bucket = _items.putIfAbsent(watchlistId, () => []);
    bucket.removeWhere((existing) => existing.ref == item.ref);
    bucket.add(item);
    emitItems(watchlistId);
    final completer = Completer<void>();
    putCompleters.add(completer);
    return completer.future;
  }

  @override
  Future<void> removeItem(String watchlistId, MediaRef ref) {
    removedItems.add((watchlistId, ref));
    _items[watchlistId]?.removeWhere((item) => item.ref == ref);
    emitItems(watchlistId);
    final completer = Completer<void>();
    removeCompleters.add(completer);
    return completer.future;
  }

  Future<void> dispose() async {
    await _listsController.close();
    for (final controller in _itemControllers.values) {
      await controller.close();
    }
  }
}

Watchlist _watchlist(String id, String name, {int day = 1}) =>
    Watchlist(id: id, name: name, createdAt: DateTime.utc(2026, 1, day));

WatchlistItem _item({
  required int id,
  required String title,
  MediaType type = MediaType.movie,
  DateTime? addedAt,
}) => WatchlistItem(
  ref: MediaRef(type: type, tmdbId: id),
  title: title,
  addedAt: addedAt ?? DateTime.utc(2026, 2, id % 28 + 1),
);

Future<void> _chooseListAction(WidgetTester tester, String label) async {
  await tester.tap(find.byIcon(Icons.more_horiz));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// Hochformat wie auf dem Telefon, damit die erste Rasterreihe sichtbar ist.
void _usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required Widget child,
  required _FakeWatchlistRepository repo,
  FakePrefs? prefs,
  Stream<AuthUser?>? auth,
}) {
  _usePhoneSize(tester);
  return tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        if (auth != null)
          authStateProvider.overrideWith((_) => auth)
        else
          currentUidProvider.overrideWithValue('uid-1'),
        appLoggerProvider.overrideWithValue(_SilentLogger()),
        watchlistRepositoryProvider.overrideWithValue(repo),
        sharedPreferencesProvider.overrideWithValue(prefs ?? FakePrefs()),
      ],
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void main() {
  final l10n = AppLocalizationsDe();

  testWidgets(
    'shows empty state when no watchlists exist and creates first watchlist offline',
    (tester) async {
      final repo = _FakeWatchlistRepository();
      addTearDown(repo.dispose);

      await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
      await tester.pumpAndSettle();

      expect(find.text(l10n.watchlistsEmptyNoListsTitle), findsOneWidget);

      // Open create dialog from empty-state CTA.
      await tester.tap(find.text(l10n.watchlistsCreateAction));
      await tester.pumpAndSettle();
      expect(find.text(l10n.watchlistsCreateTitle), findsOneWidget);

      final submit = find.widgetWithText(FilledButton, l10n.watchlistsCreate);
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);

      // Enter name and submit -> dialog closes immediately even with open future.
      await tester.enterText(find.byType(TextField), 'Wochenende');
      await tester.pump();
      await tester.tap(find.text(l10n.watchlistsCreate));
      await tester.pumpAndSettle();

      expect(find.text(l10n.watchlistsCreateTitle), findsNothing);
      expect(repo.createCompleters, hasLength(1));
      expect(repo.createCompleters.single.isCompleted, isFalse);
      expect(find.widgetWithText(ChoiceChip, 'Wochenende'), findsOneWidget);
      expect(find.text(l10n.watchlistsEmptyListTitle), findsOneWidget);
    },
  );

  testWidgets('switches between watchlists and supports initialWatchlistId', (
    tester,
  ) async {
    final wl1 = _watchlist('wl-1', 'Kino', day: 1);
    final wl2 = _watchlist('wl-2', 'Serien', day: 2);
    final repo = _FakeWatchlistRepository(
      initialLists: [wl1, wl2],
      initialItems: {
        'wl-1': [_item(id: 268, title: 'Batman')],
        'wl-2': [_item(id: 1399, title: 'Game of Thrones', type: MediaType.tv)],
      },
    );
    final prefs = FakePrefs();
    addTearDown(repo.dispose);

    await _pumpApp(
      tester,
      child: const WatchlistsScreen(initialWatchlistId: 'wl-2'),
      repo: repo,
      prefs: prefs,
    );
    await tester.pumpAndSettle();

    // Direct route /watchlists/wl-2 opens wl-2 immediately.
    expect(find.text('Game of Thrones'), findsOneWidget);
    expect(find.text('Batman'), findsNothing);

    // Switch to wl-1 via ChoiceChip.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Kino'));
    await tester.pumpAndSettle();

    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Game of Thrones'), findsNothing);
    // Die Auswahl wird auf dem Gerät gemerkt, nicht am Konto.
    expect(prefs.values[DeviceSettingsKeys.selectedWatchlistId], 'wl-1');
  });

  testWidgets('renames, confirms deletion and restores a watchlist offline', (
    tester,
  ) async {
    final wl1 = _watchlist('wl-1', 'Alt', day: 1);
    final wl2 = _watchlist('wl-2', 'Zweite', day: 2);
    final repo = _FakeWatchlistRepository(
      initialLists: [wl1, wl2],
      initialItems: {
        'wl-1': [_item(id: 1, title: 'Film Eins')],
        'wl-2': [_item(id: 2, title: 'Film Zwei')],
      },
    );
    final prefs = FakePrefs()
      ..values[DeviceSettingsKeys.selectedWatchlistId] = 'wl-1';
    addTearDown(repo.dispose);

    await _pumpApp(
      tester,
      child: const WatchlistsScreen(),
      repo: repo,
      prefs: prefs,
    );
    await tester.pumpAndSettle();

    // Rename wl-1.
    await _chooseListAction(tester, l10n.watchlistsRenameAction);
    await tester.enterText(find.byType(TextField), 'Neu');
    await tester.tap(find.text(l10n.watchlistsSave));
    await tester.pumpAndSettle();

    expect(repo.renamedCalls, [('wl-1', 'Neu')]);
    expect(find.widgetWithText(ChoiceChip, 'Neu'), findsOneWidget);

    // Delete wl-1 -> confirm dialog -> advances to wl-2.
    await _chooseListAction(tester, l10n.watchlistsDeleteAction);
    expect(find.text(l10n.watchlistsDeleteConfirmTitle), findsOneWidget);

    await tester.tap(find.text(l10n.watchlistsDelete));
    // Kein pumpAndSettle: Der Hinweis läuft sonst vollständig ab.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.deletedIds, ['wl-1']);
    expect(find.widgetWithText(ChoiceChip, 'Neu'), findsNothing);
    expect(find.widgetWithText(ChoiceChip, 'Zweite'), findsOneWidget);
    expect(find.text('Film Zwei'), findsOneWidget);
    expect(prefs.values[DeviceSettingsKeys.selectedWatchlistId], 'wl-2');
    expect(find.text(l10n.watchlistsDeletedMessage('Neu')), findsOneWidget);
    expect(repo.deleteCompleters.single.isCompleted, isFalse);

    await tester.tap(find.text(l10n.watchlistsUndo));
    await tester.pumpAndSettle();

    expect(repo.restoreCompleters.single.isCompleted, isFalse);
    expect(find.widgetWithText(ChoiceChip, 'Neu'), findsOneWidget);
    expect(find.text('Film Eins'), findsOneWidget);
    expect(find.text('Film Zwei'), findsNothing);
    expect(prefs.values[DeviceSettingsKeys.selectedWatchlistId], 'wl-1');
  });

  testWidgets('Listenwechsel bei gescrollter Liste zeigt die neue Liste von '
      'oben mit sichtbarem Kopf', (tester) async {
    final repo = _FakeWatchlistRepository(
      initialLists: [
        _watchlist('wl-1', 'Lang', day: 1),
        _watchlist('wl-2', 'Kurz', day: 2),
      ],
      initialItems: {
        'wl-1': [for (var i = 1; i <= 24; i++) _item(id: i, title: 'Film $i')],
        'wl-2': [_item(id: 99, title: 'Einzelfilm')],
      },
    );
    addTearDown(repo.dispose);
    await _pumpApp(
      tester,
      child: const WatchlistsScreen(initialWatchlistId: 'wl-1'),
      repo: repo,
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    double offset() =>
        tester.state<ScrollableState>(scrollable).position.pixels;

    // Weit nach unten scrollen, kurz zurück: Der Kopf mit den Chips erscheint.
    await tester.drag(scrollable, const Offset(0, -1500));
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(0));
    await tester.drag(scrollable, const Offset(0, 120));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Kurz'));
    await tester.pumpAndSettle();

    expect(find.text('Einzelfilm'), findsOneWidget);
    expect(offset(), 0);
    expect(
      tester.getTopLeft(find.widgetWithText(ChoiceChip, 'Kurz')).dy,
      greaterThan(0),
    );
  });

  testWidgets('a second deletion replaces the first undo', (tester) async {
    final first = _watchlist('wl-1', 'Erste');
    final second = _watchlist('wl-2', 'Zweite');
    final repo = _FakeWatchlistRepository(initialLists: [first, second]);
    final prefs = FakePrefs();
    addTearDown(repo.dispose);

    await _pumpApp(
      tester,
      child: const WatchlistsScreen(),
      repo: repo,
      prefs: prefs,
    );
    await tester.pumpAndSettle();

    for (final list in [first, second]) {
      await _chooseListAction(tester, l10n.watchlistsDeleteAction);
      await tester.tap(find.text(l10n.watchlistsDelete));
      // Kein pumpAndSettle: Der Hinweis läuft sonst vollständig ab.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text(l10n.watchlistsDeletedMessage(list.name)),
        findsOneWidget,
      );
    }

    expect(find.text(l10n.watchlistsDeletedMessage(first.name)), findsNothing);
    await tester.tap(find.text(l10n.watchlistsUndo));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ChoiceChip, second.name), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, first.name), findsNothing);
    expect(await repo.deleteCleanup[first.id], isTrue);
    expect(await repo.deleteCleanup[second.id], isFalse);
  });

  testWidgets('long press confirms removal, then offers offline undo', (
    tester,
  ) async {
    final wl1 = _watchlist('wl-1', 'Favoriten');
    final batman = _item(id: 268, title: 'Batman');
    final repo = _FakeWatchlistRepository(
      initialLists: [wl1],
      initialItems: {
        'wl-1': [batman],
      },
    );
    addTearDown(repo.dispose);

    await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
    await tester.pumpAndSettle();
    expect(find.text('Batman'), findsOneWidget);

    await tester.longPress(find.text('Batman'));
    await tester.pumpAndSettle();
    // Menü nach langem Drücken: „Entfernen“ führt zur Rückfrage.
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    await tester.pumpAndSettle();
    expect(
      find.text(l10n.watchlistsRemoveItemConfirmMessage('Batman')),
      findsOneWidget,
    );
    expect(repo.removedItems, isEmpty);

    await tester.tap(find.text(l10n.watchlistsCancel));
    await tester.pumpAndSettle();
    expect(repo.removedItems, isEmpty);
    expect(find.text('Batman'), findsOneWidget);

    await tester.longPress(find.text('Batman'));
    await tester.pumpAndSettle();
    // Menü nach langem Drücken: „Entfernen“ führt zur Rückfrage.
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    // Kein pumpAndSettle: Die Rückgängig-Kachel läuft sonst vollständig ab.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(repo.removedItems, [('wl-1', batman.ref)]);
    expect(repo.removeCompleters.single.isCompleted, isFalse);
    // The removed cover turns into an undo tile at the same place.
    expect(find.text(l10n.watchlistsRemovedTileLabel), findsOneWidget);

    // Tap Undo while remove future is still open.
    await tester.tap(find.text(l10n.watchlistsUndo));
    await tester.pumpAndSettle();

    expect(repo.restoredItems, [('wl-1', batman)]);
    expect(find.text('Batman'), findsOneWidget);
  });

  testWidgets('long press menu pushes an item to the top of the list', (
    tester,
  ) async {
    final repo = _FakeWatchlistRepository(
      initialLists: [_watchlist('wl-1', 'Favoriten')],
      initialItems: {
        'wl-1': [
          _item(id: 1, title: 'Neu', addedAt: DateTime.utc(2026, 1, 3)),
          _item(id: 2, title: 'Alt', addedAt: DateTime.utc(2026, 1, 1)),
        ],
      },
    );
    addTearDown(repo.dispose);
    await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
    await tester.pumpAndSettle();
    Offset at(String title) =>
        tester.getTopLeft(find.widgetWithText(PosterTitleTile, title));
    expect(at('Neu').dx, lessThan(at('Alt').dx));

    // Der oberste Eintrag kann nicht weiter nach oben.
    await tester.longPress(find.text('Neu'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.watchlistsMoveToTopAction), findsNothing);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Alt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.watchlistsMoveToTopAction));
    await tester.pumpAndSettle();

    expect(repo.restoredItems.single.$1, 'wl-1');
    expect(repo.restoredItems.single.$2.ref.tmdbId, 2);
    expect(at('Alt').dx, lessThan(at('Neu').dx));
  });

  testWidgets('the removal undo tile takes the cover place and expires', (
    tester,
  ) async {
    final wl1 = _watchlist('wl-1', 'Favoriten');
    final batman = _item(id: 268, title: 'Batman');
    final repo = _FakeWatchlistRepository(
      initialLists: [wl1],
      initialItems: {
        'wl-1': [batman],
      },
    );
    addTearDown(repo.dispose);

    await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
    await tester.pumpAndSettle();
    final slot = tester.getRect(
      find.ancestor(
        of: find.text('Batman'),
        matching: find.byType(PosterTitleTile),
      ),
    );

    await tester.longPress(find.text('Batman'));
    await tester.pumpAndSettle();
    // Menü nach langem Drücken: „Entfernen“ führt zur Rückfrage.
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.getRect(find.byType(UndoPosterTile)), slot);

    await tester.pump(const Duration(seconds: 7));
    expect(find.byType(UndoPosterTile), findsNothing);
    expect(repo.restoredItems, isEmpty);
  });

  testWidgets('the deleted-list notice expires after its countdown', (
    tester,
  ) async {
    final list = _watchlist('wl-1', 'Favoriten');
    final repo = _FakeWatchlistRepository(
      initialLists: [list],
      initialItems: {'wl-1': const []},
    );
    final prefs = FakePrefs()
      ..values[DeviceSettingsKeys.selectedWatchlistId] = 'wl-1';
    addTearDown(repo.dispose);

    await _pumpApp(
      tester,
      child: const WatchlistsScreen(),
      repo: repo,
      prefs: prefs,
    );
    await tester.pumpAndSettle();

    await _chooseListAction(tester, l10n.watchlistsDeleteAction);
    await tester.tap(find.text(l10n.watchlistsDelete));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.text(l10n.watchlistsDeletedMessage('Favoriten')),
      findsOneWidget,
    );
    expect(find.byType(SnackBar), findsNothing);

    await tester.pump(const Duration(seconds: 7));
    expect(find.text(l10n.watchlistsDeletedMessage('Favoriten')), findsNothing);
    expect(await repo.deleteCleanup[list.id], isTrue);
  });

  testWidgets('changing accounts closes an open removal confirmation', (
    tester,
  ) async {
    final auth = StreamController<AuthUser?>();
    addTearDown(auth.close);
    final list = _watchlist('wl-1', 'Favoriten');
    final repo = _FakeWatchlistRepository(
      initialLists: [list],
      initialItems: {
        list.id: [_item(id: 268, title: 'Batman')],
      },
    );
    addTearDown(repo.dispose);

    await _pumpApp(
      tester,
      child: const WatchlistsScreen(),
      repo: repo,
      auth: auth.stream,
    );
    auth.add(const AuthUser(uid: 'a', emailVerified: true));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Batman'));
    await tester.pumpAndSettle();
    // Menü nach langem Drücken: „Entfernen“ führt zur Rückfrage.
    await tester.tap(find.text(l10n.watchlistsRemoveItemAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.watchlistsRemoveItemConfirmTitle), findsOneWidget);

    auth.add(const AuthUser(uid: 'b', emailVerified: true));
    await tester.pumpAndSettle();
    expect(find.text(l10n.watchlistsRemoveItemConfirmTitle), findsNothing);
    expect(find.text('Batman'), findsOneWidget);
    expect(repo.removedItems, isEmpty);
  });

  testWidgets('shows items as a two column grid and opens the search', (
    tester,
  ) async {
    final repo = _FakeWatchlistRepository(
      initialLists: [_watchlist('wl-1', 'Favoriten')],
      initialItems: {
        'wl-1': [
          _item(id: 268, title: 'Batman'),
          _item(id: 1399, title: 'Game of Thrones', type: MediaType.tv),
        ],
      },
    );
    addTearDown(repo.dispose);
    await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
    await tester.pumpAndSettle();

    Offset tileOf(String title) =>
        tester.getTopLeft(find.widgetWithText(PosterTitleTile, title));
    final first = tileOf('Batman');
    final second = tileOf('Game of Thrones');
    // Eine Reihe, zwei Spalten.
    expect(second.dy, first.dy);
    expect(second.dx, isNot(first.dx));
    expect(find.text(l10n.watchlistsMediaTypeTv), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('shows error states for watchlists and items with retry', (
    tester,
  ) async {
    final repo = _FakeWatchlistRepository(
      initialLists: [_watchlist('wl-1', 'Liste')],
      initialItems: {
        'wl-1': [_item(id: 1, title: 'Inception')],
      },
    )..watchListsError = const Failure.network();
    addTearDown(repo.dispose);

    await _pumpApp(tester, child: const WatchlistsScreen(), repo: repo);
    await tester.pumpAndSettle();

    expect(find.text(l10n.watchlistsLoadErrorTitle), findsOneWidget);
    expect(find.text(l10n.errorNetwork), findsOneWidget);

    // Clear watchlists error, inject items error, then retry watchlists.
    repo
      ..watchListsError = null
      ..watchItemsError = const Failure.permission();
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(find.text(l10n.watchlistsItemsLoadErrorTitle), findsOneWidget);
    expect(find.text(l10n.errorPermission), findsOneWidget);

    // Clear items error and retry items.
    repo.watchItemsError = null;
    await tester.tap(find.text(l10n.retry));
    await tester.pumpAndSettle();

    expect(find.text('Inception'), findsOneWidget);
  });

  testWidgets('tapping a WatchlistItem navigates to /title/:type/:id', (
    tester,
  ) async {
    final wl1 = _watchlist('wl-1', 'Favoriten');
    final show = _item(id: 1399, title: 'Game of Thrones', type: MediaType.tv);
    final repo = _FakeWatchlistRepository(
      initialLists: [wl1],
      initialItems: {
        'wl-1': [show],
      },
    );
    addTearDown(repo.dispose);

    String? navigatedPath;
    final router = GoRouter(
      initialLocation: Routes.watchlists,
      routes: [
        GoRoute(
          path: Routes.watchlists,
          builder: (_, _) => const WatchlistsScreen(),
        ),
        GoRoute(
          path: '/title/:type/:id',
          builder: (_, state) {
            navigatedPath = state.uri.toString();
            return Scaffold(body: Text('Title $navigatedPath'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    _usePhoneSize(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUidProvider.overrideWithValue('uid-1'),
          appLoggerProvider.overrideWithValue(_SilentLogger()),
          watchlistRepositoryProvider.overrideWithValue(repo),
          sharedPreferencesProvider.overrideWithValue(FakePrefs()),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Game of Thrones'));
    await tester.pumpAndSettle();

    expect(navigatedPath, '/title/tv/1399');
    expect(find.text('Title /title/tv/1399'), findsOneWidget);
  });

  testWidgets('LibraryScreen AppBar Watchlists button opens /watchlists', (
    tester,
  ) async {
    final prefs = _Prefs();
    when(() => prefs.getString(any())).thenReturn(null);
    when(() => prefs.getDouble(any())).thenReturn(null);
    when(() => prefs.getBool(any())).thenReturn(null);
    final repo = _FakeWatchlistRepository();
    addTearDown(repo.dispose);

    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (context, _) => LibraryScreen(
            onOpenWatchlists: () =>
                unawaited(context.push<void>(Routes.watchlists)),
          ),
        ),
        GoRoute(
          path: Routes.watchlists,
          builder: (_, _) => const WatchlistsScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUidProvider.overrideWithValue('uid-1'),
          appLoggerProvider.overrideWithValue(_SilentLogger()),
          sharedPreferencesProvider.overrideWithValue(prefs),
          libraryProvider.overrideWithValue(const AsyncData([])),
          watchlistRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip(l10n.watchlistsOpenAction));
    await tester.pumpAndSettle();

    expect(find.text(l10n.watchlistsTitle), findsOneWidget);
    expect(find.text(l10n.watchlistsEmptyNoListsTitle), findsOneWidget);
  });
}
