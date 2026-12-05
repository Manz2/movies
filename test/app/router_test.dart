import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/app.dart';
import 'package:movies/app/placeholder_screens.dart';
import 'package:movies/app/router.dart';
import 'package:movies/core/firebase/crashlytics_user.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/settings/application/legacy_user_prefs_migration.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockUser extends Mock implements User {}

class _MockPrefs extends Mock implements SharedPreferencesWithCache {}

void main() {
  group('authRedirect', () {
    final user = _MockUser();

    test('unbekannter Auth-Zustand → Splash', () {
      expect(authRedirect(const AsyncLoading(), Routes.home), Routes.splash);
      expect(authRedirect(const AsyncLoading(), Routes.splash), isNull);
    });

    test('abgemeldet → Login', () {
      expect(authRedirect(const AsyncData(null), Routes.home), Routes.login);
      expect(authRedirect(const AsyncData(null), Routes.splash), Routes.login);
      expect(authRedirect(const AsyncData(null), Routes.login), isNull);
    });

    test('angemeldet → weg von Splash/Login', () {
      expect(authRedirect(AsyncData(user), Routes.login), Routes.home);
      expect(authRedirect(AsyncData(user), Routes.splash), Routes.home);
      expect(authRedirect(AsyncData(user), Routes.home), isNull);
    });

    test('Fehler im Auth-Stream → wie abgemeldet', () {
      expect(
        authRedirect(AsyncError(Exception('x'), StackTrace.empty), Routes.home),
        Routes.login,
      );
    });
  });

  group('App', () {
    late StreamController<User?> auth;

    setUp(() => auth = StreamController<User?>());
    tearDown(() => auth.close());

    testWidgets('Splash → Login → Home folgt dem Auth-Zustand', (tester) async {
      final prefs = _MockPrefs();
      when(() => prefs.getString(any())).thenReturn(null);
      when(() => prefs.getDouble(any())).thenReturn(null);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => auth.stream),
            sharedPreferencesProvider.overrideWithValue(prefs),
            crashlyticsUserSyncProvider.overrideWith((ref) {}),
            legacyUserPrefsMigrationProvider.overrideWith((ref) {}),
          ],
          child: const App(),
        ),
      );
      expect(find.byType(SplashScreen), findsOneWidget);

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceholderLoginScreen), findsOneWidget);
      expect(find.text('Anmeldung'), findsOneWidget);

      auth.add(_MockUser());
      await tester.pumpAndSettle();
      expect(find.byType(PlaceholderHomeScreen), findsOneWidget);
      expect(find.text('Neue App im Aufbau'), findsOneWidget);

      auth.add(null);
      await tester.pumpAndSettle();
      expect(find.byType(PlaceholderLoginScreen), findsOneWidget);
    });
  });
}
