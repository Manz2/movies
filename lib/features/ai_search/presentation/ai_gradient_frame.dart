import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../shared/app_colors.dart';

/// Rand im KI-Verlauf (lila nach türkis) um [child].
///
/// Mit [rotating] läuft der Verlauf im Kreis, solange die KI sucht. Sind
/// Animationen abgeschaltet (Bedienungshilfe, Tests), steht der Rand still.
/// Ohne [visible] bleibt der Platz des Rands erhalten, damit nichts springt.
/// Der Widget-Baum ist in beiden Zuständen gleich. Würde sich der Elternknoten
/// des Kindes ändern, baute Flutter ein Textfeld darin neu auf und es verlöre
/// beim Tippen den Fokus.
class AiGradientFrame extends StatefulWidget {
  const AiGradientFrame({
    required this.child,
    required this.borderRadius,
    this.visible = true,
    this.rotating = false,
    this.width = 1.5,
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final bool visible;
  final bool rotating;
  final double width;

  @override
  State<AiGradientFrame> createState() => _AiGradientFrameState();
}

class _AiGradientFrameState extends State<AiGradientFrame>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(AiGradientFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  void _syncAnimation() {
    final run =
        widget.visible &&
        widget.rotating &&
        !MediaQuery.disableAnimationsOf(context);
    if (run && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!run && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(Theme.of(context));
    final inner = BorderRadius.all(
      Radius.circular(
        math.max(0, widget.borderRadius.topLeft.x - widget.width),
      ),
    );
    final child = ClipRRect(borderRadius: inner, child: widget.child);
    return AnimatedBuilder(
      animation: _controller,
      child: child,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          gradient: widget.visible
              ? SweepGradient(
                  colors: [colors.ai, colors.aiAccent, colors.ai],
                  transform: GradientRotation(_controller.value * 2 * math.pi),
                )
              : null,
        ),
        child: Padding(padding: EdgeInsets.all(widget.width), child: child),
      ),
    );
  }
}
