import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/app.dart';
import 'package:movies/app/crashlytics_user.dart';
import 'package:movies/app/router.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/firebase/firebase_providers.dart';
import 'package:movies/core/firebase/messaging_token_service.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/alerts/application/push_providers.dart';
import 'package:movies/features/alerts/domain/push_notifications.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
import 'package:movies/features/auth/domain/auth_repository.dart';
import 'package:movies/features/auth/domain/auth_user.dart';
import 'package:movies/features/library/presentation/library_screen.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_wins.dart';
import 'package:movies/features/settings/application/legacy_user_prefs_migration.dart';
import 'package:movies/features/title/presentation/title_details_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repository extends Mock implements AuthRepository {}

class _Prefs extends Mock implements SharedPreferencesWithCache {}

class _Tmdb extends Mock implements TmdbClient {}

class _Tokens extends Mock implements MessagingTokenService {}

class _Push implements PushNotifications {
  // Geschlossen im tearDown.
  // ignore: close_sinks
  final controller = StreamController<Map<String, Object?>>();

  @override
  Stream<Map<String, Object?>> taps() => controller.stream;
}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);
  const payload = {'type': 'movie', 'id': '268'};
  const user = AuthUser(uid: 'a', emailVerified: true);

  late StreamController<AuthUser?> auth;
  late _Push push;

  setUp(() {
    auth = StreamController<AuthUser?>.broadcast();
    push = _Push();
  });
  tearDown(() async {
    await auth.close();
    // Ohne Zuhörer wartet `close()` endlos, deshalb nicht abwarten.
    unawaited(push.controller.close());
  });

  Future<void> start(WidgetTester tester) {
    final repository = _Repository();
    when(repository.userChanges).thenAnswer((_) => auth.stream);
    final prefs = _Prefs();
    // Der Einführungshinweis der KI-Suche gilt als gesehen.
    when(() => prefs.getBool(any())).thenReturn(true);
    final tmdb = _Tmdb();
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
      (_) async => const TitleDetails(
        ref: media,
        summary: TitleSummary(title: 'Batman'),
      ),
    );
    final tokens = _Tokens();
    when(tokens.getToken).thenAnswer((_) async => null);

    return tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repository),
          firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
          sharedPreferencesProvider.overrideWithValue(prefs),
          tmdbClientProvider.overrideWith((_) async => tmdb),
          messagingTokenServiceProvider.overrideWithValue(tokens),
          oscarWinsProvider.overrideWith((ref) async => OscarWins.empty),
          crashlyticsUserSyncProvider.overrideWith((ref) {}),
          legacyUserPrefsMigrationProvider.overrideWith((ref) {}),
          pushNotificationsProvider.overrideWithValue(push),
        ],
        child: const App(),
      ),
    );
  }

  String location(WidgetTester tester) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    return container
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .last
        .matchedLocation;
  }

  testWidgets('cold start: waits for the session, then opens the title above '
      'home', (tester) async {
    await start(tester);
    push.controller.add(payload);
    await tester.pump();
    expect(find.byType(TitleDetailsScreen), findsNothing);

    auth.add(user);
    await tester.pumpAndSettle();
    expect(location(tester), '/title/movie/268');

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('warm app: a tap pushes the title onto the current screen', (
    tester,
  ) async {
    await start(tester);
    auth.add(user);
    await tester.pumpAndSettle();

    push.controller.add(payload);
    await tester.pumpAndSettle();
    expect(find.byType(TitleDetailsScreen), findsOneWidget);
  });

  testWidgets('signed out: the target is dropped and not opened after login', (
    tester,
  ) async {
    await start(tester);
    push.controller.add(payload);
    auth.add(null);
    await tester.pumpAndSettle();

    auth.add(user);
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
    expect(find.byType(TitleDetailsScreen), findsNothing);
  });

  testWidgets('an invalid payload is ignored', (tester) async {
    await start(tester);
    auth.add(user);
    await tester.pumpAndSettle();

    push.controller.add(const {'type': 'person', 'id': '1'});
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
  });
}
