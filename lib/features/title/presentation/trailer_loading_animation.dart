import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/swarm_placeholder.dart';

class TrailerLoadingAnimation extends StatelessWidget {
  const TrailerLoadingAnimation({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).titleTrailerLoading,
    liveRegion: true,
    child: LayoutBuilder(
      builder: (context, constraints) => SwarmPlaceholder(
        figure: _WaveFigure(constraints.biggest),
        background: Theme.of(context).colorScheme.scrim,
      ),
    ),
  );
}

class _WaveFigure extends SwarmFigure {
  const _WaveFigure(this.canvasSize);

  @override
  final Size canvasSize;

  @override
  void paint(SwarmFrame frame) {
    const strands = 13;
    const points = 52;
    const turn = 2 * math.pi;
    final time = frame.seconds % 8 / 8 * turn;
    final dotScale = (canvasSize.height / 360).clamp(0.75, 1.6);

    for (var strand = 0; strand < strands; strand++) {
      final level = strand / (strands - 1) - 0.5;
      final stagger = strand.isEven ? 0.3 : 0.7;
      for (var point = 0; point < points; point++) {
        final x = (point + stagger) / points;
        final wave = x * turn - time;
        final fold = x * turn + time + level * math.pi;
        final y =
            0.5 +
            level * (0.62 + 0.10 * math.cos(wave)) +
            0.14 * math.sin(wave) +
            0.07 * math.sin(fold);
        final glow = 0.5 + 0.5 * math.cos(wave + level * 4);
        final accented = (strand * 3 + point) % 7 == 0;
        frame.drawDot(
          Offset(x * canvasSize.width, y * canvasSize.height),
          (0.9 + 1.05 * glow + (accented ? 0.35 : 0)) * dotScale,
          accented: accented,
          opacity: 0.22 + 0.64 * glow,
        );
      }
    }
  }
}
