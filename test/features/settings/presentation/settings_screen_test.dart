import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/core/domain/sort_option.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/settings/application/account_actions.dart';
import 'package:movies/features/settings/presentation/about_section.dart';
import 'package:movies/features/settings/presentation/settings_screen.dart';
import 'package:movies/l10n/app_localizations.dart';

import '../../../helpers/fake_prefs.dart';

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
  late FakePrefs prefs;

  setUp(() {
    actions = _Actions();
    prefs = FakePrefs();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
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

    expect(prefs.values[DeviceSettingsKeys.themeMode], 'dark');
  });

  testWidgets('default sort is shown and stored on this device', (
    tester,
  ) async {
    prefs.values[DeviceSettingsKeys.defaultSort] = SortOption.year.name;
    await pump(tester);

    expect(find.text('Ansicht der Bibliothek'), findsNothing);
    expect(find.text('Jahr'), findsOneWidget);

    await tester.tap(find.text('Aufsteigend sortieren'));
    await tester.pump();
    expect(prefs.values[DeviceSettingsKeys.sortAscending], isTrue);

    await tester.tap(find.text('Jahr'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alphabetisch').last);
    await tester.pumpAndSettle();
    expect(prefs.values[DeviceSettingsKeys.defaultSort], SortOption.title.name);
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
