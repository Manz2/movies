import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/app/router.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/ai_search/application/ai_search_providers.dart';
import 'package:movies/features/ai_search/presentation/ai_search_intro.dart';
import 'package:movies/features/discover/presentation/discover_screen.dart';
import 'package:movies/features/library/application/library_providers.dart';
import 'package:movies/l10n/app_localizations.dart';

import '../../../helpers/animations.dart';
import '../../../helpers/fake_prefs.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  late _MockTmdbClient client;
  late FakePrefs prefs;

  setUp(() {
    client = _MockTmdbClient();
    prefs = FakePrefs();
    when(() => client.fetchPopular(MediaType.movie))
        .thenAnswer((_) async => const []);
    when(() => client.fetchPopular(MediaType.tv))
        .thenAnswer((_) async => const []);
    when(() => client.searchMulti(any())).thenAnswer((_) async => const []);
  });

  Future<void> pumpDiscover(
    WidgetTester tester, {
    bool animations = false,
  }) async {
    if (!animations) disableAnimations();
    tester.view.physicalSize = const Size(390, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        // Neuer Baum, gleiche Geräte-Einstellungen: simuliert einen Neustart.
        key: UniqueKey(),
        overrides: [
          tmdbClientProvider.overrideWith((_) async => client),
          sharedPreferencesProvider.overrideWithValue(prefs),
          libraryProvider.overrideWithValue(const AsyncData([])),
          aiSearchProvider.overrideWith((ref, query) async => null),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lateShow(),
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            initialLocation: Routes.discover,
            routes: [
              GoRoute(
                path: Routes.discover,
                builder: (_, _) => const DiscoverScreen(),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final bubble = find.byKey(const ValueKey('ai-search-intro'));
  const title = 'Die Suche versteht dich jetzt';

  Future<void> waitForBubble(WidgetTester tester) async {
    await tester.pump(aiSearchIntroDelay);
    await tester.pumpAndSettle();
  }

  testWidgets('erscheint beim ersten Besuch erst nach einer kurzen Pause', (
    tester,
  ) async {
    await pumpDiscover(tester);
    expect(bubble, findsNothing);

    await tester.pump(aiSearchIntroDelay - const Duration(milliseconds: 100));
    expect(bubble, findsNothing);

    await waitForBubble(tester);
    expect(bubble, findsOneWidget);
    expect(find.text(title), findsOneWidget);
    expect(find.text('Weihnachtsfilm mit Tom Hanks'), findsOneWidget);
  });

  testWidgets('blendet mit Bewegung ohne Fehler ein und aus', (tester) async {
    await pumpDiscover(tester, animations: true);
    await tester.pump(aiSearchIntroDelay);
    // Mitten in der Einblendung.
    await tester.pump(const Duration(milliseconds: 150));
    expect(bubble, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(find.text('Verstanden'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pump(const Duration(milliseconds: 300));

    expect(bubble, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('merkt sich das Gerät und kommt beim nächsten Besuch nicht', (
    tester,
  ) async {
    await pumpDiscover(tester);
    await waitForBubble(tester);
    expect(prefs.values[DeviceSettingsKeys.aiSearchIntroSeen], isTrue);

    await pumpDiscover(tester);
    await waitForBubble(tester);

    expect(bubble, findsNothing);
  });

  testWidgets('erscheint nicht, wenn das Gerät den Hinweis schon kennt', (
    tester,
  ) async {
    prefs.values[DeviceSettingsKeys.aiSearchIntroSeen] = true;
    await pumpDiscover(tester);
    await waitForBubble(tester);

    expect(bubble, findsNothing);
  });

  testWidgets('„Verstanden“ blendet den Hinweis aus', (tester) async {
    await pumpDiscover(tester);
    await waitForBubble(tester);

    await tester.tap(find.text('Verstanden'));
    await tester.pumpAndSettle();

    expect(bubble, findsNothing);
  });

  testWidgets('wer zu tippen beginnt, bekommt den Hinweis nicht mehr', (
    tester,
  ) async {
    await pumpDiscover(tester);
    await waitForBubble(tester);

    await tester.enterText(find.byType(TextField), 'bat');
    await tester.pumpAndSettle();
    expect(bubble, findsNothing);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(bubble, findsNothing);
  });

  testWidgets('das Beispiel landet im Suchfeld und startet die Suche', (
    tester,
  ) async {
    await pumpDiscover(tester);
    await waitForBubble(tester);

    await tester.tap(find.text('Weihnachtsfilm mit Tom Hanks'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, 'Weihnachtsfilm mit Tom Hanks');
    expect(bubble, findsNothing);
    verify(() => client.searchMulti('Weihnachtsfilm mit Tom Hanks')).called(1);
  });
}
