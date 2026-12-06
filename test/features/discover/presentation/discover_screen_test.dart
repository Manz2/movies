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
import 'package:movies/core/network/tmdb/tmdb_discover_mapper.dart';
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/ai_search/application/ai_search_providers.dart';
import 'package:movies/features/discover/presentation/discover_screen.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/widgets/library_glow.dart';
import 'package:movies/shared/widgets/library_membership_badge.dart';

import '../../../helpers/fake_prefs.dart';
import '../../../helpers/fixtures.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

const _refBatman = MediaRef(type: MediaType.movie, tmdbId: 268);
const _refGot = MediaRef(type: MediaType.tv, tmdbId: 1399);

const _batmanResult = DiscoverResult.title(
  ref: _refBatman,
  summary: TitleSummary(title: 'Batman', year: 1989, voteAverage: 7.2),
);

const _gotResult = DiscoverResult.title(
  ref: _refGot,
  summary: TitleSummary(title: 'Game of Thrones', year: 2011, voteAverage: 8.4),
);

const _burtonResult = DiscoverResult.person(
  personId: 510,
  name: 'Tim Burton',
  knownForDepartment: 'Directing',
);

LibraryEntry _libraryEntry(MediaRef ref, String title) => LibraryEntry(
  ref: ref,
  privateRating: 4.5,
  addedAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  summary: TitleSummary(title: title),
);

void main() {
  late _MockTmdbClient client;

  setUp(() {
    client = _MockTmdbClient();
    when(() => client.fetchPopular(MediaType.movie))
        .thenAnswer((_) async => const [_batmanResult]);
    when(() => client.fetchPopular(MediaType.tv))
        .thenAnswer((_) async => const [_gotResult]);
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    List<LibraryEntry> libraryEntries = const [],
    List<String>? navigatedLocations,
    ThemeData? theme,
  }) {
    final router = GoRouter(
      initialLocation: Routes.discover,
      routes: [
        GoRoute(
          path: Routes.discover,
          builder: (_, _) => const DiscoverScreen(),
        ),
        GoRoute(
          path: '/title/:type/:id',
          builder: (_, state) {
            navigatedLocations?.add(state.uri.toString());
            return Scaffold(appBar: AppBar(), body: Text('Title ${state.uri}'));
          },
        ),
        GoRoute(
          path: Routes.personPath,
          builder: (_, state) {
            navigatedLocations?.add(state.uri.toString());
            return Scaffold(body: Text('Person ${state.uri}'));
          },
        ),
      ],
    );

    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => client),
          // Der Einführungshinweis zur KI-Suche hat eigene Tests.
          sharedPreferencesProvider.overrideWithValue(
            FakePrefs()..values[DeviceSettingsKeys.aiSearchIntroSeen] = true,
          ),
          libraryProvider.overrideWithValue(AsyncData(libraryEntries)),
          // Die KI-Suche hat eigene Tests; hier springt sie nicht an.
          aiSearchProvider.overrideWith((ref, query) async => null),
        ],
        child: MaterialApp.router(
          theme: theme,
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
  }

  testWidgets('zeigt großen Film, beide Reihen und markiert Bibliothekstitel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final locations = <String>[];

    await pumpApp(
      tester,
      libraryEntries: [_libraryEntry(_refBatman, 'Batman')],
      navigatedLocations: locations,
    );
    await tester.pumpAndSettle();

    expect(find.text('Beliebte Filme'), findsOneWidget);
    expect(find.text('Beliebte Serien'), findsOneWidget);
    expect(find.text('Gerade beliebt · 1989 · ★ 72'), findsOneWidget);
    expect(find.text('Game of Thrones'), findsOneWidget);
    expect(find.byType(LibraryMembershipBadge), findsOneWidget);
    expect(find.byType(LibraryGlow), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('discover-featured')));
    await tester.pumpAndSettle();
    expect(locations, ['/title/movie/268']);
  });

  for (final theme in [AppTheme.matinee(), AppTheme.lateShow()]) {
    testWidgets(
      'zeigt Suchbewertung und grünes Leuchten bei ${theme.brightness}',
      (tester) async {
        final results = mapMultiSearchResults(
          TmdbMultiSearchResponseDto.fromJson(
            loadJsonFixture('tmdb/search_multi.json'),
          ),
        );
        when(() => client.searchMulti('bat')).thenAnswer((_) async => results);

        await pumpApp(
          tester,
          libraryEntries: [_libraryEntry(_refBatman, 'Batman')],
          theme: theme,
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'bat');
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Film · 1989 · ★ 72'), findsOneWidget);
        expect(find.byType(LibraryGlow), findsOneWidget);
        expect(
          find.bySemanticsLabel('Batman, Film · 1989 · ★ 72, In Bibliothek'),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('debounced Suche nach 300 ms, keine Treffer und Clear-Button', (
    tester,
  ) async {
    when(() => client.searchMulti('unbekannt'))
        .thenAnswer((_) async => const []);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'unbekannt');
    await tester.pump(const Duration(milliseconds: 200));
    verifyNever(() => client.searchMulti(any()));

    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    verify(() => client.searchMulti('unbekannt')).called(1);
    expect(find.text('Keine Treffer'), findsOneWidget);
    expect(
      find.text(
        'Für „unbekannt“ wurden keine Filme, Serien oder Personen gefunden.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Suche leeren'));
    await tester.pumpAndSettle();

    expect(find.text('Beliebte Filme'), findsOneWidget);
  });

  testWidgets('zeigt lokalisierten Fehlerzustand und lädt bei Retry neu', (
    tester,
  ) async {
    var fail = true;
    when(() => client.fetchPopular(MediaType.movie)).thenAnswer((_) async {
      if (fail) throw const Failure.network();
      return const [_batmanResult];
    });

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Inhalte konnten nicht geladen werden'), findsOneWidget);
    expect(
      find.text('Keine Verbindung. Bitte später erneut versuchen.'),
      findsOneWidget,
    );

    fail = false;
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();

    expect(find.text('Beliebte Filme'), findsOneWidget);
  });

  testWidgets(
    'navigiert bei Tap auf Titel zu /title/... und auf Person zu /person/...',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final locations = <String>[];
      when(() => client.searchMulti('tim'))
          .thenAnswer((_) async => const [_batmanResult, _burtonResult]);

      await pumpApp(tester, navigatedLocations: locations);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'tim');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batman'));
      await tester.pumpAndSettle();
      expect(locations, ['/title/movie/268']);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tim Burton'));
      await tester.pumpAndSettle();
      expect(locations, ['/title/movie/268', '/person/510']);
    },
  );
}
