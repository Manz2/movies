import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

/// Ladeplatzhalter aus Punkten, die sich zu einer [SwarmFigure] sammeln und
/// wieder leicht lösen.
///
/// Mit [animate] `false` (es kommt kein Bild) und bei reduzierter Bewegung
/// steht die gesammelte Figur still.
class SwarmPlaceholder extends StatefulWidget {
  const SwarmPlaceholder({
    required this.figure,
    this.animate = true,
    this.background,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final SwarmFigure figure;
  final bool animate;

  /// Ohne Angabe die Seitenfarbe.
  final Color? background;

  /// Position der Zeichenfläche innerhalb des verfügbaren Platzes.
  final Alignment alignment;

  @override
  State<SwarmPlaceholder> createState() => _SwarmPlaceholderState();
}

/// Was der Schwarm darstellt. Unveränderlich; als `const` wiederverwenden.
abstract class SwarmFigure {
  const SwarmFigure();

  /// Zeichenfläche, auf die sich die Punkte beziehen.
  Size get canvasSize;

  void paint(SwarmFrame frame);
}

/// Dauer von Sammeln, Halten und Lösen.
const swarmCycle = Duration(seconds: 5);

/// Ein Einzelbild des Schwarms.
class SwarmFrame {
  SwarmFrame._({
    required this.canvas,
    required this.seconds,
    required this.moving,
    required this.dot,
    required this.accent,
  });

  final Canvas canvas;

  /// Frame-Zeit; im Stillstand 0.
  final double seconds;
  final bool moving;
  final Color dot;
  final Color accent;

  final Paint _paint = Paint();

  /// Anteil im laufenden Zyklus (0 bis 1).
  double get phase {
    final cycle = swarmCycle.inSeconds;
    return seconds % cycle / cycle;
  }

  /// 0 = gelöst, 1 = gesammelt: sammeln, kurz halten, wieder lösen.
  double get gathered {
    if (!moving) return 1;
    final linear = ((phase < 0.55 ? phase : 1 - phase) / 0.4).clamp(0.0, 1.0);
    return 0.5 - 0.5 * math.cos(linear * math.pi);
  }

  void drawDot(
    Offset center,
    double radius, {
    required bool accented,
    required double opacity,
  }) {
    _paint.color = (accented ? accent : dot).withValues(alpha: opacity);
    canvas.drawCircle(center, radius, _paint);
  }

  /// Zeichnet [particles] gesammelt oder gelöst. [gather] überschreibt den
  /// Stand aus [gathered], [transform] bewegt die Heimatpunkte.
  void drawSwarm(
    List<SwarmParticle> particles, {
    double? gather,
    Offset Function(Offset home)? transform,
  }) {
    final amount = gather ?? gathered;
    // Nie ganz zerstreut, die Figur bleibt erkennbar.
    final spread = 34 * 0.55 * (1 - amount);
    for (final (index, particle) in particles.indexed) {
      final drift = Offset(
        math.cos(particle.angle + seconds * 0.6),
        math.sin(particle.angle + seconds * 0.5),
      );
      drawDot(
        (transform?.call(particle.home) ?? particle.home) +
            drift * (spread * particle.weight),
        1 + particle.weight * 1.1,
        accented: index % 11 == 0,
        opacity: 0.3 + 0.55 * amount,
      );
    }
  }
}

typedef SwarmParticle = ({Offset home, double angle, double weight});

/// Zufällig, aber bei jedem Start gleich verteilte Punkte innerhalb von [shape]
/// mit mindestens [minDistance] Abstand.
List<SwarmParticle> scatterParticles(
  Path shape, {
  required double minDistance,
  int maxCount = 330,
}) {
  final bounds = shape.getBounds();
  final random = math.Random(7);
  final particles = <SwarmParticle>[];
  for (var tries = 0; particles.length < maxCount && tries < 40000; tries++) {
    final point = Offset(
      bounds.left + random.nextDouble() * bounds.width,
      bounds.top + random.nextDouble() * bounds.height,
    );
    if (!shape.contains(point)) continue;
    if (particles.any((p) => (p.home - point).distance <= minDistance)) {
      continue;
    }
    particles.add((
      home: point,
      angle: random.nextDouble() * 2 * math.pi,
      weight: 0.5 + random.nextDouble(),
    ));
  }
  return particles;
}

class _SwarmPlaceholderState extends State<SwarmPlaceholder>
    with SingleTickerProviderStateMixin {
  /// Löst nur das Neuzeichnen aus; die Positionen folgen der Frame-Zeit.
  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: swarmCycle,
  );

  var _moving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(SwarmPlaceholder oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _syncTicker() {
    _moving = widget.animate && !MediaQuery.disableAnimationsOf(context);
    if (!_moving) {
      _ticker.stop();
    } else if (!_ticker.isAnimating) {
      _ticker.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: _SwarmPainter(
          ticker: _ticker,
          figure: widget.figure,
          alignment: widget.alignment,
          moving: _moving,
          // Seitenfarbe: Auf einer abweichenden Fläche zeigen die Verläufe des
          // Kopfbilds in dunklen Designs farbige Streifen.
          background: widget.background ?? colorScheme.surface,
          dot: colorScheme.onSurfaceVariant,
          accent: colorScheme.primary,
        ),
      ),
    );
  }
}

class _SwarmPainter extends CustomPainter {
  _SwarmPainter({
    required Listenable ticker,
    required this.figure,
    required this.alignment,
    required this.moving,
    required this.background,
    required this.dot,
    required this.accent,
  }) : super(repaint: ticker);

  final SwarmFigure figure;
  final Alignment alignment;
  final bool moving;
  final Color background;
  final Color dot;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = background);

    // Gemeinsame Frame-Zeit: Beim Wechsel zwischen zwei Platzhaltern (Skeleton
    // und ladendes Bild) läuft der Schwarm ohne Sprung weiter.
    final seconds = moving
        ? SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds /
              Duration.microsecondsPerSecond
        : 0.0;

    final canvasSize = figure.canvasSize;
    final scale = math.min(
      size.width / canvasSize.width,
      size.height / canvasSize.height,
    );
    final origin = alignment
        .inscribe(canvasSize * scale, Offset.zero & size)
        .topLeft;
    canvas
      ..translate(origin.dx, origin.dy)
      ..scale(scale);

    figure.paint(
      SwarmFrame._(
        canvas: canvas,
        seconds: seconds,
        moving: moving,
        dot: dot,
        accent: accent,
      ),
    );
  }

  @override
  bool shouldRepaint(_SwarmPainter oldDelegate) =>
      figure != oldDelegate.figure ||
      alignment != oldDelegate.alignment ||
      moving != oldDelegate.moving ||
      background != oldDelegate.background ||
      dot != oldDelegate.dot ||
      accent != oldDelegate.accent;
}
