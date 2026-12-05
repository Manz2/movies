import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../shared/widgets/swarm_placeholder.dart';

/// Ladefigur der Detailseite und Galerie: eine Filmklappe für Filme, ein
/// Röhrenfernseher für Serien.
class TitlePlaceholder extends StatelessWidget {
  const TitlePlaceholder({
    required this.type,
    this.animate = true,
    this.background,
    super.key,
  });

  final MediaType type;
  final bool animate;
  final Color? background;

  @override
  Widget build(BuildContext context) => SwarmPlaceholder(
    figure: switch (type) {
      MediaType.movie => const _ClapperboardFigure(),
      MediaType.tv => const _TelevisionFigure(),
    },
    animate: animate,
    background: background,
    alignment: Alignment.center,
  );
}

/// Zeichenfläche der Figuren (Breite zu Höhe 10:11).
const _canvasSize = Size(300, 330);

/// Die Klappe sammelt sich offen und schlägt einmal zu, sobald sie steht.
class _ClapperboardFigure extends SwarmFigure {
  const _ClapperboardFigure();

  static const _hinge = Offset(68, 116);
  static const _openAngle = -0.38;

  @override
  Size get canvasSize => _canvasSize;

  @override
  void paint(SwarmFrame frame) {
    final angle = _openAngle * (frame.moving ? _openness(frame.phase) : 1);
    final sine = math.sin(angle);
    final cosine = math.cos(angle);
    frame
      ..drawSwarm(_board)
      ..drawSwarm(
        _stick,
        transform: (home) {
          final offset = home - _hinge;
          return _hinge +
              Offset(
                offset.dx * cosine - offset.dy * sine,
                offset.dx * sine + offset.dy * cosine,
              );
        },
      );
  }

  /// 1 = offen, 0 = zu: schlägt schnell zu und öffnet gemächlich.
  static double _openness(double phase) {
    if (phase < 0.44) return 1;
    if (phase < 0.48) return 1 - (phase - 0.44) / 0.04;
    if (phase < 0.7) return 0;
    return math.min(1, (phase - 0.7) / 0.2);
  }
}

/// Röhrengerät mit Antenne; auf dem Schirm läuft Bildrauschen.
class _TelevisionFigure extends SwarmFigure {
  const _TelevisionFigure();

  @override
  Size get canvasSize => _canvasSize;

  @override
  void paint(SwarmFrame frame) {
    // Das Gehäuse löst sich nur wenig, damit das Gerät erkennbar bleibt.
    frame.drawSwarm(_television, gather: 0.55 + 0.45 * frame.gathered);

    final band = 110 + (frame.seconds * 0.5 % 1) * 92;
    final tick = (frame.seconds * 9).floor();
    for (final (index, particle) in _screen.indexed) {
      final raw = math.sin((index + 1) * 12.9898 + tick * 78.233) * 43758.5453;
      final noise = (raw - raw.floorToDouble()).abs();
      final glow = math.max(0.0, 1 - (particle.home.dy - band).abs() / 16);
      frame.drawDot(
        particle.home,
        1 + noise * 1.2 + glow,
        accented: glow > 0.3,
        opacity: math.min(1, 0.12 + noise * 0.45 + glow * 0.4),
      );
    }
  }
}

/// Klappenbalken mit fünf schrägen Streifen.
Path _striped(double top, double height) {
  var path = Path()..addRect(Rect.fromLTWH(65, top, 170, height));
  for (var i = 0; i < 5; i++) {
    final left = 68.0 + i * 34;
    final stripe = Path()
      ..addPolygon([
        Offset(left + 12, top),
        Offset(left + 28, top),
        Offset(left + 16, top + height),
        Offset(left, top + height),
      ], true);
    path = Path.combine(PathOperation.difference, path, stripe);
  }
  return path;
}

Path _frame(RRect outline, double width) => Path.combine(
  PathOperation.difference,
  Path()..addRRect(outline.inflate(width / 2)),
  Path()..addRRect(outline.deflate(width / 2)),
);

final List<SwarmParticle> _stick = scatterParticles(
  _striped(98, 17),
  minDistance: 7.5,
);

final List<SwarmParticle> _board = scatterParticles(
  _striped(118, 14)
    ..addPath(
      _frame(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(69, 141, 162, 78),
          const Radius.circular(2),
        ),
        9,
      ),
      Offset.zero,
    )
    // Beschriftungszeilen
    ..addRect(const Rect.fromLTWH(80, 166, 140, 6))
    ..addRect(const Rect.fromLTWH(80, 192, 90, 6)),
  minDistance: 7.5,
);

final List<SwarmParticle> _television = scatterParticles(
  _frame(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(62, 92, 176, 128),
        const Radius.circular(22),
      ),
      11,
    )
    // Antenne
    ..addPolygon(const [
      Offset(110, 47),
      Offset(114, 43),
      Offset(152, 84),
      Offset(148, 88),
    ], true)
    ..addPolygon(const [
      Offset(148, 84),
      Offset(194, 50),
      Offset(198, 54),
      Offset(152, 88),
    ], true)
    // Füße
    ..addRect(const Rect.fromLTWH(88, 224, 14, 14))
    ..addRect(const Rect.fromLTWH(198, 224, 14, 14)),
  minDistance: 7.5,
);

final List<SwarmParticle> _screen = scatterParticles(
  Path()..addRRect(
    RRect.fromRectAndRadius(
      const Rect.fromLTWH(80, 110, 140, 92),
      const Radius.circular(12),
    ),
  ),
  minDistance: 11,
);
