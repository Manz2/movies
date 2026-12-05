import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/network/tmdb_client.dart';
import 'package:movies/features/title/presentation/title_cast_screen.dart';
import 'package:movies/features/title/presentation/title_sections.dart';
import 'package:movies/l10n/app_localizations.dart';

class _MockTmdbClient extends Mock implements TmdbClient {}

void main() {
  const media = MediaRef(type: MediaType.movie, tmdbId: 268);

  List<CastMember> cast(int count) => [
    for (var i = 1; i <= count; i++)
      CastMember(personId: i, name: 'Person $i', character: 'Rolle $i'),
  ];

  Widget app(Widget home) => MaterialApp(
    locale: const Locale('de'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  Widget section(int count, VoidCallback onShowAll) => app(
    Scaffold(
      body: TitleCastSection(
        cast: cast(count),
        onOpenPerson: (_) {},
        onShowAll: onShowAll,
      ),
    ),
  );

  testWidgets('short cast has no show all button', (tester) async {
    await tester.pumpWidget(section(castPreviewCount, () {}));

    expect(find.text('Alle anzeigen'), findsNothing);
  });

  testWidgets('long cast is cut off and offers the full list', (tester) async {
    var opened = 0;
    await tester.pumpWidget(section(castPreviewCount + 5, () => opened++));

    final row = tester.widget<ListView>(find.byType(ListView));
    expect(row.childrenDelegate.estimatedChildCount, castPreviewCount * 2 - 1);
    await tester.tap(find.text('Alle anzeigen'));
    expect(opened, 1);
  });

  testWidgets('cast screen scrolls to the last member', (tester) async {
    final tmdb = _MockTmdbClient();
    when(() => tmdb.fetchTitleDetails(media)).thenAnswer(
      (_) async => TitleDetails(
        ref: media,
        summary: const TitleSummary(title: 'Batman'),
        cast: cast(45),
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [tmdbClientProvider.overrideWith((ref) async => tmdb)],
        child: app(const TitleCastScreen(mediaRef: media)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Person 1'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Person 45'), 500);
    expect(find.text('Rolle 45'), findsOneWidget);
  });
}
