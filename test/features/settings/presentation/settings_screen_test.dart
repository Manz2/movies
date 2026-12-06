import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/sort_option.dart';
import 'package:movies/core/error/failure.dart';
import 'package:movies/core/settings/app_design.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:movies/features/alerts/application/alert_actions.dart';
import 'package:movies/features/alerts/application/alert_providers.dart';
import 'package:movies/features/alerts/domain/alert.dart';
import 'package:movies/features/auth/application/auth_providers.dart';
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

class _AlertActions extends AlertActions {
  final deletedFor = <String>[];

  @override
  AlertCommandError? build() => null;

  @override
  bool deleteAll({required String expectedUid}) {
    deletedFor.add(expectedUid);
    return true;
  }

  void fail() => state = (failure: const Failure.network(), id: 1);
}

class _Uid extends Notifier<String?> {
  @override
  String? build() => 'a';

  void set(String? uid) => state = uid;
}

final _uid = NotifierProvider<_Uid, String?>(_Uid.new);

final _alert = Alert(
  ref: const MediaRef(type: MediaType.movie, tmdbId: 268),
  title: 'Batman',
  tokens: const ['device'],
  createdAt: DateTime.utc(2026),
);

void main() {
  late _AlertActions alertActions;
  late List<Alert> alerts;
  late _Actions actions;
  late FakePrefs prefs;

  setUp(() {
    actions = _Actions();
    alertActions = _AlertActions();
    alerts = [_alert];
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
          currentUidProvider.overrideWith((ref) => ref.watch(_uid)),
          alertsProvider.overrideWith((ref) => AsyncData(alerts)),
          alertActionsProvider.overrideWith(() => alertActions),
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

  testWidgets('choosing a design stores it and moves the check mark', (
    tester,
  ) async {
    await pump(tester);
    Finder checkIn(String name) => find.descendant(
      of: find.widgetWithText(ListTile, name),
      matching: find.byIcon(Icons.check),
    );
    for (final name in [
      'Automatisch',
      'Matinee',
      'Spätvorstellung',
      'Samtsaal',
      'Abspann',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(checkIn('Automatisch'), findsOneWidget);

    await tester.tap(find.text('Samtsaal'));
    await tester.pump();

    expect(prefs.values[DeviceSettingsKeys.design], AppDesign.velvet.name);
    expect(checkIn('Samtsaal'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget);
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

  testWidgets('deleting all alerts needs a confirmation', (tester) async {
    await pump(tester);
    expect(find.text('1 Titel vorgemerkt'), findsOneWidget);

    await tester.tap(find.text('Alle Benachrichtigungen löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();
    expect(alertActions.deletedFor, isEmpty);

    await tester.tap(find.text('Alle Benachrichtigungen löschen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Löschen'));
    await tester.pumpAndSettle();
    expect(alertActions.deletedFor, ['a']);

    alertActions.fail();
    await tester.pumpAndSettle();
    // Errors appear in a dialog instead of a snackbar.
    expect(find.text('Das hat nicht geklappt'), findsOneWidget);
    expect(
      find.text('Keine Verbindung. Bitte versuche es erneut.'),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.text('Das hat nicht geklappt'), findsNothing);
  });

  testWidgets('an account change closes the confirmation', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Alle Benachrichtigungen löschen'));
    await tester.pumpAndSettle();

    ProviderScope.containerOf(tester.element(find.byType(SettingsScreen)))
        .read(_uid.notifier)
        .set('b');
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(alertActions.deletedFor, isEmpty);
  });

  testWidgets('without alerts the action is disabled', (tester) async {
    alerts = [];
    await pump(tester);

    expect(find.text('Keine Benachrichtigungen aktiv'), findsOneWidget);
    await tester.tap(find.text('Alle Benachrichtigungen löschen'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
}
