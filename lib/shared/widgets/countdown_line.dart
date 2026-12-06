import 'package:material_ui/material_ui.dart';

/// Dünne Linie, die sich in [duration] von voller Breite auf null leert.
///
/// Zeigt, wie lange ein Rückgängig-Angebot noch gilt. [onElapsed] kommt genau
/// einmal, wenn die Zeit abgelaufen ist, aber nicht, wenn das Widget vorher
/// aus dem Baum genommen wird.
class CountdownLine extends StatefulWidget {
  const CountdownLine({
    required this.duration,
    required this.onElapsed,
    this.color,
    super.key,
  });

  static const height = 3.0;

  final Duration duration;
  final VoidCallback onElapsed;

  /// Standard ist die Akzentfarbe des Themes.
  final Color? color;

  @override
  State<CountdownLine> createState() => _CountdownLineState();
}

class _CountdownLineState extends State<CountdownLine>
    with SingleTickerProviderStateMixin {
  // `preserve`: Die Linie ist eine Uhr, keine Dekoration. Mit abgeschalteten
  // Animationen (Bedienungshilfe, Emulator) würde `normal` die Frist auf einen
  // Bruchteil kürzen und das Rückgängig-Angebot fast sofort beenden.
  late final AnimationController _controller =
      AnimationController(
          vsync: this,
          duration: widget.duration,
          animationBehavior: AnimationBehavior.preserve,
        )
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) widget.onElapsed();
        })
        ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    // Reine Zierde: Die Aktion selbst trägt die Semantik.
    return ExcludeSemantics(
      child: SizedBox(
        height: CountdownLine.height,
        width: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, _) => FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 1 - _controller.value,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}
