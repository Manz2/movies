import 'package:material_ui/material_ui.dart';

/// Eingabe von 0 bis 5 Sternen in halben Schritten.
///
/// Ein Tipp auf einen Stern setzt ihn voll, langes Drücken setzt ihn halb;
/// erneutes Tippen auf denselben Wert setzt 0. Beim Ziehen folgen die Sterne
/// dem Finger in halben Schritten; [onChanged] wird erst beim Loslassen
/// aufgerufen.
class StarRatingInput extends StatefulWidget {
  const StarRatingInput({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    required this.semanticValue,
    this.starSize = 48,
    super.key,
  });

  static const starCount = 5;
  static const _step = 0.5;

  final double value;
  final ValueChanged<double> onChanged;

  /// Bezeichnung für Screenreader, z. B. „Mindestbewertung“.
  final String semanticLabel;

  /// Gesprochener Wert, z. B. „3,5 von 5 Sternen“.
  final String Function(double value) semanticValue;

  /// Breite eines Sterns; bei wenig Platz schrumpfen die Sterne.
  final double starSize;

  @override
  State<StarRatingInput> createState() => _StarRatingInputState();
}

class _StarRatingInputState extends State<StarRatingInput> {
  double? _dragValue;

  /// Wert an der Position [dx], aufgerundet auf die nächste Sternhälfte.
  double _valueAt(double dx, double starWidth) =>
      ((dx / starWidth * 2).ceil() / 2).clamp(
        0,
        StarRatingInput.starCount.toDouble(),
      );

  void _drag(double dx, double starWidth) =>
      setState(() => _dragValue = _valueAt(dx, starWidth));

  void _endDrag() {
    final value = _dragValue;
    if (value == null) return;
    setState(() => _dragValue = null);
    _commit(value);
  }

  /// Nummer des Sterns (1 bis 5) an der Position [dx].
  int _starAt(double dx, double starWidth) =>
      (dx / starWidth).ceil().clamp(1, StarRatingInput.starCount);

  void _commit(double value) {
    if (value != widget.value) widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final shown = _dragValue ?? widget.value;
    final max = StarRatingInput.starCount.toDouble();
    final increased = (widget.value + StarRatingInput._step).clamp(0.0, max);
    final decreased = (widget.value - StarRatingInput._step).clamp(0.0, max);

    return Semantics(
      container: true,
      slider: true,
      label: widget.semanticLabel,
      value: widget.semanticValue(widget.value),
      increasedValue: widget.semanticValue(increased),
      decreasedValue: widget.semanticValue(decreased),
      onIncrease: () => _commit(increased),
      onDecrease: () => _commit(decreased),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fitting = constraints.maxWidth / StarRatingInput.starCount;
          final starWidth = fitting < widget.starSize
              ? fitting
              : widget.starSize;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            // Ein Tipp gibt den ganzen Stern, langes Drücken den halben.
            onTapUp: (details) {
              final tapped = _starAt(
                details.localPosition.dx,
                starWidth,
              ).toDouble();
              widget.onChanged(tapped == widget.value ? 0 : tapped);
            },
            onLongPressStart: (details) {
              final half =
                  _starAt(details.localPosition.dx, starWidth) -
                  StarRatingInput._step;
              if (half != widget.value) widget.onChanged(half);
            },
            onHorizontalDragStart: (details) =>
                _drag(details.localPosition.dx, starWidth),
            onHorizontalDragUpdate: (details) =>
                _drag(details.localPosition.dx, starWidth),
            onHorizontalDragEnd: (_) => _endDrag(),
            onHorizontalDragCancel: () => setState(() => _dragValue = null),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var star = 1; star <= StarRatingInput.starCount; star++)
                  Icon(
                    shown >= star
                        ? Icons.star_rounded
                        : shown >= star - StarRatingInput._step
                        ? Icons.star_half_rounded
                        : Icons.star_border_rounded,
                    size: starWidth,
                    color: shown >= star - StarRatingInput._step
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
