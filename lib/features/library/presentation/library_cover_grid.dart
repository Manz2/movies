import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Raster der Bibliothek als Sliver: immer drei Titel pro
/// Reihe, Poster in `ImageSize.w342`. Titel und Jahr liegen auf dem Poster
/// über einem dunklen Verlauf, die eigene Bewertung als Plakette oben rechts.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    this.onDeleteEntry,
    super.key,
  });

  static const columnCount = 3;
  static const _spacing = 10.0;
  static const _posterAspect = 1.5;

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry)? onSelectEntry;

  /// Langes Drücken auf ein Cover.
  final void Function(LibraryEntry entry)? onDeleteEntry;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columnCount,
      mainAxisSpacing: _spacing,
      crossAxisSpacing: _spacing,
      childAspectRatio: 1 / _posterAspect,
    ),
    itemCount: entries.length,
    itemBuilder: (context, index) {
      final entry = entries[index];
      return _LibraryCoverTile(
        key: ValueKey(entry.ref.key),
        entry: entry,
        onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
        onDelete: onDeleteEntry == null ? null : () => onDeleteEntry!(entry),
      );
    },
  );
}

class _LibraryCoverTile extends StatelessWidget {
  const _LibraryCoverTile({
    required this.entry,
    this.onTap,
    this.onDelete,
    super.key,
  });

  static const _radius = BorderRadius.all(Radius.circular(14));

  /// Der Verlauf ist unabhängig vom Theme dunkel, damit der weiße Text auf
  /// jedem Poster lesbar bleibt.
  static const _scrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.35, 0.7, 1],
    colors: [Color(0x00000000), Color(0x99000000), Color(0xE6000000)],
  );

  final LibraryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final summary = entry.summary;

    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.libraryDeleteAction): ?onDelete,
      },
      child: ClipRRect(
        borderRadius: _radius,
        // Die App nutzt kein Ripple (`NoSplash`); InkWell liefert Gesten und
        // Semantik für die ganze Kachel.
        child: InkWell(
          onTap: onTap,
          onLongPress: onDelete,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterImage(
                posterPath: summary.posterPath,
                size: ImageSize.w342,
                width: double.infinity,
                height: double.infinity,
                borderRadius: BorderRadius.zero,
                placeholderLabel: l10n.libraryNoPosterLabel,
              ),
              const DecoratedBox(decoration: BoxDecoration(gradient: _scrim)),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 7),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Bei großer Schrift kürzt der Titel, statt überzulaufen.
                    Flexible(
                      child: Text(
                        summary.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                    if (summary.year case final year?)
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$year',
                              style: textTheme.bodySmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (entry.privateRating > 0)
                Positioned(
                  top: 6,
                  right: 6,
                  child: _RatingPlaque(rating: entry.privateRating),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eigene Bewertung als dunkle Plakette; ersetzt das Herz der Vorlage, weil es
/// keine Favoriten gibt, wohl aber die private Sternebewertung.
class _RatingPlaque extends StatelessWidget {
  const _RatingPlaque({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0xB3000000),
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(5, 2, 7, 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star_rounded,
              size: 14,
              // Helle Variante der Primärfarbe, lesbar auf dem dunklen Grund.
              color: colorScheme.brightness == Brightness.dark
                  ? colorScheme.primary
                  : colorScheme.inversePrimary,
            ),
            const SizedBox(width: 2),
            Text(
              _formatRating(rating),
              // Wächst mit der Schrift, aber begrenzt, damit sie das Poster
              // nicht verdeckt.
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.4),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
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
