import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Gemeinsame Bibliotheksmarkierung für Suchtreffer und Filmografie.
class LibraryMembershipBadge extends StatelessWidget {
  const LibraryMembershipBadge({this.compact = false, super.key});

  static const _darkGreen = Color(0xFF14532D);
  static const _lightGreen = Color(0xFFBBF7D0);

  final bool compact;

  /// Akzent für Text, Symbol und den Rahmen um ein gespeichertes Poster.
  static Color accentOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? _lightGreen
      : _darkGreen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = AppLocalizations.of(context).libraryMembershipLabel;
    final accent = accentOf(context);
    final background = theme.brightness == Brightness.dark
        ? _darkGreen
        : _lightGreen;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 4 : 8,
            vertical: 4,
          ),
          child: compact
              ? Semantics(
                  label: label,
                  child: Icon(Icons.check, size: 16, color: accent),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bookmark_added_outlined,
                      size: 16,
                      color: accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: accent,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
