import 'dart:ui' show ImageFilter;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Raster der Bibliothek als Sliver: immer zwei Titel pro
/// Reihe, Poster in `ImageSize.w500`. Titel und Jahr liegen auf dem Poster,
/// das nur dahinter weich gezeichnet und abgedunkelt ist.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    this.onDeleteEntry,
    super.key,
  });

  static const columnCount = 2;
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

  /// Höhe des Übergangs oberhalb des Texts.
  static const _fadeHeight = 20.0;

  /// Unabhängig vom Theme dunkel, damit der weiße Text auf jedem Poster
  /// lesbar bleibt.
  static const _dim = Color(0x8C000000);

  final LibraryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final summary = entry.summary;
    final poster = PosterImage(
      posterPath: summary.posterPath,
      size: ImageSize.w500,
      width: double.infinity,
      height: double.infinity,
      borderRadius: BorderRadius.zero,
      placeholderLabel: l10n.libraryNoPosterLabel,
    );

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
          child: LayoutBuilder(
            builder: (context, constraints) => Stack(
              fit: StackFit.expand,
              children: [
                poster,
                Align(
                  alignment: Alignment.bottomCenter,
                  // So hoch wie der Text samt Übergang.
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: _BlurredBackdrop(
                          // Ohne Poster gibt es nichts weichzuzeichnen.
                          poster: summary.posterPath?.isNotEmpty ?? false
                              ? poster
                              : null,
                          posterHeight: constraints.maxHeight,
                          fadeHeight: _fadeHeight,
                          dim: _dim,
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            10,
                            _fadeHeight,
                            10,
                            9,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Bei großer Schrift kürzt der Titel, statt
                              // überzulaufen.
                              Flexible(
                                child: Text(
                                  summary.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleMedium?.copyWith(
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
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: Colors.white.withValues(
                                            alpha: 0.9,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Abgedunkelter, weichgezeichneter Ausschnitt vom unteren Rand des Posters,
/// der über [fadeHeight] nach oben ausläuft.
class _BlurredBackdrop extends StatelessWidget {
  const _BlurredBackdrop({
    required this.poster,
    required this.posterHeight,
    required this.fadeHeight,
    required this.dim,
  });

  final Widget? poster;
  final double posterHeight;
  final double fadeHeight;
  final Color dim;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (bounds) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: const [Color(0x00000000), Color(0xFF000000)],
        stops: [0, (fadeHeight / bounds.height).clamp(0.0, 1.0)],
      ).createShader(bounds),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(color: dim),
        child: poster == null
            ? const SizedBox.expand()
            : ClipRect(
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  minHeight: posterHeight,
                  maxHeight: posterHeight,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 8,
                      sigmaY: 8,
                      tileMode: TileMode.clamp,
                    ),
                    child: poster,
                  ),
                ),
              ),
      ),
    ),
  );
}
