import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/swarm_placeholder.dart';

/// Platzhalter für ein Porträt: ein [SwarmPlaceholder] in Form von Kopf und
/// Schultern.
class PortraitPlaceholder extends StatelessWidget {
  const PortraitPlaceholder({this.animate = true, this.background, super.key});

  final bool animate;

  /// Siehe [SwarmPlaceholder.background].
  final Color? background;

  @override
  Widget build(BuildContext context) => SwarmPlaceholder(
    figure: const _PortraitFigure(),
    animate: animate,
    background: background,
  );
}

class _PortraitFigure extends SwarmFigure {
  const _PortraitFigure();

  /// Porträtformat 2:3 wie das Foto.
  @override
  Size get canvasSize => const Size(300, 450);

  @override
  void paint(SwarmFrame frame) => frame.drawSwarm(_silhouette);
}

final List<SwarmParticle> _silhouette = scatterParticles(
  Path()
    ..addOval(
      Rect.fromCenter(center: const Offset(150, 160), width: 124, height: 160),
    )
    // Hals und Schultern
    ..moveTo(122, 228)
    ..cubicTo(124, 256, 118, 266, 96, 274)
    ..cubicTo(52, 290, 34, 322, 28, 400)
    ..lineTo(272, 400)
    ..cubicTo(266, 322, 248, 290, 204, 274)
    ..cubicTo(182, 266, 176, 256, 178, 228)
    ..close(),
  minDistance: 10,
  maxCount: 220,
);
