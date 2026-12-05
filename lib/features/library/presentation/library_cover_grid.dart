import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Raster der Bibliothek als Sliver: immer drei Titel pro
/// Reihe, Poster in `ImageSize.w342`.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    this.onDeleteEntry,
    super.key,
  });

  static const columnCount = 3;
  static const _spacing = 12.0;
  static const _posterAspect = 1.5;
  static const _textPadding = 8.0;
  static const _textGap = 2.0;
  static const _ratingIconSize = 14.0;

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry)? onSelectEntry;

  /// Langes Drücken auf ein Cover.
  final void Function(LibraryEntry entry)? onDeleteEntry;

  @override
  Widget build(BuildContext context) {
    final textHeight = _textBlockHeight(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            (constraints.crossAxisExtent - (columnCount - 1) * _spacing) /
            columnCount;
        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
            mainAxisExtent: tileWidth * _posterAspect + textHeight,
          ),
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return _LibraryCoverTile(
              key: ValueKey(entry.ref.key),
              entry: entry,
              onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
              onDelete: onDeleteEntry == null
                  ? null
                  : () => onDeleteEntry!(entry),
            );
          },
        );
      },
    );
  }

  /// Höhe des Textbereichs unter dem Poster; wächst mit der Schriftgröße, damit
  /// die Kachel nicht überläuft.
  static double _textBlockHeight(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    double lineHeight(TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: 'Ag', style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: 1,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final metaHeight = lineHeight(textTheme.bodySmall);
    return 2 * _textPadding +
        lineHeight(textTheme.titleSmall) +
        _textGap +
        (metaHeight > _ratingIconSize ? metaHeight : _ratingIconSize);
  }
}

class _LibraryCoverTile extends StatelessWidget {
  const _LibraryCoverTile({
    required this.entry,
    this.onTap,
    this.onDelete,
    super.key,
  });

  final LibraryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final summary = entry.summary;

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.libraryDeleteAction): ?onDelete,
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: onTap,
          onLongPress: onDelete,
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
                padding: const EdgeInsets.all(LibraryCoverGrid._textPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: LibraryCoverGrid._textGap),
                    // Bei großer Schrift verkleinern sich Jahr und Bewertung,
                    // statt aus der schmalen Kachel zu laufen.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              summary.year?.toString() ?? '',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                        if (entry.privateRating > 0)
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: LibraryCoverGrid._ratingIconSize,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    _formatRating(entry.privateRating),
                                    style: theme.textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _formatRating(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1).replaceAll('.', ',');
}
