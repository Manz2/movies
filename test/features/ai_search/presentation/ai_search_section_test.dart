import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/ai_search/application/ai_search_providers.dart';
import 'package:movies/features/ai_search/domain/ai_search_outcome.dart';
import 'package:movies/features/ai_search/domain/ai_search_result.dart';
import 'package:movies/features/ai_search/presentation/ai_gradient_frame.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/app_colors.dart';
import 'package:movies/shared/widgets/library_glow.dart';
import 'package:movies/shared/widgets/poster_title_tile.dart';

import '../../../helpers/animations.dart';
import '../../../helpers/fake_prefs.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

const _refPolar = MediaRef(type: MediaType.movie, tmdbId: 5255);
const _refCast = MediaRef(type: MediaType.movie, tmdbId: 8358);

const _polar = DiscoverTitle(
  ref: _refPolar,
  summary: TitleSummary(title: 'Der Polarexpress', year: 2004),
);
const _cast = DiscoverTitle(
  ref: _refCast,
  summary: TitleSummary(title: 'Cast Away', year: 2000),
);

const _query = 'weihanchstfilm mit tom hanx';

const _aiResult = AiSearchOutcome(
  interpretation: [
    AiInterpretation(kind: AiInterpretationKind.occasion, label: 'Weihnachten'),
    AiInterpretation(kind: AiInterpretationKind.person, label: 'Tom Hanks'),
  ],
  hits: [
    AiSearchHit(title: _polar),
    AiSearchHit(title: _cast),
  ],
);

LibraryEntry _libraryEntry(MediaRef ref, String title) => LibraryEntry(
  ref: ref,
  privateRating: 4,
  addedAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  summary: TitleSummary(title: title),
);

