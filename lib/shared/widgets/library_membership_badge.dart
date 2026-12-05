import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Bibliotheksmarkierung für Suchtreffer.
class LibraryMembershipBadge extends StatelessWidget {
  const LibraryMembershipBadge({super.key});

  static const _darkGreen = Color(0xFF14532D);
  static const _lightGreen = Color(0xFFBBF7D0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final label = AppLocalizations.of(context).libraryMembershipLabel;
    final accent = dark ? _lightGreen : _darkGreen;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? _darkGreen : _lightGreen,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bookmark_added_outlined, size: 16, color: accent),
              const SizedBox(width: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(color: accent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
