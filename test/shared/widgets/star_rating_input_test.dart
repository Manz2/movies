import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/shared/widgets/star_rating_input.dart';

void main() {
  final changes = <double>[];
  var value = 0.0;

  setUp(() {
    changes.clear();
    value = 0;
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: StatefulBuilder(
            builder: (context, setState) => StarRatingInput(
              value: value,
              semanticLabel: 'Bewertung',
              semanticValue: (v) => '$v von 5',
              onChanged: (next) {
                changes.add(next);
                setState(() => value = next);
              },
            ),
          ),
        ),
      ),
    ),
  );

  /// Punkt bei [stars] Sternbreiten ab dem linken Rand.
  Offset at(WidgetTester tester, double stars) =>
      tester.getTopLeft(find.byType(Row)) + Offset(stars * 48, 24);

  testWidgets('a tap sets a full star, tapping the same star again clears', (
    tester,
  ) async {
    await pump(tester);

    // Egal in welcher Hälfte: Der Tipp gibt den ganzen Stern.
    await tester.tapAt(at(tester, 2.25));
    await tester.pump();
    expect(find.byIcon(Icons.star_half_rounded), findsNothing);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3));

    await tester.tapAt(at(tester, 3.75));
    await tester.pump();
    await tester.tapAt(at(tester, 3.1));
    await tester.pump();
    await tester.tapAt(at(tester, 0.1));
    await tester.pump();

    expect(changes, [3, 4, 0, 1]);
  });

  testWidgets('long press sets a half star', (tester) async {
    await pump(tester);

    await tester.longPressAt(at(tester, 2.75));
    await tester.pump();

    expect(changes, [2.5]);
    expect(find.byIcon(Icons.star_half_rounded), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(2));
  });

  testWidgets('dragging previews and reports once on release', (tester) async {
    await pump(tester);

    final gesture = await tester.startGesture(at(tester, 0.5));
    await gesture.moveTo(at(tester, 2));
    await gesture.moveTo(at(tester, 4.3));
    await tester.pump();
    expect(changes, isEmpty);
    expect(find.byIcon(Icons.star_half_rounded), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(changes, [4.5]);

    // Dragging past the left edge clears the rating.
    await tester.dragFrom(at(tester, 3), const Offset(-300, 0));
    await tester.pump();
    expect(changes, [4.5, 0]);
  });

  testWidgets('screen readers adjust the value in half steps', (tester) async {
    final semantics = tester.ensureSemantics();
    value = 2;
    await pump(tester);

    expect(
      tester.getSemantics(find.byType(StarRatingInput)),
      isSemantics(
        label: 'Bewertung',
        value: '2.0 von 5',
        increasedValue: '2.5 von 5',
        decreasedValue: '1.5 von 5',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
    semantics.dispose();
  });
}