void main() {
  late _MockTmdbClient client;

  setUp(() {
    client = _MockTmdbClient();
    when(() => client.searchMulti(_query)).thenAnswer((_) async => const []);
  });

  Future<void> pumpSearch(
    WidgetTester tester, {
    required Future<AiSearchOutcome?> Function(String query) ai,
    List<LibraryEntry> libraryEntries = const [],
    List<String>? navigated,
    FakePrefs? prefs,
  }) async {
    disableAnimations();
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(path: Routes.home, builder: (_, _) => const LibraryScreen()),
        GoRoute(
          path: '/person/:id',
          builder: (_, state) {
            navigated?.add(state.uri.toString());
            return Scaffold(
              appBar: AppBar(),
              body: Text('Person ${state.uri}'),
            );
          },
        ),
        GoRoute(
          path: '/title/:type/:id',
          builder: (_, state) {
            navigated?.add(state.uri.toString());
            return Scaffold(appBar: AppBar(), body: Text('Title ${state.uri}'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => client),
          // Ohne Angabe gilt der Einführungshinweis als schon gesehen.
          sharedPreferencesProvider.overrideWithValue(
            prefs ??
                (FakePrefs()
                  ..values[DeviceSettingsKeys.aiSearchIntroSeen] = true),
          ),
          libraryProvider.overrideWithValue(AsyncData(libraryEntries)),
          aiSearchProvider.overrideWith((ref, query) => ai(query)),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lateShow(),
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _query);
    await tester.pump(const Duration(milliseconds: 300));
  }

  final aiIcon = find.byKey(const ValueKey('search-pill-ai-icon'));

  testWidgets('zeigt Hinweis, Platzhalter und KI-Leiste während der Suche', (
    tester,
  ) async {
    final pending = Completer<AiSearchOutcome?>();
    await pumpSearch(tester, ai: (_) => pending.future);
    await tester.pump();
    await tester.pump();

    expect(find.text('Das klingt nach einer Beschreibung'), findsOneWidget);
    expect(
      find.text('Die KI sucht passende Filme, Serien und Personen.'),
      findsOneWidget,
    );
    expect(find.text('KI sucht passende Treffer …'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-search-skeleton')), findsOneWidget);
    expect(aiIcon, findsOneWidget);
    expect(find.byIcon(Icons.search), findsNothing);
    // Der Rand ist während der Suche als „laufend“ markiert; bei
    // abgeschalteten Animationen steht er still (sonst endete pumpAndSettle
    // nicht).
    expect(
      tester
          .widget<AiGradientFrame>(find.byType(AiGradientFrame).last)
          .rotating,
      isTrue,
    );

    pending.complete(_aiResult);
    await tester.pumpAndSettle();
  });

  testWidgets(
    'zeigt Vorschläge als Kacheln mit Chips und Bibliotheks-Leuchten',
    (tester) async {
      await pumpSearch(
        tester,
        ai: (_) async => _aiResult,
        libraryEntries: [_libraryEntry(_refCast, 'Cast Away')],
      );
      await tester.pumpAndSettle();

      expect(find.text('Vorschläge der KI'), findsOneWidget);
      expect(find.text('Weihnachten'), findsOneWidget);
      expect(find.text('Tom Hanks'), findsOneWidget);
      expect(find.text('Der Polarexpress'), findsOneWidget);
      expect(find.text('Cast Away'), findsOneWidget);
      expect(find.byType(LibraryGlow), findsOneWidget);
      expect(find.text('Das klingt nach einer Beschreibung'), findsNothing);
      expect(find.byKey(const ValueKey('ai-search-skeleton')), findsNothing);
      expect(aiIcon, findsOneWidget);
    },
  );

  testWidgets('geänderte Suche lässt die alten Treffer abgedunkelt stehen, '
      'statt neu zu laden', (tester) async {
    const query2 = 'weihnachtsfilm mit tom hanks';
    when(() => client.searchMulti(query2)).thenAnswer((_) async => const []);
    final second = Completer<AiSearchOutcome?>();
    await pumpSearch(
      tester,
      ai: (query) => query == _query ? Future.value(_aiResult) : second.future,
    );
    await tester.pumpAndSettle();
    expect(find.text('Der Polarexpress'), findsOneWidget);

    await tester.enterText(find.byType(TextField), query2);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump();

    // Alte Treffer bleiben, dazu Hinweis und Lauf-Zeile; kein Gerüst.
    expect(find.byKey(const ValueKey('ai-search-refreshing')), findsOneWidget);
    expect(find.text('Der Polarexpress'), findsOneWidget);
    expect(find.text('Das klingt nach einer Beschreibung'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-search-skeleton')), findsNothing);

    second.complete(const AiSearchOutcome(hits: [AiSearchHit(title: _cast)]));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-search-refreshing')), findsNothing);
    expect(find.text('Der Polarexpress'), findsNothing);
    expect(find.text('Cast Away'), findsOneWidget);
  });

  testWidgets('zeigt genannte Personen und öffnet das Profil', (tester) async {
    final navigated = <String>[];
    await pumpSearch(
      tester,
      ai: (_) async => const AiSearchOutcome(
        people: [DiscoverPerson(personId: 31, name: 'Tom Hanks')],
        hits: [AiSearchHit(title: _polar)],
      ),
      navigated: navigated,
    );
    await tester.pumpAndSettle();

    expect(find.text('Tom Hanks'), findsOneWidget);
    expect(find.text('Der Polarexpress'), findsOneWidget);

    await tester.tap(find.text('Tom Hanks'));
    await tester.pumpAndSettle();

    expect(navigated, ['/person/31']);
  });

  testWidgets('Personenreihe lässt keinen großen Leerraum vor den Postern', (
    tester,
  ) async {
    await pumpSearch(
      tester,
      ai: (_) async => const AiSearchOutcome(
        people: [DiscoverPerson(personId: 31, name: 'Tom Hanks')],
        hits: [AiSearchHit(title: _polar)],
      ),
    );
    await tester.pumpAndSettle();

    final nameBottom = tester.getBottomLeft(find.text('Tom Hanks')).dy;
    final posterTop = tester.getTopLeft(find.byType(PosterTitleTile).first).dy;
    expect(posterTop - nameBottom, inInclusiveRange(12, 20));
  });

  testWidgets('nur Personen ohne Titel zeigen keine Leere-Ansicht', (
    tester,
  ) async {
    await pumpSearch(
      tester,
      ai: (_) async => const AiSearchOutcome(
        people: [DiscoverPerson(personId: 31, name: 'Tom Hanks')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tom Hanks'), findsOneWidget);
    expect(
      find.text(
        AppLocalizations.of(tester.element(find.byType(Scaffold).first))
            .aiSearchEmptyTitle,
      ),
      findsNothing,
    );
  });

  testWidgets('Tipp auf eine Kachel öffnet die Detailseite', (tester) async {
    final navigated = <String>[];
    await pumpSearch(tester, ai: (_) async => _aiResult, navigated: navigated);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Der Polarexpress'));
    await tester.pumpAndSettle();

    expect(navigated, ['/title/movie/5255']);
  });

  testWidgets(
    'Fehler: Meldung im Inhalt, normale Leere-Ansicht, keine Snackbar',
    (tester) async {
      await pumpSearch(
        tester,
        ai: (_) async => throw const Failure.ai(AiFailureReason.quotaExceeded),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Das Tageslimit der KI-Suche ist erreicht. '
          'Die Titelsuche funktioniert weiter.',
        ),
        findsOneWidget,
      );
      // Das Tageslimit hebt ein erneuter Versuch nicht auf.
      expect(find.text('Erneut versuchen'), findsNothing);
      expect(find.text('Keine Treffer'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    },
  );

  testWidgets('Fehler „nicht erreichbar“ bietet einen neuen Versuch an', (
    tester,
  ) async {
    var calls = 0;
    await pumpSearch(
      tester,
      ai: (_) async {
        calls++;
        if (calls == 1) {
          throw const Failure.ai(AiFailureReason.unavailable);
        }
        return _aiResult;
      },
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Die KI-Suche ist gerade nicht erreichbar.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();

    expect(find.text('Der Polarexpress'), findsOneWidget);
  });

  testWidgets('Schalter „Nur nach Titel suchen“ schaltet die KI ab', (
    tester,
  ) async {
    final pending = Completer<AiSearchOutcome?>();
    await pumpSearch(tester, ai: (_) => pending.future);
    await tester.pump();
    await tester.pump();

    await tester.tap(find.text('Nur nach Titel suchen'));
    await tester.pumpAndSettle();

    expect(find.text('Keine Treffer'), findsOneWidget);
    expect(find.text('Das klingt nach einer Beschreibung'), findsNothing);
    expect(aiIcon, findsNothing);
    expect(find.byIcon(Icons.public), findsOneWidget);

    // Leeren der Leiste setzt den Schalter zurück.
    await tester.tap(find.byTooltip('Suche leeren'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _query);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.pump();
    expect(find.text('Das klingt nach einer Beschreibung'), findsOneWidget);

    pending.complete(_aiResult);
    await tester.pumpAndSettle();
  });

  testWidgets('keine KI, solange die Titelsuche Treffer liefert', (
    tester,
  ) async {
    when(() => client.searchMulti('bat')).thenAnswer(
      (_) async => const [
        DiscoverResult.title(
          ref: MediaRef(type: MediaType.movie, tmdbId: 268),
          summary: TitleSummary(title: 'Batman', year: 1989),
        ),
      ],
    );
    await pumpSearch(tester, ai: (_) async => _aiResult);
    await tester.enterText(find.byType(TextField), 'bat');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Vorschläge der KI'), findsNothing);
    expect(aiIcon, findsNothing);
  });

  testWidgets('leere KI-Antwort zeigt eine eigene Leere-Ansicht', (
    tester,
  ) async {
    await pumpSearch(tester, ai: (_) async => const AiSearchOutcome());
    await tester.pumpAndSettle();

    expect(find.text('Keine Vorschläge'), findsOneWidget);
    expect(find.text('Nur nach Titel suchen'), findsOneWidget);
  });

  test('jedes Design hat ein eigenes KI-Lila', () {
    for (final theme in [
      AppTheme.matinee(),
      AppTheme.lateShow(),
      AppTheme.velvet(),
      AppTheme.credits(),
    ]) {
      final colors = theme.extension<AppColors>();
      expect(colors, isNotNull);
      expect(colors!.ai, isNot(colors.libraryGlow));
      expect(colors.ai, isNot(theme.colorScheme.primary));
    }
  });
}
