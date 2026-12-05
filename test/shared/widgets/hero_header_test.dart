import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/shared/widgets/hero_header.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Brightness brightness, {
    String? imagePath,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: HeroImage(
        imagePath: imagePath,
        height: 400,
        placeholderLabel: 'Kein Bild',
      ),
    ),
  );

  final gradients = find.descendant(
    of: find.byType(HeroImage),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).gradient != null,
    ),
  );

  // Über dem dunklen Platzhalter zeigte die Abdunklung farbige Streifen.
  testWidgets('dunkelt den Platzhalter nur im hellen Design oben ab', (
    tester,
  ) async {
    await pump(tester, Brightness.dark);
    // Nur der untere Verlauf.
    expect(gradients, findsOneWidget);

    await pump(tester, Brightness.light);
    await tester.pumpAndSettle();
    expect(gradients, findsNWidgets(2));
  });

  testWidgets('legt die Abdunklung im dunklen Design auf das Bild', (
    tester,
  ) async {
    await pump(tester, Brightness.dark, imagePath: '/poster.jpg');

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.imageBuilder, isNotNull);
  });
}
