import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Grid der Bibliothek mit `ImageSize.w342`.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    super.key,
  });

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry)? onSelectEntry;

  @override
  Widget build(BuildContext context) => GridView.builder(
    padding: const EdgeInsets.all(12),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 180,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.58,
    ),
    itemCount: entries.length,
    itemBuilder: (context, index) {
      final entry = entries[index];
      return _LibraryCoverTile(
        key: ValueKey(entry.ref.key),
        entry: entry,
        onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
      );
    },
  );
}

class _LibraryCoverTile extends StatelessWidget {
  const _LibraryCoverTile({required this.entry, this.onTap, super.key});

  final LibraryEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = entry.summary;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: PosterImage(
                posterPath: summary.posterPath,
                size: ImageSize.w342,
                width: double.infinity,
                borderRadius: BorderRadius.zero,
                placeholderLabel: l10n.libraryNoPosterLabel,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (summary.year case final year?)
                        Text(
                          '$year',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      const Spacer(),
                      if (entry.privateRating > 0) ...[
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          _formatRating(entry.privateRating),
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatRating(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1).replaceAll('.', ',');
}
