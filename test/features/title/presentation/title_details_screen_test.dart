import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_wins.dart';
import 'package:movies/features/title/presentation/title_details_screen.dart';
import 'package:movies/features/title/presentation/title_external_launcher.dart';
import 'package:movies/features/title/presentation/title_sections.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/l10n/app_localizations.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

class _MockMessagingTokenService extends Mock
    implements MessagingTokenService {}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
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

  Future<void> pumpScreen(
    WidgetTester tester, {
    required FakeFirebaseFirestore firestore,
    required TmdbClient tmdbClient,
    required MessagingTokenService tokenService,
    List<Uri>? launchedUrls,
    bool autoplayTrailer = false,
    ValueChanged<int>? onOpenPerson,
    ValueChanged<MediaRef>? onOpenTitle,
  }) => tester.pumpWidget(
    ProviderScope(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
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
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: TitleDetailsScreen(
          mediaRef: media,
          autoplayTrailer: autoplayTrailer,
          onOpenPerson: onOpenPerson,
          onOpenTitle: onOpenTitle,
        ),
      ),
    ),
  );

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
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('shows library data immediately while TMDB is loading without blocking dialog', (
    tester,
  ) async {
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
    expect(find.text('126 Min.'), findsOneWidget);
    expect(find.text('1 Oscar'), findsOneWidget);
    expect(find.text('4 / 5'), findsOneWidget);
    await scrollTo(tester, find.byType(TitleDetailsSkeleton));
    expect(find.byType(TitleDetailsSkeleton), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('renders full details including JustWatch attribution, links, and navigation', (
    tester,
  ) async {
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
    await scrollTo(tester, find.text('FSK 12'));
    expect(find.text('FSK 12'), findsOneWidget);
    expect(find.text('TMDB 7.2'), findsOneWidget);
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

    // Trailer button opens YouTube.
    await scrollTo(tester, find.text('Trailer auf YouTube öffnen'));
    await tester.tap(find.text('Trailer auf YouTube öffnen'));
    await tester.pump();
    expect(
      launchedUrls,
      contains(Uri.parse('https://www.youtube.com/watch?v=dgC9Q0uhX70')),
    );

    // Director tap navigates to /person/510.
    await scrollTo(tester, find.text('Tim Burton'));
    await tester.tap(find.text('Tim Burton'));
    await tester.pump();
    expect(openedPersonId, 510);

    // Watch providers with mandatory JustWatch attribution and link tap.
    await scrollTo(tester, find.text('Streaming-Daten: JustWatch'));
    expect(find.text('Streaming-Daten: JustWatch'), findsOneWidget);
    expect(find.text('Flatrate'), findsOneWidget);
    expect(find.text('Leihen'), findsOneWidget);
    expect(find.text('Kaufen'), findsOneWidget);

    await scrollTo(
      tester,
      find.text('Alle Angebote bei TMDB / JustWatch ansehen'),
    );
    await tester.tap(find.text('Alle Angebote bei TMDB / JustWatch ansehen'));
    await tester.pump();
    expect(
      launchedUrls,
      contains(Uri.parse('https://www.themoviedb.org/movie/268/watch?locale=DE')),
    );

    // Recommendation tap navigates to recommended title.
    await scrollTo(tester, find.text('Batmans Rückkehr'));
    await tester.tap(find.text('Batmans Rückkehr'));
    await tester.pump();
    expect(openedTitleRef, recMedia);
  });

  testWidgets('autoplayTrailer opens first trailer automatically once loaded', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final tokenService = _MockMessagingTokenService();
    when(tokenService.getToken).thenAnswer((_) async => 'tok-1');
    final launchedUrls = <Uri>[];

    await pumpScreen(
      tester,
      firestore: firestore,
      tmdbClient: tmdb,
      tokenService: tokenService,
      launchedUrls: launchedUrls,
      autoplayTrailer: true,
    );
    await tester.pumpAndSettle();

    expect(
      launchedUrls,
      [Uri.parse('https://www.youtube.com/watch?v=dgC9Q0uhX70')],
    );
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

  testWidgets('adds title to library, rates it, manages watchlists, and toggles alert', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final watchlistRepo = WatchlistRepository(firestore, 'user-a');
    final existingList = await watchlistRepo.create('Klassiker', addedAt);

    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media))
        .thenAnswer((_) async => fullDetails);
    final tokenService = _MockMessagingTokenService();
    when(() => tokenService.getToken(requestPermission: any(named: 'requestPermission')))
        .thenAnswer((_) async => 'device-token-abc');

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
    await tester.pumpAndSettle();

    expect(find.text('Aus Bibliothek entfernen'), findsOneWidget);
    await scrollTo(tester, find.text('Eigene Bewertung'));
    expect(find.text('Eigene Bewertung'), findsOneWidget);

    // 2) Rate 4 stars (wait for the SnackBar to close so the star button is clear).
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byTooltip('4 Sterne'));
    await tester.tap(find.byTooltip('4 Sterne'));
    await tester.pumpAndSettle();

    final savedDoc = await tester.runAsync(
      () => firestore.doc('users/user-a/library/movie_268').get(),
    );
    expect(savedDoc?.data()?['privateRating'], 4.0);
    expect(find.text('4 / 5'), findsOneWidget);

    // 3) Watchlist dialog: check existing watchlist and create a new one.
    await scrollTo(tester, find.text('Watchlist'), delta: -200);
    await tester.tap(find.text('Watchlist'));
    await tester.pumpAndSettle();

    expect(find.text('Klassiker'), findsOneWidget);
    await tester.tap(find.text('Klassiker'));
    await tester.pumpAndSettle();

    final existingItemsSnap = await tester.runAsync(
      () => firestore
          .collection('users/user-a/watchlists/${existingList.id}/items')
          .get(),
    );
    expect(existingItemsSnap?.docs.map((d) => d.id), [media.key]);

    await tester.tap(find.text('Neue Liste'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Wochenende');
    await tester.tap(find.text('Erstellen'));
    await tester.pumpAndSettle();

    expect(find.text('Wochenende'), findsOneWidget);
    await tester.tap(find.text('Schließen'));
    await tester.pumpAndSettle();

    // 4) Alert toggle ON then OFF.
    await tester.tap(find.text('Benachrichtigen'));
    await tester.pumpAndSettle();
    expect(find.text('Benachrichtigung aktiv'), findsOneWidget);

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
  });
}
