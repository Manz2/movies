import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/app.dart';
import 'package:movies/app/crashlytics_user.dart';
import 'package:movies/app/router.dart';
import 'package:movies/app/splash_screen.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/alerts/application/push_providers.dart';
import 'package:movies/features/alerts/domain/push_notifications.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/application/email_verification.dart';
import 'package:movies/features/auth/domain/auth_repository.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/auth/presentation/auth_form_screen.dart';
import 'package:movies/features/auth/presentation/verify_email_screen.dart';
import 'package:movies/features/discover/presentation/discover_screen.dart';
import 'package:movies/features/library/data/library_repository.dart';
import 'package:movies/features/library/domain/library_entry.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_wins.dart';
import 'package:movies/features/person/presentation/person_screen.dart';
import 'package:movies/features/settings/application/legacy_user_prefs_migration.dart';
import 'package:movies/features/title/presentation/title_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Mock implements AuthRepository {}

class _Prefs extends Mock implements SharedPreferencesWithCache {}

class _MockTmdbClient extends Mock implements TmdbClient {}

class _MockMessagingTokenService extends Mock
    implements MessagingTokenService {}

class _NoPush implements PushNotifications {
  @override
  Stream<Map<String, Object?>> taps() => const Stream.empty();
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  setUpAll(() {
    registerFallbackValue(MediaType.movie);
  });

  test('signed-out form routes are public, verification is protected', () {
    expect(authRedirect(AuthDestination.signedOut, Routes.login), isNull);
    expect(
      authRedirect(AuthDestination.signedOut, Routes.passwordReset),
      isNull,
    );
    expect(
      authRedirect(AuthDestination.signedOut, Routes.verifyEmail),
      Routes.login,
    );
    expect(authRedirect(AuthDestination.signedOut, Routes.home), Routes.login);
    expect(authRedirect(AuthDestination.registering, Routes.login), isNull);
    expect(
      authRedirect(AuthDestination.registering, Routes.passwordReset),
      Routes.splash,
    );
    expect(
      authRedirect(AuthDestination.verifyRequired, Routes.home),
      Routes.verifyEmail,
    );
    expect(
      authRedirect(AuthDestination.verifyRequired, Routes.passwordReset),
      Routes.verifyEmail,
    );
  });

