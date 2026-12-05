import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/settings/application/account_actions.dart';
import 'package:movies/features/settings/application/user_settings_providers.dart';
import 'package:movies/features/settings/domain/user_settings.dart';
import 'package:movies/features/settings/presentation/about_section.dart';
import 'package:movies/features/settings/presentation/settings_screen.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prefs extends Mock implements SharedPreferencesWithCache {}

class _Actions extends AccountActions {
  final calls = <String>[];

  @override
  bool build() => false;

  @override
  Future<SignOutResult> signOut({bool force = false}) async {
    calls.add('signOut:$force');
    return (
      status: force ? SignOutStatus.signedOut : SignOutStatus.unsynced,
      failure: null,
    );
  }
}

void main() {
  late _Actions actions;
  late _Prefs prefs;

  setUp(() {
    actions = _Actions();
    prefs = _Prefs();
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          userSettingsProvider.overrideWithValue(
            const AsyncData(UserSettings()),
          ),
          accountActionsProvider.overrideWith(() => actions),
        ],
        child: const MaterialApp(
          locale: Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('about section shows the TMDB and JustWatch attribution', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.text(
        'This product uses the TMDB API but is not endorsed or certified by '
        'TMDB.',
      ),
      findsOneWidget,
    );
    expect(find.text('Streaming-Daten: JustWatch'), findsOneWidget);
    expect(find.image(const AssetImage(AboutSection.tmdbLogo)), findsOneWidget);
  });

  testWidgets('changing the theme stores a device setting', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Dunkel'));
    await tester.pump();

    verify(() => prefs.setString(DeviceSettingsKeys.themeMode, 'dark'))
        .called(1);
  });

  testWidgets('unsynced sign-out asks before forcing', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Abmelden'));
    await tester.pumpAndSettle();
    expect(find.text('Noch nicht synchronisiert'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['signOut:false']);

    await tester.tap(find.text('Abmelden'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Trotzdem abmelden'));
    await tester.pumpAndSettle();
    expect(actions.calls, ['signOut:false', 'signOut:false', 'signOut:true']);
  });

  testWidgets('account deletion needs a password', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Konto löschen'));
    await tester.pumpAndSettle();

    final confirm = find.widgetWithText(FilledButton, 'Endgültig löschen');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'secret');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNotNull);
  });
}
