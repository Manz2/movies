import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';
import 'package:movies/core/network/tmdb/tmdb_person_mapper.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/person/presentation/person_gallery_screen.dart';
import 'package:movies/features/person/presentation/person_gallery_section.dart';
import 'package:movies/features/person/presentation/person_screen.dart';
import 'package:movies/features/person/presentation/portrait_placeholder.dart';
import 'package:movies/l10n/app_localizations.dart';

import '../../../helpers/fixtures.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  final person = mapPersonDetails(
    TmdbPersonDetailsDto.fromJson(
      loadJsonFixture('tmdb/person_510_details.json'),
    ),
  );

  List<String> paths(int count) => [
    for (var i = 0; i < count; i++) '/photo$i.jpg',
  ];

  /// Bilder laden in Tests nicht; `pumpAndSettle` würde nicht enden.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void usePhone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
    addTearDown(tester.view.reset);
  }

  Future<List<int>> pumpSection(WidgetTester tester, int count) async {
    final opened = <int>[];
    usePhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PersonGallerySection(
            paths: paths(count),
            onOpenImage: opened.add,
          ),
        ),
      ),
    );
    return opened;
  }

  testWidgets('title backdrops follow the portraits in the gallery', (
    tester,
  ) async {
    final opened = <int>[];
    usePhone(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: PersonGallerySection(
            paths: paths(2),
            backdropPaths: const ['/b0.jpg', '/b1.jpg'],
            onOpenImage: opened.add,
          ),
        ),
      ),
    );
    await settle(tester);

    await tester.tap(find.bySemanticsLabel('Bild 4 von 4 öffnen'));
    expect(opened, [3]);
  });

  Future<GoRouter> pumpRoutes(
    WidgetTester tester, {
    required String location,
    required int photoCount,
  }) async {
    usePhone(tester);
    final tmdb = _MockTmdbClient();
    when(
      () => tmdb.fetchPersonDetails(510),
    ).thenAnswer((_) async => person.copyWith(photoPaths: paths(photoCount)));
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: Routes.personPath,
          builder: (_, _) => const PersonScreen(personId: 510),
        ),
        GoRoute(
          path: Routes.personImagesPattern,
          builder: (_, state) => PersonGalleryScreen(
            personId: 510,
            initialIndex: int.parse(state.uri.queryParameters['start']!),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tmdbClientProvider.overrideWith((_) async => tmdb),
          libraryProvider.overrideWithValue(const AsyncData([])),
        ],
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
    return router;
  }

  test('mapper keeps the TMDB order without duplicates and blanks', () {
    expect(person.photoPaths, ['/photo1.jpg', '/photo2.jpg']);
  });

  testWidgets('mosaic shows five photos and names the hidden ones', (
    tester,
  ) async {
    final opened = await pumpSection(tester, 14);

    expect(find.text('+9'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bild 1 von 14 öffnen'));
    await tester.tap(find.bySemanticsLabel('Bild 4 von 14 öffnen'));
    await tester.tap(find.bySemanticsLabel('Alle 14 Bilder ansehen'));

    expect(opened, [0, 3, 4]);
  });

  for (final count in [2, 3, 4, 5]) {
    testWidgets('mosaic with $count photos has no overlay', (tester) async {
      await pumpSection(tester, count);

      for (var i = 1; i <= count; i++) {
        expect(
          find.bySemanticsLabel('Bild $i von $count öffnen'),
          findsOneWidget,
        );
      }
      expect(find.textContaining('+'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('person page hides the section for a single photo', (
    tester,
  ) async {
    await pumpRoutes(tester, location: Routes.person(510), photoCount: 1);

    expect(find.byType(PersonGallerySection), findsNothing);
  });

  testWidgets('tapping a photo opens the viewer and closes again', (
    tester,
  ) async {
    await pumpRoutes(tester, location: Routes.person(510), photoCount: 3);
    final second = find.bySemanticsLabel('Bild 2 von 3 öffnen');
    await tester.scrollUntilVisible(
      second,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(second);
    await settle(tester);
    await tester.tap(second);
    await settle(tester);

    expect(find.text('2 von 3'), findsOneWidget);
    expect(find.byType(PortraitPlaceholder), findsWidgets);

    await tester.tap(find.byType(CloseButton));
    await settle(tester);
    expect(find.byType(PersonGallerySection), findsOneWidget);
  });

  testWidgets('viewer without photos says so', (tester) async {
    await pumpRoutes(tester, location: Routes.personImages(510), photoCount: 0);

    expect(find.text('TB'), findsOneWidget);
    expect(find.text('Keine Fotos vorhanden.'), findsOneWidget);
  });
}
