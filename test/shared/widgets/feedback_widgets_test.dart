import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/shared/widgets/countdown_line.dart';
import 'package:movies/shared/widgets/inline_notice.dart';
import 'package:movies/shared/widgets/undo_poster_tile.dart';

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(
      body: Center(child: SizedBox(width: 360, height: 300, child: child)),
    ),
  ),
);

void main() {
  group('CountdownLine', () {
    testWidgets('reports the end of the countdown exactly once', (
      tester,
    ) async {
      var elapsed = 0;
      await _pump(
        tester,
        CountdownLine(
          duration: const Duration(seconds: 2),
          onElapsed: () => elapsed++,
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      expect(elapsed, 0);
      await tester.pump(const Duration(seconds: 2));
      expect(elapsed, 1);
      await tester.pump(const Duration(seconds: 5));
      expect(elapsed, 1);
    });

    testWidgets('keeps its full duration when animations are disabled', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      var elapsed = 0;
      await _pump(
        tester,
        CountdownLine(
          duration: const Duration(seconds: 6),
          onElapsed: () => elapsed++,
        ),
      );

      await tester.pump(const Duration(seconds: 3));
      expect(elapsed, 0);
      await tester.pump(const Duration(seconds: 4));
      expect(elapsed, 1);
    });

    testWidgets('stays silent when it is removed before the end', (
      tester,
    ) async {
      var elapsed = 0;
      await _pump(
        tester,
        CountdownLine(
          duration: const Duration(seconds: 2),
          onElapsed: () => elapsed++,
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await _pump(tester, const SizedBox());
      await tester.pump(const Duration(seconds: 5));

      expect(elapsed, 0);
    });
  });

  group('UndoPosterTile', () {
    testWidgets('offers undo and expires after its duration', (tester) async {
      var undone = 0;
      var elapsed = 0;
      await _pump(
        tester,
        UndoPosterTile(
          title: 'Batman',
          label: 'Gelöscht',
          undoLabel: 'Rückgängig',
          duration: const Duration(seconds: 3),
          onUndo: () => undone++,
          onElapsed: () => elapsed++,
        ),
      );

      expect(find.text('Batman'), findsOneWidget);
      expect(find.text('Gelöscht'), findsOneWidget);

      await tester.tap(find.text('Rückgängig'));
      expect(undone, 1);

      await tester.pump(const Duration(seconds: 4));
      expect(elapsed, 1);
    });
  });

  group('InlineNotice', () {
    testWidgets('runs action and dismiss callbacks', (tester) async {
      var acted = 0;
      var dismissed = 0;
      await _pump(
        tester,
        InlineNotice(
          message: 'Nichts geändert.',
          actionLabel: 'Nochmal',
          onAction: () => acted++,
          dismissLabel: 'Schließen',
          onDismiss: () => dismissed++,
        ),
      );

      expect(find.text('Nichts geändert.'), findsOneWidget);
      await tester.tap(find.text('Nochmal'));
      await tester.tap(find.byTooltip('Schließen'));

      expect(acted, 1);
      expect(dismissed, 1);
    });

    testWidgets('counts down and reports the end', (tester) async {
      var elapsed = 0;
      await _pump(
        tester,
        InlineNotice(
          message: 'Gelöscht',
          tone: InlineNoticeTone.info,
          countdown: const Duration(seconds: 2),
          onElapsed: () => elapsed++,
        ),
      );

      await tester.pump(const Duration(seconds: 3));
      expect(elapsed, 1);
    });
  });
}
