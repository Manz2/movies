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
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';
import 'package:movies/core/network/tmdb/tmdb_person_mapper.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/person/presentation/person_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/widgets/hero_header.dart';
import 'package:movies/shared/widgets/home_app_bar_button.dart';
import 'package:movies/shared/widgets/library_glow.dart';
import 'package:movies/shared/widgets/meta_chip.dart';

import '../../../helpers/animations.dart';
import '../../../helpers/fixtures.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

const _refBatman = MediaRef(type: MediaType.movie, tmdbId: 268);

final _longBio = List.filled(
  5,
  'Tim Burton prägte das moderne Fantasy-Kino.',
).join(' ');

final _person = mapPersonDetails(
  TmdbPersonDetailsDto.fromJson(
    loadJsonFixture('tmdb/person_510_details.json'),
  ),
).copyWith(biography: _longBio);

LibraryEntry _libraryEntry(MediaRef ref, String title) => LibraryEntry(
  ref: ref,
  privateRating: 5,
  addedAt: DateTime.utc(2026, 1, 1),
  updatedAt: DateTime.utc(2026, 1, 1),
  summary: TitleSummary(title: title),
);

/// Setzt Fenster und `MediaQuery` gemeinsam auf [size].
void _useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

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
    disableAnimations();
    final router = GoRouter(
      initialLocation: Routes.person(personId),
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(body: Text('Bibliothek')),
        ),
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
    when(() => client.fetchPersonDetails(510))
        .thenAnswer((_) => completer.future);

    await pumpApp(tester);
    await tester.pump();

    expect(find.bySemanticsLabel('Lädt …'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);

    completer.complete(_person);
    await tester.pumpAndSettle();

    expect(find.text('Tim Burton'), findsWidgets);
  });

  testWidgets('zeigt ohne Profilbild ein fertiges Papierplakat', (
    tester,
  ) async {
    when(() => client.fetchPersonDetails(510))
        .thenAnswer((_) async => _person.copyWith(profilePath: null));

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('TB'), findsOneWidget);
    expect(find.bySemanticsLabel('Kein Profilbild verfügbar'), findsOneWidget);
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

  testWidgets('zeigt das Profilfoto als Kopf mit Name und Eckdaten', (
    tester,
  ) async {
    _useScreen(tester, const Size(390, 1600));
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    final photo = find.byType(HeroImage);
    final photoRect = tester.getRect(photo);
    final width = tester.getSize(find.byType(Scaffold)).width;
    expect(photoRect.top, 0);
    expect(photoRect.width, width);
    // Das Porträt wird nicht beschnitten.
    expect(photoRect.height, width * 1.5);
    expect(tester.widget<HeroImage>(photo).imagePath, _person.profilePath);

    final name = find.descendant(
      of: find.byType(CustomScrollView),
      matching: find.text('Tim Burton'),
    );
    expect(tester.getTopLeft(name).dy, photoRect.bottom - 40);
    expect(find.widgetWithText(MetaChip, 'Regie'), findsOneWidget);
    expect(find.text('68 Jahre'), findsOneWidget);
    expect(find.text('* 25.08.1958'), findsOneWidget);

    final expand = find.text('Mehr anzeigen');
    await tester.ensureVisible(expand);
    await tester.tap(expand);
    await tester.pumpAndSettle();
    expect(find.text('Weniger anzeigen'), findsOneWidget);
  });

  testWidgets('nennt bei Verstorbenen das Alter zum Todestag', (tester) async {
    when(() => client.fetchPersonDetails(510)).thenAnswer(
      (_) async => _person.copyWith(deathday: DateTime.utc(2000, 1, 1)),
    );

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('41 Jahre'), findsOneWidget);
    expect(find.text('† 01.01.2000'), findsOneWidget);
  });

  testWidgets('zeigt Bibliothekstitel zuerst und leuchtend im Raster', (
    tester,
  ) async {
    _useScreen(tester, const Size(390, 1600));
    final locations = <String>[];
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(
      tester,
      libraryEntries: [_libraryEntry(_refBatman, 'Batman')],
      navigatedLocations: locations,
    );
    await tester.pumpAndSettle();

    final batman = find.text('Batman');
    final wednesday = find.text('Wednesday');
    expect(
      tester.getTopLeft(batman).dx,
      lessThan(tester.getTopLeft(wednesday).dx),
    );
    expect(find.text('Regie · Cameo · Reporter'), findsOneWidget);
    expect(find.text('Gastrolle'), findsOneWidget);

    expect(find.byType(LibraryGlow), findsOneWidget);
    expect(
      find.descendant(of: find.byType(LibraryGlow), matching: batman),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^Batman, .*In Bibliothek$')),
      findsOneWidget,
    );

    await tester.tap(batman);
    await tester.pumpAndSettle();
    expect(locations, ['/title/movie/268']);
  });

  testWidgets('filtert die Filmografie nach Filmen und Serien', (tester) async {
    _useScreen(tester, const Size(390, 1600));
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    final movies = find.widgetWithText(ChoiceChip, 'Filme');
    final series = find.widgetWithText(ChoiceChip, 'Serien');

    await tester.tap(movies);
    await tester.pumpAndSettle();
    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Wednesday'), findsNothing);

    await tester.tap(series);
    await tester.pumpAndSettle();
    expect(find.text('Batman'), findsNothing);
    expect(find.text('Wednesday'), findsOneWidget);

    await tester.tap(series);
    await tester.pumpAndSettle();
    expect(find.text('Batman'), findsOneWidget);
    expect(find.text('Wednesday'), findsOneWidget);
  });

  testWidgets('zeigt ohne Bibliothekstitel kein Leuchten', (tester) async {
    _useScreen(tester, const Size(320, 1600));
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.text('Wednesday'), findsOneWidget);
    expect(find.byType(LibraryGlow), findsNothing);
  });

  testWidgets('öffnet die Bibliothek über den Home-Knopf in der AppBar', (
    tester,
  ) async {
    when(() => client.fetchPersonDetails(510)).thenAnswer((_) async => _person);

    await pumpApp(tester);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(HomeAppBarButton),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(HomeAppBarButton));
    await tester.pumpAndSettle();

    expect(find.text('Bibliothek'), findsOneWidget);
    expect(find.byType(PersonScreen), findsNothing);
  });
}
