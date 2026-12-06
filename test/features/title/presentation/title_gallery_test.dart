import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/title/presentation/title_gallery_screen.dart';
import 'package:movies/features/title/presentation/title_gallery_section.dart';
import 'package:movies/features/title/presentation/title_placeholder.dart';
import 'package:movies/l10n/app_localizations.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);

  List<String> paths(int count) => [
    for (var i = 0; i < count; i++) '/image$i.jpg',
  ];

  Widget app(Widget home, {ThemeData? theme}) => MaterialApp(
    theme: theme,
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Future<List<int>> pumpSection(WidgetTester tester, int count) async {
    final opened = <int>[];
    // Hochformat wie auf dem Handy, damit alle Kacheln sichtbar sind.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Scaffold(
          body: TitleGallerySection(
            paths: paths(count),
            onOpenImage: opened.add,
          ),
        ),
      ),
    );
    return opened;
  }

  Future<void> pumpGallery(
    WidgetTester tester,
    Widget child,
    int count, {
    MediaRef ref = media,
  }) {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(ref)).thenAnswer(
      (_) async => TitleDetails(
        ref: ref,
        summary: const TitleSummary(title: 'Batman'),
        galleryPaths: paths(count),
      ),
    );
    return tester.pumpWidget(
      ProviderScope(
        overrides: [tmdbClientProvider.overrideWith((ref) async => tmdb)],
        child: child,
      ),
    );
  }

  /// Bilder laden in Tests nicht; `pumpAndSettle` würde nicht enden.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('mosaic names the hidden images and opens the tapped one', (
    tester,
  ) async {
    final opened = await pumpSection(tester, 24);

    expect(find.text('+21'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Bild 1 von 24 öffnen'));
    await tester.tap(find.bySemanticsLabel('Bild 2 von 24 öffnen'));
    await tester.tap(find.bySemanticsLabel('Alle 24 Bilder ansehen'));
    expect(find.text('+21'), findsOneWidget);

    expect(opened, [0, 1, 2]);
  });

  for (final count in [1, 2, 3]) {
    testWidgets('mosaic with $count images has no overlay', (tester) async {
      await pumpSection(tester, count);

      for (var i = 1; i <= count; i++) {
        expect(
          find.bySemanticsLabel('Bild $i von $count öffnen'),
          findsOneWidget,
        );
      }
      expect(find.textContaining('+'), findsNothing);
    });
  }

  testWidgets('mosaic is empty without images', (tester) async {
    await pumpSection(tester, 0);

    expect(find.text('Bilder'), findsNothing);
  });

  testWidgets('empty viewer shows a paper poster and settles', (tester) async {
    await pumpGallery(
      tester,
      app(const TitleGalleryScreen(mediaRef: media)),
      0,
    );
    await tester.pumpAndSettle();

    expect(find.text('B'), findsOneWidget);
    expect(find.text('Keine Bilder vorhanden.'), findsOneWidget);
    expect(find.byType(TitlePlaceholder), findsNothing);
  });

  testWidgets('paper poster keeps Matinee colors in the dark viewer', (
    tester,
  ) async {
    final theme = AppTheme.matinee();
    await pumpGallery(
      tester,
      app(const TitleGalleryScreen(mediaRef: media), theme: theme),
      0,
    );
    await tester.pumpAndSettle();

    final label = tester.widget<Text>(find.text('Keine Bilder vorhanden.'));
    expect(label.style?.color, theme.colorScheme.onSurface);
    final toolbar = tester.element(find.byType(AppBar));
    expect(Theme.of(toolbar).brightness, Brightness.dark);
  });

  for (final type in MediaType.values) {
    testWidgets('large ${type.name} image uses the title loading animation', (
      tester,
    ) async {
      final ref = MediaRef(type: type, tmdbId: 268);
      await pumpGallery(
        tester,
        app(TitleGalleryScreen(mediaRef: ref)),
        1,
        ref: ref,
      );
      await settle(tester);

      final finder = find.byType(TitlePlaceholder);
      expect(finder, findsOneWidget);
      final placeholder = tester.widget<TitlePlaceholder>(finder);
      expect(placeholder.type, type);
      expect(placeholder.animate, isTrue);
      expect(placeholder.background, Colors.black);
      final size = tester.getSize(finder);
      expect(size.aspectRatio, closeTo(16 / 9, 0.001));
      expect(tester.getCenter(finder), tester.getCenter(find.byType(PageView)));
    });
  }

  testWidgets('gallery starts at the given image and swipes on', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 900);
    addTearDown(tester.view.reset);
    await pumpGallery(
      tester,
      app(const TitleGalleryScreen(mediaRef: media, initialIndex: 2)),
      5,
    );
    await settle(tester);
    expect(find.text('3 von 5'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-500, 0), 1500);
    await settle(tester);
    expect(find.text('4 von 5'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Bild 1 von 5 öffnen'));
    await settle(tester);
    expect(find.text('1 von 5'), findsOneWidget);
  });

  testWidgets('gallery clamps an index outside of the list', (tester) async {
    await pumpGallery(
      tester,
      app(const TitleGalleryScreen(mediaRef: media, initialIndex: 99)),
      3,
    );
    await settle(tester);

    expect(find.text('3 von 3'), findsOneWidget);
  });

  testWidgets('landscape hides the thumbnails and keeps the image', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 900);
    addTearDown(tester.view.reset);
    await pumpGallery(
      tester,
      app(const TitleGalleryScreen(mediaRef: media, initialIndex: 1)),
      3,
    );
    await settle(tester);
    expect(find.bySemanticsLabel('Bild 1 von 3 öffnen'), findsOneWidget);

    tester.view.physicalSize = const Size(900, 600);
    await settle(tester);

    expect(find.bySemanticsLabel('Bild 1 von 3 öffnen'), findsNothing);
    expect(find.text('2 von 3'), findsOneWidget);
  });

  testWidgets('gallery route reads the start index and closes again', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('Detail')),
        GoRoute(
          path: Routes.titleImagesPattern,
          builder: (_, state) => TitleGalleryScreen(
            mediaRef: media,
            initialIndex: int.parse(state.uri.queryParameters['start']!),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpGallery(
      tester,
      MaterialApp.router(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
      4,
    );
    router.push<void>(Routes.titleImages(media, start: 1)).ignore();
    await settle(tester);
    expect(find.text('2 von 4'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await settle(tester);
    expect(find.text('Detail'), findsOneWidget);
  });
}
