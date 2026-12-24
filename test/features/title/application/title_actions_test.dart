import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/time/clock_provider.dart';
import 'package:movies/features/alerts/application/alert_providers.dart';
import 'package:movies/features/alerts/data/alert_repository.dart';
import 'package:movies/features/alerts/domain/alert.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/title/application/title_actions.dart';
import 'package:movies/features/title/application/title_providers.dart';
import 'package:movies/features/watchlists/application/watchlist_providers.dart';
import 'package:movies/features/watchlists/data/watchlist_repository.dart';
import 'package:movies/features/watchlists/domain/watchlist.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

class _MockLibraryRepository extends Mock implements LibraryRepository {}

class _MockWatchlistRepository extends Mock implements WatchlistRepository {}

class _MockAlertRepository extends Mock implements AlertRepository {}

class _MockMessagingTokenService extends Mock
    implements MessagingTokenService {}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
  final fixedNow = DateTime.utc(2026, 12, 5, 12);
  final addedAt = DateTime.utc(2025, 1, 1);

  final summary = TitleSummary(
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

  final details = TitleDetails(
    ref: media,
    summary: summary,
    overview: 'Gotham City.',
  );

  setUpAll(() {
    registerFallbackValue(media);
    registerFallbackValue(
      WatchlistItem(ref: media, title: 'Batman', addedAt: fixedNow),
    );
    registerFallbackValue(
      LibraryEntry(
        ref: media,
        privateRating: 0,
        addedAt: addedAt,
        updatedAt: addedAt,
        summary: summary,
      ),
    );
    registerFallbackValue(
      Alert(
        ref: media,
        title: 'Batman',
        tokens: const ['t'],
        createdAt: fixedNow,
      ),
    );
  });

  group('titleDetailsProvider', () {
    test(
      'loads details with a single TmdbClient.fetchTitleDetails call',
      () async {
        final tmdb = _MockTmdbClient();
        when(() => tmdb.fetchTitleDetails(media))
            .thenAnswer((_) async => details);

        final container = ProviderContainer(
          overrides: [tmdbClientProvider.overrideWith((ref) async => tmdb)],
        );
        addTearDown(container.dispose);

        final result = await container.read(titleDetailsProvider(media).future);
        expect(result, details);
        verify(() => tmdb.fetchTitleDetails(media)).called(1);
      },
    );
  });

  group('TitleActions library & offline writes', () {
    test(
      'does not block on open write futures and reports async failure',
      () async {
        final repo = _MockLibraryRepository();
        final pendingWrite = Completer<void>();
        when(() => repo.put(any())).thenAnswer((_) => pendingWrite.future);

        final container = ProviderContainer(
          overrides: [
            currentUidProvider.overrideWithValue('user-a'),
            libraryRepositoryProvider.overrideWithValue(repo),
            clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
          ],
        );
        addTearDown(container.dispose);

        final sub = container.listen(titleActionsProvider, (_, _) {});
        addTearDown(sub.close);

        // Returns synchronously without waiting for server ack.
        container
            .read(titleActionsProvider.notifier)
            .addToLibrary(media, summary);
        expect(
          container.read(titleActionsProvider).lastFeedback?.kind,
          TitleActionFeedbackKind.addedToLibrary,
        );
        expect(container.read(titleActionsProvider).lastError, isNull);
        verify(() => repo.put(any())).called(1);

        // Simulate later async write failure.
        pendingWrite.completeError(const Failure.permission());
        await Future<void>.delayed(Duration.zero);

        expect(
          container.read(titleActionsProvider).lastError?.failure,
          const Failure.permission(),
        );
      },
    );

    test('reconcileSummaryIfNeeded writes via LibraryRepository.put preserving rating and addedAt', () async {
      final firestore = FakeFirebaseFirestore();
      final stored = LibraryEntry(
        ref: media,
        privateRating: 4.5,
        addedAt: addedAt,
        updatedAt: addedAt,
        summary: summary.copyWith(voteAverage: 6.8, tmdbFetchedAt: null),
      );
      await LibraryRepository(firestore, 'user-a').put(stored);

      final container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          currentUidProvider.overrideWithValue('user-a'),
          clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(titleActionsProvider, (_, _) {});
      addTearDown(sub.close);

      final triggered = container
          .read(titleActionsProvider.notifier)
          .reconcileSummaryIfNeeded(stored: stored, freshSummary: summary);
      expect(triggered, isTrue);

      // Second call with same freshSummary is deduplicated.
      final secondCall = container
          .read(titleActionsProvider.notifier)
          .reconcileSummaryIfNeeded(stored: stored, freshSummary: summary);
      expect(secondCall, isFalse);

      await Future<void>.delayed(Duration.zero);

      final updated = await LibraryRepository(
        firestore,
        'user-a',
      ).watchEntry(media).first;
      expect(updated, isNotNull);
      expect(updated!.privateRating, 4.5);
      expect(updated.addedAt.toUtc(), addedAt);
      expect(updated.summary.voteAverage, 7.2);
      expect(updated.summary.tmdbFetchedAt?.toUtc(), fixedNow);
    });

    test(
      'watchlist commands provide feedback while writes are pending',
      () async {
        final repository = _MockWatchlistRepository();
        final add = Completer<void>();
        final create = Completer<void>();
        when(() => repository.putItem('existing', any()))
            .thenAnswer((_) => add.future);
        when(() => repository.createWithItem('Abendprogramm', any()))
            .thenAnswer((_) => create.future);
        final container = ProviderContainer(
          overrides: [
            watchlistRepositoryProvider.overrideWithValue(repository),
            currentUidProvider.overrideWithValue('user-a'),
            clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
          ],
        );
        addTearDown(container.dispose);
        final sub = container.listen(titleActionsProvider, (_, _) {});
        addTearDown(sub.close);
        final actions = container.read(titleActionsProvider.notifier);

        actions.addToWatchlist('existing', media: media, title: 'Batman');
        final feedback = sub.read().lastFeedback;
        expect(feedback?.kind, TitleActionFeedbackKind.addedToWatchlist);
        actions.createWatchlistAndAddTitle(
          ' Abendprogramm ',
          media: media,
          title: 'Batman',
        );
        expect(
          sub.read().lastFeedback?.kind,
          TitleActionFeedbackKind.addedToWatchlist,
        );
        expect(sub.read().lastFeedback?.id, isNot(feedback?.id));

        final item = WatchlistItem(
          ref: media,
          title: 'Batman',
          addedAt: fixedNow,
        );
        verify(() => repository.putItem('existing', item)).called(1);
        verify(() => repository.createWithItem('Abendprogramm', item))
            .called(1);
        add.complete();
        create.completeError(const Failure.permission());
        await Future<void>.delayed(Duration.zero);
        expect(sub.read().lastError?.failure, const Failure.permission());
      },
    );
  });

  group('TitleActions alert toggle & multi-tenancy', () {
    test('enables alert via put, adds token on second device, removes token or deletes alert', () async {
      final firestore = FakeFirebaseFirestore();
      final tokenService = _MockMessagingTokenService();
      var deviceToken = 'token-device-1';
      when(
        () => tokenService.getToken(
          requestPermission: any(named: 'requestPermission'),
        ),
      ).thenAnswer((_) async => deviceToken);

      final container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          messagingTokenServiceProvider.overrideWithValue(tokenService),
          alertStepMinimumDurationProvider.overrideWithValue(Duration.zero),
          currentUidProvider.overrideWithValue('user-a'),
          clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
        ],
      );
      addTearDown(container.dispose);

      final alertsSub = container.listen(alertsProvider, (_, _) {});
      final actionsSub = container.listen(titleActionsProvider, (_, _) {});
      addTearDown(alertsSub.close);
      addTearDown(actionsSub.close);

      // 1) Create new alert with token-device-1.
      await container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: media, title: 'Batman');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      var saved = await AlertRepository(firestore, 'user-a').watchAll().first;
      expect(saved, hasLength(1));
      expect(saved.single.tokens, ['token-device-1']);

      // 2) Add a second device token on the same alert.
      deviceToken = 'token-device-2';
      container.invalidate(currentMessagingTokenProvider);
      await container.read(currentMessagingTokenProvider.future);

      await container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: media, title: 'Batman');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      saved = await AlertRepository(firestore, 'user-a').watchAll().first;
      expect(
        saved.single.tokens,
        containsAll(['token-device-1', 'token-device-2']),
      );

      // 3) Toggle off on device 2 -> removes only token-device-2 (alert remains).
      await container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: media, title: 'Batman');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      saved = await AlertRepository(firestore, 'user-a').watchAll().first;
      expect(saved, hasLength(1));
      expect(saved.single.tokens, ['token-device-1']);

      // 4) Toggle off on device 1 -> last token removed -> alert deleted.
      deviceToken = 'token-device-1';
      container.invalidate(currentMessagingTokenProvider);
      await container.read(currentMessagingTokenProvider.future);

      await container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: media, title: 'Batman');
      await Future<void>.delayed(const Duration(milliseconds: 10));

      saved = await AlertRepository(firestore, 'user-a').watchAll().first;
      expect(saved, isEmpty);
    });

    test('reports permission denied when token service returns null', () async {
      final alertRepo = _MockAlertRepository();
      final tokenService = _MockMessagingTokenService();
      when(
        () => tokenService.getToken(
          requestPermission: any(named: 'requestPermission'),
        ),
      ).thenAnswer((_) async => null);

      final container = ProviderContainer(
        overrides: [
          messagingTokenServiceProvider.overrideWithValue(tokenService),
          alertStepMinimumDurationProvider.overrideWithValue(Duration.zero),
          alertRepositoryProvider.overrideWithValue(alertRepo),
          alertsProvider.overrideWithValue(const AsyncData([])),
          currentUidProvider.overrideWithValue('user-a'),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen(titleActionsProvider, (_, _) {});
      addTearDown(sub.close);

      await container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: media, title: 'Batman');

      expect(
        container.read(titleActionsProvider).lastFeedback?.kind,
        TitleActionFeedbackKind.alertPermissionDenied,
      );
      verifyNever(() => alertRepo.put(any()));
      verifyNever(() => alertRepo.addToken(any(), any()));
    });

    test('UID switch A -> B isolates alerts and drops in-flight alert toggle for A', () async {
      final firestore = FakeFirebaseFirestore();
      await AlertRepository(firestore, 'user-a').put(
        Alert(
          ref: media,
          title: 'Batman',
          tokens: const ['shared-device-token'],
          createdAt: fixedNow,
        ),
      );

      final auth = StreamController<AuthUser?>.broadcast();
      addTearDown(auth.close);

      final permissionCompleter = Completer<String?>();
      final tokenService = _MockMessagingTokenService();
      when(tokenService.getToken)
          .thenAnswer((_) async => 'shared-device-token');
      when(() => tokenService.getToken(requestPermission: true))
          .thenAnswer((_) => permissionCompleter.future);

      final container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          messagingTokenServiceProvider.overrideWithValue(tokenService),
          alertStepMinimumDurationProvider.overrideWithValue(Duration.zero),
          authStateProvider.overrideWith((ref) => auth.stream),
          clockProvider.overrideWithValue(Clock.fixed(fixedNow)),
        ],
      );
      addTearDown(container.dispose);

      final activeSub = container.listen(
        isTitleAlertActiveProvider(media),
        (_, _) {},
      );
      final actionsSub = container.listen(titleActionsProvider, (_, _) {});
      addTearDown(activeSub.close);
      addTearDown(actionsSub.close);

      auth.add(const AuthUser(uid: 'user-a', emailVerified: true));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(container.read(isTitleAlertActiveProvider(media)), isTrue);

      // Start an alert toggle for another title while A is signed in.
      const otherMedia = MediaRef(type: MediaType.tv, tmdbId: 1399);
      final inFlight = container
          .read(titleActionsProvider.notifier)
          .toggleAlert(media: otherMedia, title: 'Game of Thrones');

      // Switch directly to user B before permission resolves.
      auth.add(const AuthUser(uid: 'user-b', emailVerified: true));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // B must NOT see A's alert.
      expect(container.read(isTitleAlertActiveProvider(media)), isFalse);

      // Now complete A's permission request: it must NOT write to user B!
      permissionCompleter.complete('shared-device-token');
      await inFlight;
      await Future<void>.delayed(const Duration(milliseconds: 20));

      final bAlerts = await AlertRepository(
        firestore,
        'user-b',
      ).watchAll().first;
      expect(bAlerts, isEmpty);
    });
  });
}
