import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/features/person/presentation/portrait_placeholder.dart';
import 'package:movies/shared/widgets/hero_header.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    bool disableAnimations = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: disableAnimations),
        child: child,
      ),
    ),
  );

  testWidgets('bewegt sich, solange das Foto lädt', (tester) async {
    await pump(tester, const PortraitPlaceholder());
    await tester.pump(const Duration(seconds: 7));

    expect(tester.hasRunningAnimations, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('steht ohne Foto und bei reduzierter Bewegung still', (
    tester,
  ) async {
    await pump(tester, const PortraitPlaceholder(animate: false));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);

    await pump(tester, const PortraitPlaceholder(), disableAnimations: true);
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('ersetzt im Kopfbild den Symbol-Platzhalter ohne Foto', (
    tester,
  ) async {
    await pump(
      tester,
      const Align(
        child: HeroImage(
          imagePath: null,
          height: 450,
          placeholderLabel: 'kein Foto',
          fallback: PortraitPlaceholder(animate: false),
        ),
      ),
    );

    expect(find.byType(PortraitPlaceholder), findsOneWidget);
    expect(find.byType(Icon), findsNothing);
    expect(tester.getSize(find.byType(PortraitPlaceholder)).height, 450);
  });
}