  group('App router', () {
    const newUser = AuthUser(uid: 'new', emailVerified: false);
    const existing = AuthUser(uid: 'existing', emailVerified: false);
    const second = AuthUser(uid: 'second', emailVerified: false);
    late StreamController<AuthUser?> auth;
    late _Prefs prefs;
    late _Repository repository;
    late _MockTmdbClient tmdbClient;
    late Map<String, List<String>> values;

    setUp(() {
      auth = StreamController<AuthUser?>.broadcast();
      prefs = _Prefs();
      repository = _Repository();
      tmdbClient = _MockTmdbClient();
      values = {};
      when(
        () => prefs.getStringList(any()),
      ).thenAnswer((call) => values[call.positionalArguments.single as String]);
      when(() => prefs.setBool(any(), any())).thenAnswer((_) async {});
      when(() => prefs.setStringList(any(), any())).thenAnswer((call) async {
        values[call.positionalArguments[0] as String] =
            call.positionalArguments[1] as List<String>;
      });
      when(repository.userChanges).thenAnswer((_) => auth.stream);
      when(repository.signOut).thenAnswer((_) async => auth.add(null));
      // Serverabgleich beim Start: Standardmäßig noch unbestätigt.
      when(() => repository.reloadUser(any())).thenAnswer((_) async => false);
      when(() => tmdbClient.fetchPopular(any()))
          .thenAnswer((_) async => const []);
    });
    tearDown(() => auth.close());

    Future<void> start(WidgetTester tester) => tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
          sharedPreferencesProvider.overrideWithValue(prefs),
          tmdbClientProvider.overrideWith((_) async => tmdbClient),
          crashlyticsUserSyncProvider.overrideWith((ref) {}),
          legacyUserPrefsMigrationProvider.overrideWith((ref) {}),
          pushNotificationsProvider.overrideWithValue(_NoPush()),
        ],
        child: const App(),
      ),
    );

    testWidgets('unknown → splash, signed out → login, verified → home', (
      tester,
    ) async {
      await start(tester);
      expect(find.byType(SplashScreen), findsOneWidget);

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      auth.add(newUser.copyWith(emailVerified: true));
      await tester.pumpAndSettle();
      expect(find.byType(LibraryScreen), findsOneWidget);

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets(
      'registration saves the UID before routing and verification reload opens home',
      (tester) async {
        final completion = Completer<String>();
        const email = 'test@example.invalid';
        const password = 'a test password';
        when(() => repository.register(email: email, password: password))
            .thenAnswer((_) {
              auth.add(newUser);
              return completion.future;
            });
        when(() => repository.sendVerificationEmail(newUser.uid))
            .thenThrow(const Failure.network());
        var reloads = 0;
        when(() => repository.reloadUser(newUser.uid)).thenAnswer((_) async {
          // Der erste Aufruf ist der Serverabgleich direkt nach der
          // Registrierung, der zweite der Button „Ich habe bestätigt“.
          if (++reloads == 1) return false;
          auth.add(newUser.copyWith(emailVerified: true));
          return true;
        });

        await start(tester);
        auth.add(null);
        await tester.pumpAndSettle();
        await _tapVisible(tester, find.text('Noch kein Konto? Registrieren'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText).at(0), email);
        await tester.enterText(find.byType(EditableText).at(1), password);
        await _tapVisible(tester, find.text('Registrieren'));
        await tester.pump();
        expect(find.byType(VerifyEmailScreen), findsNothing);
        expect(values, isEmpty);

        completion.complete(newUser.uid);
        await tester.pumpAndSettle();
        expect(values[DeviceSettingsKeys.authRegisteredUids], [newUser.uid]);
        expect(values[DeviceSettingsKeys.authPromptedUids], isNull);
        verify(() => repository.sendVerificationEmail(newUser.uid)).called(1);
        expect(find.byType(VerifyEmailScreen), findsOneWidget);
        expect(find.text('Später bestätigen'), findsNothing);
        expect(
          find.text('Keine Verbindung. Bitte später erneut versuchen.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Ich habe bestätigt'));
        await tester.pumpAndSettle();
        expect(find.byType(LibraryScreen), findsOneWidget);
      },
    );

    testWidgets(
      'an account verified on another device skips the prompt after the '
      'server refresh',
      (tester) async {
        when(() => repository.reloadUser(existing.uid)).thenAnswer((_) async {
          auth.add(existing.copyWith(emailVerified: true));
          return true;
        });

        await start(tester);
        auth.add(existing);
        await tester.pumpAndSettle();

        expect(find.byType(LibraryScreen), findsOneWidget);
        expect(find.byType(VerifyEmailScreen), findsNothing);
        verify(() => repository.reloadUser(existing.uid)).called(1);
        expect(values[DeviceSettingsKeys.authPromptedUids], isNull);
      },
    );

    testWidgets('a failing server refresh falls back to the cached state', (
      tester,
    ) async {
      when(() => repository.reloadUser(existing.uid))
          .thenThrow(const Failure.network());

      await start(tester);
      auth.add(existing);
      await tester.pumpAndSettle();

      expect(find.byType(VerifyEmailScreen), findsOneWidget);
    });

    testWidgets('a pending registration stays on a locked login page', (
      tester,
    ) async {
      final registration = Completer<String>();
      const email = 'new@example.invalid';
      const password = 'a test password';
      when(() => repository.register(email: email, password: password))
          .thenAnswer((_) {
            auth.add(newUser);
            return registration.future;
          });
      when(() => repository.sendVerificationEmail(newUser.uid))
          .thenAnswer((_) async {});

      await start(tester);
      auth.add(null);
      await tester.pumpAndSettle();
      await _tapVisible(tester, find.text('Noch kein Konto? Registrieren'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(0), email);
      await tester.enterText(find.byType(EditableText).at(1), password);
      await _tapVisible(tester, find.text('Registrieren'));
      await tester.pump();
      await tester.pump();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(SplashScreen), findsNothing);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      for (final button in tester.widgetList<TextButton>(
        find.byType(TextButton),
      )) {
        expect(button.onPressed, isNull);
      }

      registration.complete(newUser.uid);
      await tester.pumpAndSettle();
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      verify(() => repository.register(email: email, password: password))
          .called(1);
    });

    testWidgets(
      'a registered unverified account stays gated after sign-out and sign-in',
      (tester) async {
        values[DeviceSettingsKeys.authRegisteredUids] = [newUser.uid];
        await start(tester);
        auth.add(newUser);
        await tester.pumpAndSettle();
        expect(find.byType(VerifyEmailScreen), findsOneWidget);

        await tester.tap(find.text('Abmelden'));
        await tester.pumpAndSettle();
        expect(find.byType(LoginScreen), findsOneWidget);
        verify(repository.signOut).called(1);

        auth.add(newUser);
        await tester.pumpAndSettle();
        expect(find.byType(VerifyEmailScreen), findsOneWidget);
      },
    );

    testWidgets('legacy prompt appears once per UID and survives a restart', (
      tester,
    ) async {
      await start(tester);
      auth.add(existing);
      await tester.pumpAndSettle();
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(values[DeviceSettingsKeys.authPromptedUids], [existing.uid]);
      await tester.tap(find.text('Später bestätigen'));
      await tester.pumpAndSettle();
      expect(find.byType(LibraryScreen), findsOneWidget);

      auth.add(second);
      await tester.pumpAndSettle();
      expect(find.byType(VerifyEmailScreen), findsOneWidget);
      expect(values[DeviceSettingsKeys.authPromptedUids], [
        existing.uid,
        second.uid,
      ]);

      await tester.pumpWidget(const SizedBox.shrink());
      await start(tester);
      auth.add(existing);
      await tester.pumpAndSettle();
      expect(find.byType(LibraryScreen), findsOneWidget);
      expect(find.byType(VerifyEmailScreen), findsNothing);
    });

    testWidgets(
      'Library FAB öffnet Discover und ungültige /person/:id wird abgefangen',
      (tester) async {
        await start(tester);
        auth.add(newUser.copyWith(emailVerified: true));
        await tester.pumpAndSettle();

        await tester.tap(find.byType(FloatingActionButton));
        await tester.pumpAndSettle();
        expect(find.byType(DiscoverScreen), findsOneWidget);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(DiscoverScreen)),
        );
        container.read(routerProvider).go('/person/ungueltig');
        await tester.pumpAndSettle();
        expect(find.byType(InvalidPersonScreen), findsOneWidget);
      },
    );

    test('Routes.title builds the canonical detail path', () {
      const ref = MediaRef(type: MediaType.movie, tmdbId: 268);
      expect(Routes.title(ref), '/title/movie/268');
    });

    testWidgets(
      'tapping a library entry opens TitleDetailsScreen and invalid title params show fallback',
      (tester) async {
        // Handyformat: Im Standardfenster liegt der Kacheltext außerhalb.
        tester.view.physicalSize = const Size(400, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const media = MediaRef(type: MediaType.movie, tmdbId: 268);
        final firestore = FakeFirebaseFirestore();
        final now = DateTime.utc(2026, 12, 5);
        final summary = TitleSummary(
          title: 'Batman',
          year: 1989,
          tmdbFetchedAt: now,
        );
        await LibraryRepository(firestore, newUser.uid).put(
          LibraryEntry(
            ref: media,
            privateRating: 4,
            addedAt: now,
            updatedAt: now,
            summary: summary,
          ),
        );
        final tmdb = _MockTmdbClient();
        when(
          () => tmdb.fetchTitleDetails(media),
        ).thenAnswer((_) async => TitleDetails(ref: media, summary: summary));
        final tokenService = _MockMessagingTokenService();
        when(tokenService.getToken).thenAnswer((_) async => null);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authRepositoryProvider.overrideWithValue(repository),
              firestoreProvider.overrideWithValue(firestore),
              sharedPreferencesProvider.overrideWithValue(prefs),
              crashlyticsUserSyncProvider.overrideWith((ref) {}),
              legacyUserPrefsMigrationProvider.overrideWith((ref) {}),
              pushNotificationsProvider.overrideWithValue(_NoPush()),
              tmdbClientProvider.overrideWith((ref) async => tmdb),
              messagingTokenServiceProvider.overrideWithValue(tokenService),
              oscarWinsProvider.overrideWith((ref) async => OscarWins.empty),
            ],
            child: const App(),
          ),
        );

        auth.add(newUser.copyWith(emailVerified: true));
        await tester.pumpAndSettle();
        expect(find.byType(LibraryScreen), findsOneWidget);

        await tester.tap(find.text('Batman'));
        await tester.pumpAndSettle();
        expect(find.byType(TitleDetailsScreen), findsOneWidget);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(TitleDetailsScreen)),
        );
        container.read(routerProvider).go('/title/invalid/abc');
        await tester.pumpAndSettle();
        expect(find.byType(InvalidTitleRouteScreen), findsOneWidget);
      },
    );
  });
}
