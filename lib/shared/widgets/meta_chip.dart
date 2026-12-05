import 'package:material_ui/material_ui.dart';

/// Kleine Angabe unter der Überschrift einer Detailseite.
class MetaChip extends StatelessWidget {
  const MetaChip({
    required this.label,
    this.icon,
    this.iconColor,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Color? iconColor;

  /// Ausgeschriebene Fassung für Screenreader, wenn [label] abkürzt.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.85,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            semanticsLabel: semanticLabel,
            style: theme.textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}
