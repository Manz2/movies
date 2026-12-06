import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/features/ai_search/presentation/ai_gradient_frame.dart';

/// Zählt, wie oft Flutter den Zustand des Kindes neu anlegt.
class _Probe extends StatefulWidget {
  const _Probe(this.onInit);

  final VoidCallback onInit;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const TextField();
}

void main() {
  testWidgets('das Kind wird beim Wechsel des KI-Rands nicht neu aufgebaut', (
    tester,
  ) async {
    var inits = 0;
    Widget app({required bool visible}) => MaterialApp(
      theme: AppTheme.lateShow(),
      home: Scaffold(
        body: AiGradientFrame(
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          visible: visible,
          child: _Probe(() => inits++),
        ),
      ),
    );

    await tester.pumpWidget(app(visible: false));
    expect(inits, 1);
    await tester.pumpWidget(app(visible: true));
    await tester.pumpWidget(app(visible: false));
    expect(inits, 1);
  });

  testWidgets('Textfeld behält Fokus und Text, wenn der KI-Rand erscheint', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    Widget app({required bool visible}) => MaterialApp(
      theme: AppTheme.lateShow(),
      home: Scaffold(
        body: AiGradientFrame(
          borderRadius: const BorderRadius.all(Radius.circular(999)),
          visible: visible,
          child: TextField(controller: controller),
        ),
      ),
    );

    await tester.pumpWidget(app(visible: false));
    await tester.tap(find.byType(TextField));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'weih');
    await tester.pumpWidget(app(visible: true));

    final editable = tester.state<EditableTextState>(find.byType(EditableText));
    expect(editable.widget.focusNode.hasFocus, isTrue);
    expect(controller.text, 'weih');
  });
}
