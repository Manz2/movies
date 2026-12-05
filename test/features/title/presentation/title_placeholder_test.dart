import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/features/title/presentation/title_placeholder.dart';
import 'package:movies/shared/widgets/swarm_placeholder.dart';

void main() {
  Future<SwarmFigure> pump(WidgetTester tester, MediaType type) async {
    await tester.pumpWidget(MaterialApp(home: TitlePlaceholder(type: type)));
    // Über einen ganzen Zyklus, damit auch die Klappe zuschlägt.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    }
    return tester
        .widget<SwarmPlaceholder>(find.byType(SwarmPlaceholder))
        .figure;
  }

  // Eine eigene Fläche ergäbe unter den Verläufen des Kopfbilds Farbstreifen.
  testWidgets('malt als Hintergrund die Seitenfarbe', (tester) async {
    const surface = Color(0xFF000000);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: const ColorScheme.dark(
            surface: surface,
            surfaceContainer: Color(0xFF161619),
          ),
        ),
        home: const TitlePlaceholder(type: MediaType.tv, animate: false),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(SwarmPlaceholder),
        matching: find.byType(CustomPaint),
      ),
      paints..rect(color: surface),
    );
  });

  testWidgets('zentriert die Animation im hohen Poster', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 300,
            height: 450,
            child: TitlePlaceholder(type: MediaType.movie, animate: false),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(SwarmPlaceholder),
        matching: find.byType(CustomPaint),
      ),
      paints..translate(x: 0, y: 60),
    );
  });

  testWidgets('zeigt für Filme und Serien verschiedene Figuren', (
    tester,
  ) async {
    final movie = await pump(tester, MediaType.movie);
    final series = await pump(tester, MediaType.tv);

    expect(movie.runtimeType, isNot(series.runtimeType));
    expect(tester.hasRunningAnimations, isTrue);
  });
}
