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

  testWidgets('zeigt für Filme und Serien verschiedene Figuren', (
    tester,
  ) async {
    final movie = await pump(tester, MediaType.movie);
    final series = await pump(tester, MediaType.tv);

    expect(movie.runtimeType, isNot(series.runtimeType));
    expect(tester.hasRunningAnimations, isTrue);
  });
}
