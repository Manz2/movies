import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/person.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/person/presentation/person_screen.dart';
import 'package:movies/l10n/app_localizations.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

const _refBatman = MediaRef(type: MediaType.movie, tmdbId: 268);
const _refWednesday = MediaRef(type: MediaType.tv, tmdbId: 1399);

final _longBio = List.filled(
  5,
  'Tim Burton prägte das moderne Fantasy-Kino.',
).join(' ');

final _person = PersonDetails(
  personId: 510,
  name: 'Tim Burton',
  biography: _longBio,
  birthday: DateTime.utc(1958, 8, 25),
  filmography: const [
    PersonFilmographyEntry(
      ref: _refWednesday,
      title: 'Wednesday',
      year: 2022,
      characters: ['Gastrolle'],
    ),
    PersonFilmographyEntry(
      ref: _refBatman,
      title: 'Batman',
      year: 1989,
      isDirector: true,
      characters: ['Cameo'],
    ),
  ],
);

LibraryEntry _libraryEntry(MediaRef ref, String title) => LibraryEntry(
  ref: ref,
  privateRating: 5,
  addedAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  summary: TitleSummary(title: title),
);

void main() {
  late _MockTmdbClient client;

  setUp(() {
    client = _MockTmdbClient();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    int personId = 510,
    List<LibraryEntry> libraryEntries = const [],
    List<String>? navigatedLocations,
  }) {
    final router = GoRouter(
      initialLocation: Routes.person(personId),
      routes: [
        GoRoute(
          path: Routes.personPath,
          builder: (_, state) {
            final id = int.tryParse(state.pathParameters['id'] ?? '');
            if (id == null || id <= 0) return const InvalidPersonScreen();
            return PersonScreen(personId: id);
          },
        ),
        GoRoute(
          path: '/title/:type/:id',
          builder: (_, state) {
            navigatedLocations?.add(state.uri.toString());
            return Scaffold(body: Text('Title ${state.uri}'));
          },
        ),
      ],
    );

    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => client),
          libraryProvider.overrideWithValue(AsyncData(libraryEntries)),
          clockProvider.overrideWithValue(
            Clock.fixed(DateTime.utc(2026, 12, 5)),
          ),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
  }

  testWidgets('zeigt Skeleton ohne blockierenden Dialog während des Ladens', (
    tester,
  ) async {
    final completer = Completer<PersonDetails>();
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) => completer.future);

    await pumpApp(tester);
    await tester.pump();

    expect(find.bySemanticsLabel('Lädt …'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);

    completer.complete(_person);
    await tester.pumpAndSettle();

    expect(find.text('Tim Burton'), findsWidgets);
  });

  testWidgets('zeigt Fehlerzustand und lädt bei Retry neu', (tester) async {
    var fail = true;
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async {
      if (fail) throw const Failure.tmdb(500);
      return _person;
    });

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Person konnte nicht geladen werden'), findsOneWidget);
    expect(
      find.text('Die Filmdaten konnten nicht geladen werden.'),
      findsOneWidget,
    );

    fail = false;
    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();

    expect(find.text('Tim Burton'), findsWidgets);
  });

  testWidgets('zeigt Lebensdaten, aufklappbare Biografie, Bibliothek zuerst und Navigation', (
    tester,
  ) async {
    final locations = <String>[];
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(
      tester,
      libraryEntries: [_libraryEntry(_refBatman, 'Batman')],
      navigatedLocations: locations,
    );
    await tester.pumpAndSettle();

    expect(find.text('Geboren am 25.08.1958 (68 Jahre)'), findsOneWidget);
    expect(find.text('Mehr anzeigen'), findsOneWidget);
    await tester.tap(find.text('Mehr anzeigen'));
    await tester.pumpAndSettle();
    expect(find.text('Weniger anzeigen'), findsOneWidget);

    // Batman (in Bibliothek) steht über Wednesday.
    final batmanY = tester.getTopLeft(find.text('Batman')).dy;
    final wednesdayY = tester.getTopLeft(find.text('Wednesday')).dy;
    expect(batmanY, lessThan(wednesdayY));
    expect(find.text('In Bibliothek'), findsOneWidget);
    expect(find.text('Regie · Cameo'), findsOneWidget);

    await tester.tap(find.text('Batman'));
    await tester.pumpAndSettle();
    expect(locations, ['/title/movie/268']);
  });
}
