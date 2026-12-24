import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/shared/widgets/poster_title_tile.dart';

void main() {
  Future<void> pump(WidgetTester tester, {double? rating}) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 160,
          height: 240,
          child: PosterTitleTile(
            posterPath: null,
            title: 'Batman',
            subtitle: 'Film',
            rating: rating,
            placeholderLabel: 'Kein Bild',
          ),
        ),
      ),
    ),
  );

  testWidgets('zeigt die TMDB-Bewertung als Plakette auf der 0–100-Skala', (
    tester,
  ) async {
    await pump(tester, rating: 7.2);

    expect(find.text('★ 72'), findsOneWidget);
  });

  testWidgets('ohne Bewertung oder bei 0 gibt es keine Plakette', (
    tester,
  ) async {
    await pump(tester);
    expect(find.textContaining('★'), findsNothing);

    await pump(tester, rating: 0);
    expect(find.textContaining('★'), findsNothing);
  });
}
