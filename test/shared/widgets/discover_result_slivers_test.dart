import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/l10n/app_localizations.dart';
import 'package:movies/shared/widgets/discover_result_slivers.dart';

void main() {
  Future<void> pump(WidgetTester tester, DiscoverPerson person) =>
      tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CustomScrollView(
              slivers: [
                DiscoverResultSlivers(
                  results: [person],
                  libraryRefs: const {},
                  onSelectTitle: (_) {},
                  onSelectPerson: (_) {},
                  bottomPadding: 0,
                ),
              ],
            ),
          ),
        ),
      );

  final zoomed = find.descendant(
    of: find.byType(ClipOval),
    matching: find.byType(Transform),
  );

  testWidgets('Personenbild ist rund und vergrößert, damit das Gesicht mittig '
      'sitzt', (tester) async {
    await pump(
      tester,
      const DiscoverPerson(
        personId: 1,
        name: 'Tim Burton',
        profilePath: '/tim.jpg',
      ),
    );

    expect(find.byType(ClipOval), findsOneWidget);
    expect(zoomed, findsWidgets);
  });

  testWidgets('ohne Foto bleibt der Platzhalter unvergrößert', (tester) async {
    await pump(tester, const DiscoverPerson(personId: 2, name: 'Ohne Bild'));

    expect(find.byType(ClipOval), findsNothing);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });
}
