import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../core/domain/image_size.dart';
import '../tmdb_rating_format.dart';
import 'poster_image.dart';

/// Poster-Kachel mit Titel und Zusatzzeile auf dem Bild, das nur dahinter
/// weich gezeichnet und abgedunkelt ist. Füllt den vorgegebenen Platz.
class PosterTitleTile extends StatelessWidget {
  const PosterTitleTile({
    required this.posterPath,
    required this.title,
    required this.placeholderLabel,
    this.subtitle,
    this.detail,
    this.rating,
    this.placeholderIcon = Icons.movie_outlined,
    this.dense = false,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  static const radius = BorderRadius.all(Radius.circular(14));

  /// Höhe des Übergangs oberhalb des Texts.
  static const _fadeHeight = 20.0;

  /// Unabhängig vom Theme dunkel, damit der weiße Text auf jedem Poster
  /// lesbar bleibt.
  static const _dim = Color(0x8C000000);

  final String? posterPath;
  final String title;
  final String placeholderLabel;
  final IconData placeholderIcon;
  final String? subtitle;

  /// Weitere Zeile zwischen Titel und [subtitle], bei Bedarf gekürzt.
  final String? detail;

  /// TMDB-Bewertung (0 bis 10) als Plakette oben links; ohne Wert oder bei 0
  /// bleibt sie weg. Die Bibliothek zeigt sie nicht, dort zählt die eigene.
  final double? rating;

  /// Kleinere Schrift und Abstände für Raster mit schmalen Kacheln.
  final bool dense;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fadeHeight = dense ? 16.0 : _fadeHeight;
    final inset = dense ? 8.0 : 10.0;
    final secondaryStyle = (dense ? textTheme.labelSmall : textTheme.bodyMedium)
        ?.copyWith(color: Colors.white.withValues(alpha: 0.9));
    final poster = PosterImage(
      posterPath: posterPath,
      size: dense ? ImageSize.w342 : ImageSize.w500,
      width: double.infinity,
      height: double.infinity,
      borderRadius: BorderRadius.zero,
      placeholderLabel: placeholderLabel,
      placeholderIcon: placeholderIcon,
    );

    return ClipRRect(
      borderRadius: radius,
      // Die App nutzt kein Ripple (`NoSplash`); InkWell liefert Gesten und
      // Semantik für die ganze Kachel.
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            fit: StackFit.expand,
            children: [
              poster,
              if (rating case final rating? when rating > 0)
                Positioned(
                  top: inset - 2,
                  left: inset - 2,
                  child: _RatingBadge(rating: rating, dense: dense),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                // So hoch wie der Text samt Übergang.
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: _BlurredBackdrop(
                        // Ohne Poster gibt es nichts weichzuzeichnen.
                        poster: posterPath?.isNotEmpty ?? false ? poster : null,
                        posterHeight: constraints.maxHeight,
                        fadeHeight: fadeHeight,
                        dim: _dim,
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          inset,
                          fadeHeight,
                          inset,
                          inset - 1,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bei großer Schrift kürzt der Titel, statt
                            // überzulaufen.
                            Flexible(
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (dense
                                            ? textTheme.labelLarge
                                            : textTheme.titleMedium)
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          height: 1.15,
                                          letterSpacing: -0.1,
                                        ),
                              ),
                            ),
                            if (detail case final detail?)
                              Flexible(
                                child: Text(
                                  detail,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: secondaryStyle,
                                ),
                              ),
                            if (subtitle case final subtitle?)
                              Flexible(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      subtitle,
                                      style: secondaryStyle,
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
    );
  }
}

/// Plakette „★ 72“ auf dunklem Grund, auf jedem Poster lesbar.
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating, required this.dense});

  final double rating;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final style =
        (dense
                ? Theme.of(context).textTheme.labelSmall
                : Theme.of(context).textTheme.labelMedium)
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xB3000000),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text('★ ${formatTmdbRating(rating)}', style: style),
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
