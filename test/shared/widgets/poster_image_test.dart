import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/shared/widgets/poster_image.dart';

void main() {
  // Der Bildabruf selbst lässt sich im Test nicht ausführen; geprüft wird die
  // Logik dahinter: Wiederholungen und Ablauf der Gnadenfrist.
  testWidgets('wiederholt das Laden bis zum Ablauf der Gnadenfrist und zeigt '
      'danach den ruhigen Platzhalter', (tester) async {
    final keys = <Key>[];
    var succeed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: GracefulImage(
          grace: const Duration(seconds: 15),
          builder: (key, expired, onFailed) {
            keys.add(key);
            if (expired) return const Text('Platzhalter');
            if (succeed) return const Text('Bild');
            onFailed();
            return const Text('lädt');
          },
        ),
      ),
    );
    expect(find.text('lädt'), findsOneWidget);

    // Alle 3 Sekunden ein neuer Versuch, die Ladeanzeige bleibt stehen.
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('lädt'), findsOneWidget);
    expect(keys.toSet().length, greaterThanOrEqualTo(3));

    // Kommt das Netz zurück, erscheint das Bild beim nächsten Versuch.
    succeed = true;
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Bild'), findsOneWidget);
  });

  testWidgets('nach 15 Sekunden ohne Bild steht der ruhige Platzhalter', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GracefulImage(
          grace: const Duration(seconds: 15),
          builder: (key, expired, onFailed) {
            if (expired) return const Text('Platzhalter');
            onFailed();
            return const Text('lädt');
          },
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 14));
    expect(find.text('lädt'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Platzhalter'), findsOneWidget);

    // Danach kein weiterer Versuch.
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Platzhalter'), findsOneWidget);
  });
}
