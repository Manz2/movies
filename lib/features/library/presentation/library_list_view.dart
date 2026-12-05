import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/list_row_extent.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/library_entry.dart';
import 'library_labels.dart';

/// Lazy gebaute Listenansicht der Bibliothek mit Wischlöschen.
class LibraryListView extends StatelessWidget {
  const LibraryListView({
    required this.entries,
    required this.onDelete,
    this.onSelectEntry,
    super.key,
  });

  static const double itemExtent = 104;

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry) onDelete;
  final void Function(LibraryEntry entry)? onSelectEntry;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: entries.length,
    itemExtent: listRowExtent(context, itemExtent),
    padding: const EdgeInsets.symmetric(vertical: 4),
    itemBuilder: (context, index) {
      final entry = entries[index];
      return _LibraryListItem(
        entry: entry,
        onDelete: () => onDelete(entry),
        onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
      );
    },
  );
}

class _LibraryListItem extends StatelessWidget {
  const _LibraryListItem({
    required this.entry,
    required this.onDelete,
    this.onTap,
  });

  final LibraryEntry entry;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = entry.summary;
    final metadata = _formatMetadata(l10n, entry);

    return Dismissible(
      key: ValueKey(entry.ref.key),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: colorScheme.errorContainer,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              label: l10n.libraryDeleteAction,
              child: Icon(
                Icons.delete_outline,
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              PosterImage(
                posterPath: summary.posterPath,
                size: ImageSize.w185,
                width: 56,
                height: 84,
                placeholderLabel: l10n.libraryNoPosterLabel,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metadata,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (entry.privateRating > 0) ...[
                const SizedBox(width: 12),
                _RatingBadge(rating: entry.privateRating),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static String _formatMetadata(AppLocalizations l10n, LibraryEntry entry) {
    final summary = entry.summary;
    final parts = <String>[
      mediaTypeLabel(l10n, entry.ref.type),
      if (summary.year case final year?) '$year',
      if (summary.runtimeMinutes case final minutes?)
        l10n.libraryRuntimeMinutes(minutes),
      if (summary.fsk case final fsk?) l10n.libraryFskBadge(fsk),
    ];
    return parts.join(' · ');
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: 18, color: colorScheme.primary),
        const SizedBox(width: 2),
        Text(
          _formatRating(rating),
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  static String _formatRating(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1).replaceAll('.', ',');
}
