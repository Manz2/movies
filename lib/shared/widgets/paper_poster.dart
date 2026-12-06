import 'package:material_ui/material_ui.dart';

/// Ein typografisches Plakat für ein fehlendes oder nicht ladbares Bild.
class PaperPoster extends StatelessWidget {
  const PaperPoster.person({required this.name, required this.label, super.key})
    : year = null,
      _portrait = true;

  const PaperPoster.title({
    required this.name,
    required this.label,
    this.year,
    super.key,
  }) : _portrait = false;

  final String name;
  final String label;
  final int? year;
  final bool _portrait;

  static final _word = RegExp(r'[\p{L}\p{N}][^\s]*', unicode: true);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final paper = scheme.surfaceContainerHigh;
    final upper = Color.lerp(paper, scheme.primary, .24)!;
    final lower = scheme.secondaryContainer;
    final ink = scheme.onSurface;
    final initials = _word
        .allMatches(name)
        .take(_portrait ? 2 : 3)
        .map((word) => word.group(0)!.toUpperCase().characters.first)
        .join();
    final year = this.year;

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 720),
        curve: Curves.easeOutCubic,
        child: FractionallySizedBox(
          widthFactor: .82,
          heightFactor: .7,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (initials.isEmpty)
                  Icon(
                    _portrait ? Icons.person_outline : Icons.movie_outlined,
                    color: ink,
                    size: 78,
                  )
                else
                  Text(
                    initials,
                    style: TextStyle(
                      fontFamily: 'serif',
                      fontSize: 106,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: ink,
                      shadows: [
                        Shadow(color: paper, offset: const Offset(2, 2)),
                        Shadow(color: upper, offset: const Offset(5, 5)),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: paper,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    child: Text(
                      year == null ? label : '$year · $label',
                      style: TextStyle(
                        color: ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        builder: (_, progress, child) => ClipRect(
          child: ColoredBox(
            color: paper,
            child: CustomPaint(
              painter: _PaperCuts(
                upper: upper,
                lower: lower,
                portrait: _portrait,
                progress: progress,
              ),
              child: Align(
                alignment: const Alignment(0, -.10),
                child: Transform.translate(
                  offset: Offset(0, 18 * (1 - progress)),
                  child: Opacity(opacity: progress, child: child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaperCuts extends CustomPainter {
  const _PaperCuts({
    required this.upper,
    required this.lower,
    required this.portrait,
    required this.progress,
  });

  final Color upper;
  final Color lower;
  final bool portrait;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final remaining = 1 - progress;
    final upperCut = portrait
        ? const [
            Offset(0, 0),
            Offset(.88, 0),
            Offset(.60, .41),
            Offset(1, .61),
            Offset(1, .73),
            Offset(0, .37),
          ]
        : const [
            Offset(0, 0),
            Offset(1, 0),
            Offset(1, .32),
            Offset(.76, .57),
            Offset(0, .29),
          ];
    final lowerCut = portrait
        ? const [
            Offset(0, .83),
            Offset(.41, .52),
            Offset(1, .79),
            Offset(1, 1),
            Offset(0, 1),
          ]
        : const [
            Offset(0, .80),
            Offset(.33, .51),
            Offset(.77, .79),
            Offset(1, .51),
            Offset(1, 1),
            Offset(0, 1),
          ];

    void drawCut(List<Offset> points, Color color, Offset shift) {
      final path = Path()
        ..addPolygon([
          for (final point in points)
            Offset(
              (point.dx + shift.dx * remaining) * size.width,
              (point.dy + shift.dy * remaining) * size.height,
            ),
        ], true);
      canvas.drawPath(path, Paint()..color = color);
    }

    drawCut(upperCut, upper, const Offset(-.72, -.42));
    drawCut(lowerCut, lower, const Offset(.60, .42));
  }

  @override
  bool shouldRepaint(_PaperCuts oldDelegate) =>
      progress != oldDelegate.progress ||
      portrait != oldDelegate.portrait ||
      upper != oldDelegate.upper ||
      lower != oldDelegate.lower;
}
