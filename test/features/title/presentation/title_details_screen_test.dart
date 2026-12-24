import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_wins.dart';
import 'package:movies/features/title/application/title_actions.dart';
import 'package:movies/features/title/presentation/title_details_screen.dart';
import 'package:movies/features/title/presentation/title_external_launcher.dart';
import 'package:movies/features/title/presentation/title_gallery_screen.dart';
import 'package:movies/features/title/presentation/title_sections.dart';
import 'package:movies/features/title/presentation/title_trailer_playback.dart';
import 'package:movies/features/title/presentation/title_watchlist_dialog.dart';
import 'package:movies/features/watchlists/application/watchlist_providers.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/features/watchlists/domain/watchlist.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/widgets/fsk_logo.dart';
import 'package:movies/shared/widgets/hero_header.dart';
import 'package:movies/shared/widgets/star_rating_input.dart';

import '../../../helpers/animations.dart';
import '../../../helpers/fake_prefs.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

class _MockMessagingTokenService extends Mock
    implements MessagingTokenService {}

void main() {
  testWidgets('scrolling watchlists keeps tile backgrounds out of the footer', (
    tester,
  ) async {
    final theme = AppTheme.lateShow();
    final boundary = GlobalKey();
    final watchlists = List.generate(
      12,
      (index) => Watchlist(
        id: '$index',
        name: 'Liste $index',
        createdAt: DateTime.utc(2026),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUidProvider.overrideWithValue('user-a'),
          watchlistsProvider.overrideWithValue(AsyncData(watchlists)),
          for (final list in watchlists)
            watchlistItemsProvider(list.id)
                .overrideWithValue(const AsyncData(<WatchlistItem>[])),
        ],
        child: RepaintBoundary(
          key: boundary,
          child: MaterialApp(
            theme: theme,
            locale: const Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const TitleWatchlistDialog(
              media: MediaRef(type: MediaType.movie, tmdbId: 268),
              title: 'Batman',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final viewport = find.byType(CustomScrollView);
    final action = find.widgetWithText(TextButton, 'Neue Watchlist');
    final actionRect = tester.getRect(action);
    await tester.drag(viewport, const Offset(0, -117));
    await tester.pumpAndSettle();
    expect(tester.getRect(action), actionRect);
    expect(action.hitTestable(), findsOneWidget);

    final viewportRect = tester.getRect(viewport);
    final surface =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final pixels = (await tester.runAsync(() async {
      final image = await surface.toImage();
      try {
        return (await image.toByteData())!;
      } finally {
        image.dispose();
      }
    }))!;
    final tileArgb = theme.colorScheme.surfaceContainerHighest.toARGB32();
    final tileRgba = ((tileArgb & 0xffffff) << 8) | (tileArgb >> 24);
    final width = surface.size.width.round();
    final x = (viewportRect.right - 20).round();
    final footerColors = {
      for (var y = actionRect.top.ceil(); y < actionRect.bottom.floor(); y++)
        pixels.getUint32((y * width + x) * 4),
    };
    expect(footerColors, isNot(contains(tileRgba)));
  });

  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
  const tv = MediaRef(type: MediaType.tv, tmdbId: 1399);
  const recMedia = MediaRef(type: MediaType.movie, tmdbId: 364);
  final fixedNow = DateTime.utc(2026, 12, 5, 12);
  final addedAt = DateTime.utc(2025, 6, 1);

  final freshSummary = TitleSummary(
    title: 'Batman',
    posterPath: '/batman.jpg',
    year: 1989,
    runtimeMinutes: 126,
    genreIds: const [14, 28],
    fsk: '12',
    voteAverage: 7.2,
    imdbId: 'tt0096895',
    tmdbFetchedAt: fixedNow,
  );

  final fullDetails = TitleDetails(
    ref: media,
    summary: freshSummary,
    overview: 'Der dunkle Ritter beschützt Gotham City vor dem Joker.',
    backdropPath: '/gotham.jpg',
    director: const PersonCredit(personId: 510, name: 'Tim Burton'),
    cast: const [
      CastMember(
        personId: 2232,
        name: 'Michael Keaton',
        character: 'Bruce Wayne / Batman',
      ),
    ],
    youtubeTrailerKeys: const ['dgC9Q0uhX70'],
    providers: const WatchProviders(
      link: 'https://www.themoviedb.org/movie/268/watch?locale=DE',
      flatrate: [WatchProvider(id: 8, name: 'Netflix')],
      rent: [WatchProvider(id: 2, name: 'Apple TV')],
      buy: [WatchProvider(id: 3, name: 'Google Play')],
    ),
    recommendations: [
      RecommendedTitle(
        ref: recMedia,
        summary: TitleSummary(
          title: 'Batmans Rückkehr',
          year: 1992,
          tmdbFetchedAt: fixedNow,
        ),
      ),
    ],
  );

  setUp(disableAnimations);

  Future<void> pumpScreen(
    WidgetTester tester, {
    required FakeFirebaseFirestore firestore,
    required TmdbClient tmdbClient,
    required MessagingTokenService tokenService,
    List<Uri>? launchedUrls,
    MediaRef mediaRef = media,
    TrailerPlayerBuilder? playerBuilder,
    List<bool>? immersiveCalls,
    GoRouter? router,
    ValueChanged<int>? onOpenPerson,
    ValueChanged<MediaRef>? onOpenTitle,
    ValueChanged<int>? onOpenImage,
  }) {
    const channel = MethodChannel('movies/trailer_fullscreen');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'setImmersive');
      immersiveCalls?.add(call.arguments as bool);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(600, 900);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          alertStepMinimumDurationProvider.overrideWithValue(Duration.zero),
          sharedPreferencesProvider.overrideWithValue(FakePrefs()),
          firestoreProvider.overrideWithValue(firestore),
          trailerPlayerProvider.overrideWithValue(
            playerBuilder ??
                (_, _, _) => throw StateError('Unexpected playback'),
          ),
          authStateProvider.overrideWith(
            (ref) => Stream.value(
              const AuthUser(uid: 'user-a', emailVerified: true),
            ),
          ),
          tmdbClientProvider.overrideWith((ref) async => tmdbClient),
          messagingTokenServiceProvider.overrideWithValue(tokenService),
          oscarWinsProvider.overrideWith(
            (ref) async => OscarWins(const {'tt0096895': 1}),
          ),
          clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
          externalUrlLauncherProvider.overrideWithValue((uri) async {
            launchedUrls?.add(uri);
            return true;
          }),
        ],
        child: router != null
            ? MaterialApp.router(
                locale: const Locale('de'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: router,
              )
            : MaterialApp(
                locale: const Locale('de'),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: TitleDetailsScreen(
                  mediaRef: mediaRef,
                  onOpenPerson: onOpenPerson,
                  onOpenTitle: onOpenTitle,
                  onOpenImage: onOpenImage,
                ),
              ),
      ),
    );
  }

  Future<void> scrollTo(
    WidgetTester tester,
    Finder finder, {
    double delta = 200,
  }) async {
    await tester.scrollUntilVisible(
      finder,
      delta,
      scrollable: find.byType(Scrollable).first,
    );
    // Mittig ausrichten: Oben liegt die transparente AppBar über dem Inhalt.
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'shows library data immediately while TMDB is loading without blocking dialog',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      await LibraryRepository(firestore, 'user-a').put(
        LibraryEntry(
          ref: media,
          privateRating: 4,
          addedAt: addedAt,
          updatedAt: addedAt,
          summary: freshSummary,
        ),
      );

      final pendingDetails = Completer<TitleDetails>();
      final tmdb = _MockTmdbClient();
      when(() => tmdb.fetchTitleDetails(media))
          .thenAnswer((_) => pendingDetails.future);
      final tokenService = _MockMessagingTokenService();
      when(tokenService.getToken).thenAnswer((_) async => 'tok-1');

      await pumpScreen(
        tester,
        firestore: firestore,
        tmdbClient: tmdb,
        tokenService: tokenService,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(find.text('Batman'), findsAtLeastNWidgets(1));
      expect(find.text('1989'), findsOneWidget);
      expect(find.text('2h 6min'), findsOneWidget);
      expect(find.text('1 Oscar'), findsOneWidget);
      expect(find.text('4 / 5'), findsOneWidget);
      await scrollTo(tester, find.byType(TitleDetailsSkeleton));
      expect(find.byType(TitleDetailsSkeleton), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    },
  );

  testWidgets(
    'renders full details including JustWatch attribution, links, and navigation',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final tmdb = _MockTmdbClient();
      when(() => tmdb.fetchTitleDetails(media))
          .thenAnswer((_) async => fullDetails);
      final tokenService = _MockMessagingTokenService();
      when(tokenService.getToken).thenAnswer((_) async => 'tok-1');

      final launchedUrls = <Uri>[];
      int? openedPersonId;
      MediaRef? openedTitleRef;

      await pumpScreen(
        tester,
        firestore: firestore,
        tmdbClient: tmdb,
        tokenService: tokenService,
        launchedUrls: launchedUrls,
        onOpenPerson: (id) => openedPersonId = id,
        onOpenTitle: (ref) => openedTitleRef = ref,
      );
      await tester.pumpAndSettle();

      expect(find.text('Batman'), findsAtLeastNWidgets(1));
      final fsk = find.byType(FskLogo);
      final semantics = tester.ensureSemantics();
      try {
        await scrollTo(tester, fsk);
        expect(find.bySemanticsLabel('FSK 12'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
      expect(tester.widget<FskLogo>(fsk).rating, '12');
      await tester.tap(fsk);
      await tester.pumpAndSettle();
      expect(find.textContaining('Offiziell zu alt'), findsOneWidget);
      await tester.tap(find.text('Schließen'));
      await tester.pumpAndSettle();
      expect(find.text('72'), findsOneWidget);
      final scoreSemantics = tester.ensureSemantics();
      await tester.pump();
      expect(find.bySemanticsLabel('TMDB 72'), findsOneWidget);
      scoreSemantics.dispose();
      expect(find.text('1 Oscar'), findsOneWidget);
      await scrollTo(tester, find.text('Fantasy'));
      expect(find.text('Fantasy'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      await scrollTo(
        tester,
        find.text('Der dunkle Ritter beschützt Gotham City vor dem Joker.'),
      );
      expect(
        find.text('Der dunkle Ritter beschützt Gotham City vor dem Joker.'),
        findsOneWidget,
      );

      // Trailer only by rotating: hint, no button.
      await scrollTo(tester, find.textContaining('Gerät drehen'));
      expect(find.textContaining('Gerät drehen'), findsOneWidget);
      expect(find.text('Trailer'), findsNothing);
      expect(find.text('Trailer auf YouTube öffnen'), findsNothing);

      // Director tap navigates to /person/510.
      await scrollTo(tester, find.text('Tim Burton'));
      await tester.tap(find.text('Tim Burton'));
      await tester.pump();
      expect(openedPersonId, 510);

      // Watch providers with mandatory JustWatch attribution and link tap.
      await scrollTo(tester, find.text('Streaming-Daten: JustWatch'));
      expect(find.text('Streaming-Daten: JustWatch'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('Abo'), findsOneWidget);
      expect(find.text('Leihen'), findsOneWidget);
      expect(find.text('Kaufen'), findsOneWidget);

      await scrollTo(tester, find.text('Alle Angebote'));
      await tester.tap(find.text('Alle Angebote'));
      await tester.pump();
      expect(
        launchedUrls,
        contains(
          Uri.parse('https://www.themoviedb.org/movie/268/watch?locale=DE'),
        ),
      );

      // Recommendation tap navigates to recommended title.
      await scrollTo(tester, find.text('Batmans Rückkehr'));
      await tester.tap(find.text('Batmans Rückkehr'));
      await tester.pump();
      expect(openedTitleRef, recMedia);
    },
  );

  testWidgets(
    'landscape starts the first trailer and portrait or navigation pauses it',
    (tester) async {
      final tmdb = _MockTmdbClient();
      when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
        (_) async =>
            fullDetails.copyWith(youtubeTrailerKeys: ['dgC9Q0uhX70', 'second']),
      );
      final launchedUrls = <Uri>[];
      final playback = <(String, bool)>[];
      final immersiveCalls = <bool>[];
      late ValueChanged<TrailerPlaybackStatus> updatePlaybackStatus;
      final router = GoRouter(
        initialLocation: Routes.title(media),
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (_, _) => const Text('Bibliothek'),
          ),
          GoRoute(
            path: Routes.titlePattern,
            builder: (_, _) => const TitleDetailsScreen(mediaRef: media),
          ),
          GoRoute(
            path: '/cover',
            builder: (_, _) => const Text('Andere Seite'),
          ),
        ],
      );
      addTearDown(router.dispose);

      await pumpScreen(
        tester,
        firestore: FakeFirebaseFirestore(),
        tmdbClient: tmdb,
        tokenService: _MockMessagingTokenService(),
        launchedUrls: launchedUrls,
        router: router,
        immersiveCalls: immersiveCalls,
        playerBuilder: (id, playing, onStatusChanged) {
          updatePlaybackStatus = onStatusChanged;
          playback.add((id, playing));
          return const AspectRatio(
            key: ValueKey('fake-trailer'),
            aspectRatio: 16 / 9,
          );
        },
      );
      await tester.pumpAndSettle();
      expect(playback, isEmpty);
      expect(launchedUrls, isEmpty);
      expect(immersiveCalls, isEmpty);

      tester.view.padding = const FakeViewPadding(left: 30, top: 24);
      tester.view.physicalSize = const Size(1200, 540);
      await tester.pump();
      final player = find.byKey(const ValueKey('fake-trailer'));
      final loading = find.bySemanticsLabel('Trailer wird geladen …');
      expect(loading, findsOneWidget);
      expect(tester.getRect(player), const Rect.fromLTWH(0, 0, 1200, 540));
      updatePlaybackStatus(TrailerPlaybackStatus.ready);
      await tester.pump();
      expect(loading, findsNothing);
      updatePlaybackStatus(TrailerPlaybackStatus.started);
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(tester.getRect(player), const Rect.fromLTWH(0, 0, 1200, 540));
      expect(find.byType(AppBar), findsNothing);
      expect(playback.last, ('dgC9Q0uhX70', true));

      tester.view.physicalSize = const Size(600, 900);
      await tester.pumpAndSettle();
      expect(player, findsNothing);
      expect(playback.last, ('dgC9Q0uhX70', false));
      expect(find.byType(AppBar), findsOneWidget);

      tester.view.physicalSize = const Size(900, 600);
      await tester.pumpAndSettle();
      expect(playback.last, ('dgC9Q0uhX70', true));
      unawaited(router.push<void>('/cover'));
      await tester.pumpAndSettle();
      expect(playback.last, ('dgC9Q0uhX70', false));
      expect(immersiveCalls, [true, false, true, false]);
    },
  );

  testWidgets('a stalled trailer can be retried or opened on YouTube', (
    tester,
  ) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final launchedUrls = <Uri>[];
    late ValueChanged<TrailerPlaybackStatus> updatePlaybackStatus;

    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
      launchedUrls: launchedUrls,
      playerBuilder: (_, _, onStatusChanged) {
        updatePlaybackStatus = onStatusChanged;
        return const SizedBox.expand(key: ValueKey('fake-trailer'));
      },
    );
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(900, 600);
    await tester.pump();
    final loading = find.bySemanticsLabel('Trailer wird geladen …');
    expect(loading, findsOneWidget);
    final staleCallback = updatePlaybackStatus;
    await tester.pump(const Duration(seconds: 5));
    updatePlaybackStatus(TrailerPlaybackStatus.ready);
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    expect(loading, findsNothing);
    expect(
      find.bySemanticsLabel('Der Trailer konnte hier nicht gestartet werden.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Erneut versuchen'));
    await tester.pump();
    staleCallback(TrailerPlaybackStatus.failed);
    await tester.pump();
    expect(loading, findsOneWidget);

    updatePlaybackStatus(TrailerPlaybackStatus.attached);
    await tester.pump();
    expect(loading, findsNothing);
    expect(find.byTooltip('Trailer auf YouTube öffnen'), findsNothing);
    updatePlaybackStatus(TrailerPlaybackStatus.failed);
    await tester.pump();
    await tester.tap(find.byTooltip('Trailer auf YouTube öffnen'));
    await tester.pump();
    expect(launchedUrls, [
      Uri.parse('https://www.youtube.com/watch?v=dgC9Q0uhX70'),
    ]);

    updatePlaybackStatus(TrailerPlaybackStatus.started);
    await tester.pump();
    expect(find.byTooltip('Trailer auf YouTube öffnen'), findsNothing);
    updatePlaybackStatus(TrailerPlaybackStatus.ended);
    await tester.pump();
    expect(find.byKey(const ValueKey('fake-trailer')), findsNothing);
    await tester.tap(find.text('Trailer erneut abspielen'));
    await tester.pump();
    expect(loading, findsOneWidget);
  });

  testWidgets('poster keeps its geometry while TV details load', (
    tester,
  ) async {
    final tmdb = _MockTmdbClient();
    final pendingDetails = Completer<TitleDetails>();
    when(() => tmdb.fetchTitleDetails(tv))
        .thenAnswer((_) => pendingDetails.future);

    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
      mediaRef: tv,
    );
    await tester.pumpAndSettle();
    final poster = find.byType(HeroImage);
    final initialRect = tester.getRect(poster);
    expect(initialRect.size, const Size(600, 675));
    expect(find.byType(TitleDetailsSkeleton), findsOneWidget);

    pendingDetails.complete(
      TitleDetails(
        ref: tv,
        summary: freshSummary.copyWith(title: 'Eine Serie', runtimeMinutes: 54),
        numberOfSeasons: 8,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getRect(poster), initialRect);
    expect(tester.widget<HeroImage>(poster).imagePath, '/batman.jpg');
    expect(
      tester.getTopLeft(find.byType(TitleHeaderSection)).dy,
      initialRect.bottom - 40,
    );
    expect(find.text('8 Staffeln'), findsOneWidget);
    expect(find.text('54min'), findsNothing);
  });

  testWidgets('shows the German theatrical release only while upcoming', (
    tester,
  ) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
      (_) async => fullDetails.copyWith(
        germanTheatricalRelease: fixedNow.add(const Duration(days: 20)),
      ),
    );
    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
    );
    await tester.pumpAndSettle();
    final date = fixedNow.add(const Duration(days: 20));
    expect(find.textContaining('Ab '), findsOneWidget);
    expect(find.textContaining('im Kino'), findsOneWidget);
    expect(find.textContaining('${date.day}.'), findsWidgets);
  });

  testWidgets('hides a theatrical release in the past', (tester) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
      (_) async => fullDetails.copyWith(
        germanTheatricalRelease: fixedNow.subtract(const Duration(days: 3)),
      ),
    );
    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('im Kino'), findsNothing);
  });

  testWidgets('shows the gallery and reports the tapped image', (tester) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
      (_) async => fullDetails.copyWith(galleryPaths: ['/a.jpg', '/b.jpg']),
    );
    final opened = <int>[];
    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
      onOpenImage: opened.add,
    );
    await tester.pumpAndSettle();

    final second = find.bySemanticsLabel('Bild 2 von 2 öffnen');
    await scrollTo(tester, second);
    await tester.tap(second);

    expect(opened, [1]);
  });

  testWidgets('rotating inside the gallery does not start the trailer', (
    tester,
  ) async {
    final tmdb = _MockTmdbClient();
    when(
      () => tmdb.fetchTitleDetails(media),
    ).thenAnswer((_) async => fullDetails.copyWith(galleryPaths: ['/a.jpg']));
    final router = GoRouter(
      initialLocation: Routes.title(media),
      routes: [
        GoRoute(
          path: Routes.titlePattern,
          builder: (_, _) => const TitleDetailsScreen(mediaRef: media),
        ),
        GoRoute(
          path: Routes.titleImagesPattern,
          builder: (_, _) => const TitleGalleryScreen(mediaRef: media),
        ),
      ],
    );
    addTearDown(router.dispose);
    // Der voreingestellte Player-Ersatz wirft, sobald eine Wiedergabe startet.
    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
      router: router,
    );
    await tester.pumpAndSettle();

    final image = find.bySemanticsLabel('Bild 1 von 1 öffnen');
    await scrollTo(tester, image);
    await tester.tap(image);
    // Bilder laden in Tests nicht; `pumpAndSettle` würde nicht enden.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    tester.view.physicalSize = const Size(900, 600);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('1 von 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home button goes directly to the library', (tester) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final router = GoRouter(
      initialLocation: Routes.title(media),
      routes: [
        GoRoute(path: Routes.home, builder: (_, _) => const Text('Bibliothek')),
        GoRoute(
          path: Routes.titlePattern,
          builder: (_, _) => const TitleDetailsScreen(mediaRef: media),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpScreen(
      tester,
      firestore: FakeFirebaseFirestore(),
      tmdbClient: tmdb,
      tokenService: _MockMessagingTokenService(),
      router: router,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Zur Bibliothek'));
    await tester.pumpAndSettle();
    expect(find.text('Bibliothek'), findsOneWidget);
  });

  testWidgets('shows localized error state and retries TMDB fetch', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final tmdb = _MockTmdbClient();
    var calls = 0;
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const Failure.network();
      return fullDetails;
    });
    final tokenService = _MockMessagingTokenService();
    when(tokenService.getToken).thenAnswer((_) async => 'tok-1');

    await pumpScreen(
      tester,
      firestore: firestore,
      tmdbClient: tmdb,
      tokenService: tokenService,
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Details konnten nicht geladen werden'));
    expect(find.text('Details konnten nicht geladen werden'), findsOneWidget);
    expect(
      find.text('Keine Verbindung. Bitte später erneut versuchen.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Erneut versuchen'));
    await tester.pumpAndSettle();

    expect(calls, 2);
    await scrollTo(
      tester,
      find.text('Der dunkle Ritter beschützt Gotham City vor dem Joker.'),
    );
    expect(
      find.text('Der dunkle Ritter beschützt Gotham City vor dem Joker.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'adds title to library, rates it, manages watchlists, and toggles alert',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final watchlistRepo = WatchlistRepository(firestore, 'user-a');
      final existingList = await watchlistRepo.create('Klassiker', addedAt);

      final tmdb = _MockTmdbClient();
      when(() => tmdb.fetchTitleDetails(media))
          .thenAnswer((_) async => fullDetails);
      final tokenService = _MockMessagingTokenService();
      when(
        () => tokenService.getToken(
          requestPermission: any(named: 'requestPermission'),
        ),
      ).thenAnswer((_) async => 'device-token-abc');

      await pumpScreen(
        tester,
        firestore: firestore,
        tmdbClient: tmdb,
        tokenService: tokenService,
      );
      await tester.pumpAndSettle();

      // 1) Add to library.
      await scrollTo(tester, find.text('Zur Bibliothek hinzufügen'));
      await tester.tap(find.text('Zur Bibliothek hinzufügen'));
      await tester.pump();

      // The button confirms itself and offers to undo for a few seconds.
      expect(find.text('In der Bibliothek'), findsOneWidget);
      expect(find.text('Rückgängig'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('In der Bibliothek'), findsNothing);

      // Removing is only possible via long press in the library.
      expect(find.text('Zur Bibliothek hinzufügen'), findsNothing);
      expect(find.text('Aus Bibliothek entfernen'), findsNothing);
      await scrollTo(tester, find.text('Eigene Bewertung'));
      expect(find.text('Eigene Bewertung'), findsOneWidget);

      // 2) Tap a full star, clear it, then drag to another half.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final rating = find.byType(StarRatingInput);
      await scrollTo(tester, rating);
      final origin = tester.getTopLeft(rating);
      final at35 = origin + const Offset(3.25 * 48, 24);
      await tester.tapAt(at35);
      await tester.pumpAndSettle();
      expect(find.text('4 / 5'), findsOneWidget);
      await tester.tapAt(at35);
      await tester.pumpAndSettle();
      expect(find.text('0 / 5'), findsOneWidget);

      final gesture = await tester.startGesture(origin + const Offset(12, 24));
      await gesture.moveTo(origin + const Offset(2 * 48, 24));
      await gesture.moveTo(origin + const Offset(4.25 * 48, 24));
      await gesture.up();
      await tester.pumpAndSettle();
      final savedDoc = await tester.runAsync(
        () => firestore.doc('users/user-a/library/movie_268').get(),
      );
      expect(savedDoc?.data()?['privateRating'], 4.5);
      expect(find.text('4,5 / 5'), findsOneWidget);

      // 3) Watchlist dialog: check existing watchlist and create a new one.
      await scrollTo(tester, find.text('Watchlist'), delta: -200);
      await tester.tap(find.text('Watchlist'));
      await tester.pumpAndSettle();

      expect(find.text('Klassiker'), findsOneWidget);
      await tester.tap(find.text('Klassiker'));
      await tester.pump();
      // The tile confirms itself and the dialog stays open for the undo.
      expect(find.text('Hinzugefügt'), findsOneWidget);
      expect(find.text('Rückgängig'), findsOneWidget);
      await tester.pumpAndSettle();

      final existingItemsSnap = await tester.runAsync(
        () => firestore
            .collection('users/user-a/watchlists/${existingList.id}/items')
            .get(),
      );
      expect(existingItemsSnap?.docs.map((d) => d.id), [media.key]);

      expect(find.byType(Dialog), findsNothing);
      // The watchlist tile now shows that the title is on a list.
      expect(find.text('Auf Watchlist'), findsOneWidget);
      await tester.tap(find.text('Auf Watchlist'));
      await tester.pumpAndSettle();
      final existingTile = find.widgetWithText(ListTile, 'Klassiker');
      expect(
        find.descendant(of: existingTile, matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      expect(find.text('Auf der Liste, tippen zum Entfernen'), findsOneWidget);
      // Ein Tipp auf die Liste mit dem Titel entfernt ihn wieder.
      await tester.tap(existingTile);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(
        find.descendant(of: existingTile, matching: find.byIcon(Icons.check)),
        findsNothing,
      );
      final removed = await tester.runAsync(
        () => watchlistRepo.watchItems(existingList.id).first,
      );
      expect(removed, isEmpty);

      await tester.tap(find.text('Neue Watchlist'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('Kommt direkt auf die neue Watchlist'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(find.text('Zur Watchlist hinzufügen'), findsOneWidget);

      await tester.tap(find.text('Neue Watchlist'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Wochenende');
      await tester.pump();
      await tester.tap(find.text('Anlegen und hinzufügen'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Auf Watchlist'), findsOneWidget);
      final newItems = await tester.runAsync(() async {
        final lists = await watchlistRepo.watchAll().first;
        final created = lists.singleWhere((list) => list.name == 'Wochenende');
        return watchlistRepo.watchItems(created.id).first;
      });
      expect(newItems?.map((e) => e.ref), [media]);

      // 4) Alert toggle ON then OFF.
      await tester.tap(find.text('Benachrichtigen'));
      await tester.pumpAndSettle();
      expect(find.text('Benachrichtigung aktiv'), findsOneWidget);
      // Beim ersten Aktivieren erklärt ein Satz, was passiert.
      expect(
        find.textContaining('Du bekommst eine Mitteilung'),
        findsOneWidget,
      );

      var alertsSnap = await tester.runAsync(
        () => firestore.collection('users/user-a/alerts').get(),
      );
      expect(alertsSnap?.docs, hasLength(1));
      expect(alertsSnap?.docs.single.data()['tokens'], ['device-token-abc']);

      await tester.tap(find.text('Benachrichtigung aktiv'));
      await tester.pumpAndSettle();
      expect(find.text('Benachrichtigen'), findsOneWidget);

      alertsSnap = await tester.runAsync(
        () => firestore.collection('users/user-a/alerts').get(),
      );
      expect(alertsSnap?.docs, isEmpty);
    },
  );

  testWidgets('undoing the add to library removes the entry again', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final tokenService = _MockMessagingTokenService();
    when(tokenService.getToken).thenAnswer((_) async => 'tok-1');

    await pumpScreen(
      tester,
      firestore: firestore,
      tmdbClient: tmdb,
      tokenService: tokenService,
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Zur Bibliothek hinzufügen'));
    await tester.tap(find.text('Zur Bibliothek hinzufügen'));
    await tester.pump();
    await tester.tap(find.text('Rückgängig'));
    await tester.pumpAndSettle();

    final doc = await tester.runAsync(
      () => firestore.doc('users/user-a/library/movie_268').get(),
    );
    expect(doc?.exists, isFalse);
    expect(find.text('Zur Bibliothek hinzufügen'), findsOneWidget);
    expect(find.text('In der Bibliothek'), findsNothing);
  });

  testWidgets('undoing the watchlist add keeps the dialog open', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final watchlistRepo = WatchlistRepository(firestore, 'user-a');
    final list = await watchlistRepo.create('Klassiker', addedAt);
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final tokenService = _MockMessagingTokenService();
    when(tokenService.getToken).thenAnswer((_) async => 'tok-1');

    await pumpScreen(
      tester,
      firestore: firestore,
      tmdbClient: tmdb,
      tokenService: tokenService,
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Watchlist'), delta: -200);
    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Klassiker'));
    await tester.pump();
    expect(find.text('Hinzugefügt'), findsOneWidget);

    await tester.tap(find.text('Rückgängig'));
    await tester.pump(const Duration(milliseconds: 300));

    final items = await tester.runAsync(
      () => watchlistRepo.watchItems(list.id).first,
    );
    expect(items, isEmpty);
    expect(find.text('Hinzugefügt'), findsNothing);
    expect(find.text('Zur Watchlist hinzufügen'), findsOneWidget);
  });

  testWidgets('a denied notification permission shows at the alert tile', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final tokenService = _MockMessagingTokenService();
    when(
      () => tokenService.getToken(
        requestPermission: any(named: 'requestPermission'),
      ),
    ).thenAnswer((_) async => null);

    await pumpScreen(
      tester,
      firestore: firestore,
      tmdbClient: tmdb,
      tokenService: tokenService,
    );
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Benachrichtigen'));
    await tester.tap(find.text('Benachrichtigen'));
    await tester.pumpAndSettle();

    expect(find.text('Nicht erlaubt'), findsOneWidget);
    expect(
      find.text('Benachrichtigungen sind auf diesem Gerät nicht erlaubt.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Hinweis schließen'));
    await tester.pumpAndSettle();
    expect(
      find.text('Benachrichtigungen sind auf diesem Gerät nicht erlaubt.'),
      findsNothing,
    );
  });
}
