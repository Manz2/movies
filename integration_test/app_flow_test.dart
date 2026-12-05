// End-to-End-Flow gegen die Firebase Emulator Suite (Auth, Firestore).
//
// Firebase läuft als eigene App `integration` im Demo-Projekt `demo-movies`,
// TMDB wird durch feste Antworten ersetzt. Der Test erreicht weder Prod noch
// externe Dienste. Ausführen: docs/architecture/09-testing.md#ausführen
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/app/app.dart';
import 'package:movies/app/crashlytics_user.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/alerts/application/push_providers.dart';
import 'package:movies/features/alerts/domain/push_notifications.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/widgets/star_rating_input.dart';

const _title = 'Batman';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Login → suchen → hinzufügen → bewerten → löschen → Undo',
    (tester) async {
      final app = await Firebase.initializeApp(
        name: 'integration',
        // Platzhalter. Das iOS-SDK prüft das Format von Key (39 Zeichen,
        // beginnt mit `A`) und App-ID (Plattform).
        options: FirebaseOptions(
          apiKey: 'A${'0' * 38}',
          appId: '1:1234567890:${defaultTargetPlatform.name.toLowerCase()}'
              ':0123456789abcdef',
          messagingSenderId: '1234567890',
          projectId: 'demo-movies',
        ),
      );
      final auth = FirebaseAuth.instanceFor(app: app);
      // Auf Android bildet das SDK `localhost` selbst auf den Host ab.
      await auth.useAuthEmulator('localhost', 9099);
      final firestore = FirebaseFirestore.instanceFor(app: app)
        ..useFirestoreEmulator('localhost', 8080);

      // Eigenes Konto je Lauf, damit Reste früherer Läufe nicht stören.
      final email =
          'e2e-${DateTime.now().microsecondsSinceEpoch}@example.test';
      const password = 'emulator-only-password';
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await auth.signOut();

      final prefs = await createSharedPreferences();
      final dio = Dio(BaseOptions(baseUrl: tmdbBaseUrl))
        ..httpClientAdapter = _FakeTmdb();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseAuthProvider.overrideWithValue(auth),
            firestoreProvider.overrideWithValue(firestore),
            tmdbClientProvider.overrideWith((ref) async => TmdbClient(dio)),
            crashlyticsUserSyncProvider.overrideWith((ref) {}),
            messagingTokenServiceProvider.overrideWithValue(_NoToken()),
            pushNotificationsProvider.overrideWithValue(_NoPush()),
          ],
          child: const App(),
        ),
      );
      final l10n = lookupAppLocalizations(const Locale('de'));

      // Login.
      await _waitFor(tester, find.byType(TextFormField));
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await _tap(tester, find.widgetWithText(FilledButton, l10n.authLogin));
      // Einmaliger Bestätigungshinweis für ein unbestätigtes Konto.
      await _tap(tester, find.text(l10n.authVerifyLater));

      // Suchen.
      await _tap(tester, find.byTooltip(l10n.discoverOpenTooltip));
      await _waitFor(tester, find.byType(TextField));
      await tester.enterText(find.byType(TextField), _title);
      await _tap(tester, find.widgetWithText(InkWell, _title));

      // Hinzufügen und bewerten.
      await _tap(tester, find.text(l10n.titleAddToLibrary));
      final rating = find.byType(StarRatingInput);
      await _waitFor(tester, rating);
      await tester.ensureVisible(rating);
      await tester.pumpAndSettle();
      final stars = find.descendant(of: rating, matching: find.byType(Row));
      final bounds = tester.getRect(stars);
      await tester.tapAt(bounds.centerLeft + Offset(bounds.width * 0.75, 0));
      await _waitFor(tester, find.text(l10n.titlePrivateRatingValue('4')));

      // Zurück zur Bibliothek.
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.byType(BackButton));
      final row = find.byKey(const ValueKey('movie_268'));
      await _waitFor(tester, row);

      // Löschen und rückgängig machen.
      await tester.longPress(row);
      await _tap(
        tester,
        find.widgetWithText(FilledButton, l10n.libraryDeleteAction),
      );
      await _waitFor(tester, find.text(l10n.libraryUndo));
      expect(row, findsNothing);
      await _tap(tester, find.text(l10n.libraryUndo));
      await _waitFor(tester, row);

      // Der Stand liegt auf dem Server, nicht nur im lokalen Cache.
      await firestore.waitForPendingWrites();
      final stored = await firestore
          .collection('users/${auth.currentUser!.uid}/library')
          .doc(const MediaRef(type: MediaType.movie, tmdbId: 268).key)
          .get(const GetOptions(source: Source.server));
      expect(stored.data()?['privateRating'], 4);

      await auth.currentUser!.delete();
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

/// `pumpAndSettle` endet bei Ladeanzeigen nicht; deshalb gezielt warten.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Nicht erschienen: $finder');
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _waitFor(tester, finder);
  // Seitenübergänge abwarten, sonst trifft der Tap daneben.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.ensureVisible(finder.first);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder.first);
  await tester.pump();
}

/// Feste Antworten ohne Bildpfade, damit nichts aus dem Netz geladen wird.
final class _FakeTmdb implements HttpClientAdapter {
  static const _summary = {
    'id': 268,
    'title': _title,
    'release_date': '1989-06-23',
    'vote_average': 7.2,
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = switch (options.path) {
      '/search/multi' => {
        'results': [
          {..._summary, 'media_type': 'movie'},
        ],
      },
      '/movie/268' => _summary,
      _ => {'results': <Object>[]},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

final class _NoToken implements MessagingTokenService {
  @override
  Future<String?> getToken({bool requestPermission = false}) async => null;
}

final class _NoPush implements PushNotifications {
  @override
  Stream<Map<String, Object?>> taps() => const Stream.empty();
}
