import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_awards.dart';
import 'package:movies/features/oscars/presentation/oscar_awards_sheet.dart';
import 'package:movies/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const source =
      '{"c":["Bester Film","Beste Regie"],'
      '"f":{"tt1":[[0,"Studio"],[1,"A, B"]]},'
      '"p":{"nm1":[[1,"Titel"]],"nm2":[[9,"x"]]}}';

  test('parses categories, films and people and ignores broken entries', () {
    final awards = OscarAwards.parseJson(source);

    expect(awards.forFilm('tt1').map((a) => a.category), [
      'Bester Film',
      'Beste Regie',
    ]);
    expect(awards.forFilm('tt1').last.detail, 'A, B');
    expect(awards.forPerson('nm1').single.detail, 'Titel');
    expect(awards.forPerson('nm2'), isEmpty);
    expect(awards.forFilm(null), isEmpty);
    expect(() => OscarAwards.parseJson('[]'), throwsFormatException);
  });

  test('real asset knows an Oscar-winning film and person', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final awards = await container.read(oscarAwardsProvider.future);

    // Titanic und James Cameron.
    expect(awards.forFilm('tt0120338'), isNotEmpty);
    expect(awards.forPerson('nm0000116'), isNotEmpty);
  });

  testWidgets('sheet lists category and detail', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OscarAwardsSheet(
            title: 'Titanic',
            awards: [(category: 'Beste Regie', detail: 'James Cameron')],
          ),
        ),
      ),
    );

    expect(find.text('Oscars: Titanic'), findsOneWidget);
    expect(find.text('Beste Regie'), findsOneWidget);
    expect(find.text('James Cameron'), findsOneWidget);
  });
}
