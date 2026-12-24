import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/features/title/application/title_actions.dart';
import 'package:movies/features/title/presentation/title_sections.dart';
import 'package:movies/l10n/app_localizations.dart';

void main() {
  Future<void> pump(WidgetTester tester, AlertEnableStep? step) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: Scaffold(
            body: TitleActionsSection(
              inLibrary: true,
              isOnWatchlist: false,
              isAlertActive: false,
              isAlertDenied: false,
              isTogglingAlert: step != null,
              alertStep: step,
              onAddToLibrary: () {},
              onUndoAddToLibrary: () {},
              onOpenWatchlists: () {},
              onToggleAlert: () {},
              onDismissAlertDenied: () {},
            ),
          ),
        ),
      );

  testWidgets('shows the enabling steps only while an alert is set up', (
    tester,
  ) async {
    await pump(tester, null);
    expect(find.text('Benachrichtigung wird eingerichtet'), findsNothing);

    await pump(tester, AlertEnableStep.permission);
    expect(find.text('Benachrichtigung wird eingerichtet'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsNothing);

    await pump(tester, AlertEnableStep.storing);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });
}
