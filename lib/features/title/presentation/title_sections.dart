import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import 'title_labels.dart';

/// Header mit Backdrop (sofern geladen), Poster, Titel und Meta-Daten.
class TitleHeaderSection extends StatelessWidget {
  const TitleHeaderSection({
    required this.mediaRef,
    required this.summary,
    required this.oscarWins,
    this.backdropPath,
    super.key,
  });

  final MediaRef mediaRef;
  final TitleSummary summary;
  final int oscarWins;
  final String? backdropPath;

  void _showFskDialog(BuildContext context, String fsk) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.libraryFskBadge(fsk)),
        content: Text(titleFskDescription(l10n, fsk)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.titleDialogClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final genreLabels = [
      for (final id in summary.genreIds)
        if (TmdbGenre.byId(id) case final genre?) titleGenreLabel(l10n, genre),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (backdropPath != null && backdropPath!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: PosterImage(
                posterPath: backdropPath,
                size: ImageSize.w780,
                placeholderLabel: l10n.libraryNoPosterLabel,
                width: double.infinity,
                borderRadius: const BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PosterImage(
              posterPath: summary.posterPath,
              size: ImageSize.w342,
              placeholderLabel: l10n.libraryNoPosterLabel,
              width: 112,
              height: 168,
              borderRadius: const BorderRadius.all(Radius.circular(10)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    summary.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetaChip(
                        label: titleMediaTypeLabel(l10n, mediaRef.type),
                      ),
                      if (summary.year case final year?)
                        _MetaChip(label: '$year'),
                      if (summary.runtimeMinutes case final minutes?)
                        _MetaChip(label: l10n.libraryRuntimeMinutes(minutes)),
                      if (summary.fsk case final fsk? when fsk.isNotEmpty)
                        ActionChip(
                          label: Text(l10n.libraryFskBadge(fsk)),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _showFskDialog(context, fsk),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (summary.voteAverage > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 18,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.titleTmdbRating(
                                summary.voteAverage.toStringAsFixed(1),
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (oscarWins > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.emoji_events_outlined,
                              size: 18,
                              color: colorScheme.tertiary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.oscarWinsCount(oscarWins),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (genreLabels.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final label in genreLabels)
                Chip(
                  label: Text(label),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: theme.textTheme.bodySmall),
    );
  }
}

/// Interaktive 0..5-Sterne-Bewertung für Titel in der Bibliothek.
class TitleRatingSection extends StatelessWidget {
  const TitleRatingSection({
    required this.rating,
    required this.onRatingChanged,
    super.key,
  });

  final double rating;
  final ValueChanged<double> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.titlePrivateRatingLabel,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.titlePrivateRatingValue(formatDecimalRating(rating)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var star = 1; star <= 5; star++)
                  IconButton(
                    tooltip: l10n.titlePrivateRatingStarSemantic('$star'),
                    icon: Icon(
                      rating >= star
                          ? Icons.star_rounded
                          : rating >= star - 0.5
                          ? Icons.star_half_rounded
                          : Icons.star_border_rounded,
                      color: rating >= star - 0.5
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    onPressed: () {
                      final next = rating == star.toDouble()
                          ? 0.0
                          : star.toDouble();
                      onRatingChanged(next);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Beschreibung mit optionalem Ausklappen bei längeren Texten.
class TitleOverviewSection extends StatefulWidget {
  const TitleOverviewSection({required this.overview, super.key});

  final String overview;

  @override
  State<TitleOverviewSection> createState() => _TitleOverviewSectionState();
}

class _TitleOverviewSectionState extends State<TitleOverviewSection> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = widget.overview.trim();
    final isLong = text.length > 220;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.titleOverviewHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (text.isEmpty)
          Text(
            l10n.titleOverviewEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else ...[
          Text(
            text,
            maxLines: _expanded || !isLong ? null : 4,
            overflow: _expanded || !isLong ? null : TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
          if (isLong)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded
                      ? l10n.titleOverviewShowLess
                      : l10n.titleOverviewShowMore,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

/// Trailer-Abschnitt zum Öffnen der YouTube-Trailer per `url_launcher`.
class TitleTrailerSection extends StatelessWidget {
  const TitleTrailerSection({
    required this.youtubeKeys,
    required this.onOpenTrailer,
    super.key,
  });

  final List<String> youtubeKeys;
  final ValueChanged<String> onOpenTrailer;

  @override
  Widget build(BuildContext context) {
    if (youtubeKeys.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.titleTrailerHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        FilledButton.tonalIcon(
          onPressed: () => onOpenTrailer(youtubeKeys.first),
          icon: const Icon(Icons.play_circle_outline),
          label: Text(l10n.titleTrailerOpenYoutube),
        ),
      ],
    );
  }
}

/// Regie und horizontale Besetzungsliste; Tap navigiert zu `/person/:id`.
class TitleCastSection extends StatelessWidget {
  const TitleCastSection({
    required this.director,
    required this.cast,
    required this.onOpenPerson,
    super.key,
  });

  final PersonCredit? director;
  final List<CastMember> cast;
  final ValueChanged<int> onOpenPerson;

  @override
  Widget build(BuildContext context) {
    if (director == null && cast.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (director case final dir?) ...[
          Row(
            children: [
              Text(
                '${l10n.titleDirectorLabel}: ',
                style: theme.textTheme.titleSmall,
              ),
              Flexible(
                child: TextButton(
                  onPressed: () => onOpenPerson(dir.personId),
                  child: Text(dir.name, overflow: TextOverflow.ellipsis),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        if (cast.isNotEmpty) ...[
          Text(l10n.titleCastHeading, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cast.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (_, index) {
                final member = cast[index];
                return SizedBox(
                  width: 100,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onOpenPerson(member.personId),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PosterImage(
                          posterPath: member.profilePath,
                          size: ImageSize.w185,
                          placeholderLabel: member.name,
                          width: 100,
                          height: 132,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          member.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (member.character case final character?
                            when character.isNotEmpty)
                          Text(
                            character,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

/// Watch-Provider in Deutschland mit verpflichtender JustWatch-Attribution.
class TitleWatchProvidersSection extends StatelessWidget {
  const TitleWatchProvidersSection({
    required this.providers,
    required this.onOpenLink,
    super.key,
  });

  final WatchProviders providers;
  final ValueChanged<String> onOpenLink;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final link = providers.link;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.titleProvidersHeading, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (providers.isEmpty)
          Text(
            l10n.titleProvidersEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else ...[
          if (providers.flatrate.isNotEmpty)
            _ProviderGroup(
              title: l10n.titleProvidersFlatrate,
              items: providers.flatrate,
              onTap: link == null ? null : () => onOpenLink(link),
            ),
          if (providers.rent.isNotEmpty)
            _ProviderGroup(
              title: l10n.titleProvidersRent,
              items: providers.rent,
              onTap: link == null ? null : () => onOpenLink(link),
            ),
          if (providers.buy.isNotEmpty)
            _ProviderGroup(
              title: l10n.titleProvidersBuy,
              items: providers.buy,
              onTap: link == null ? null : () => onOpenLink(link),
            ),
        ],
        const SizedBox(height: 6),
        Text(
          l10n.titleProvidersAttribution,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (link != null && link.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => onOpenLink(link),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(l10n.titleProvidersOpenLink),
            ),
          ),
      ],
    );
  }
}

class _ProviderGroup extends StatelessWidget {
  const _ProviderGroup({
    required this.title,
    required this.items,
    required this.onTap,
  });

  final String title;
  final List<WatchProvider> items;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final provider in items)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: onTap,
                  child: Tooltip(
                    message: provider.name,
                    child: PosterImage(
                      posterPath: provider.logoPath,
                      size: ImageSize.w92,
                      placeholderLabel: provider.name,
                      width: 44,
                      height: 44,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Empfehlungen als horizontale Liste; Tap navigiert zum jeweiligen Titel.
class TitleRecommendationsSection extends StatelessWidget {
  const TitleRecommendationsSection({
    required this.recommendations,
    required this.onOpenTitle,
    super.key,
  });

  final List<RecommendedTitle> recommendations;
  final ValueChanged<MediaRef> onOpenTitle;

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.titleRecommendationsHeading,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 204,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recommendations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, index) {
              final rec = recommendations[index];
              return SizedBox(
                width: 106,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => onOpenTitle(rec.ref),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PosterImage(
                        posterPath: rec.summary.posterPath,
                        size: ImageSize.w185,
                        placeholderLabel: rec.summary.title,
                        width: 106,
                        height: 158,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rec.summary.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Nicht-blockierendes Skeleton für nachladende TMDB-Abschnitte.
class TitleDetailsSkeleton extends StatelessWidget {
  const TitleDetailsSkeleton({required this.includeHeader, super.key});

  final bool includeHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Semantics(
      label: l10n.loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (includeHeader) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonBox(width: 112, height: 168, color: color),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SkeletonBox(
                        width: double.infinity,
                        height: 24,
                        color: color,
                      ),
                      const SizedBox(height: 12),
                      _SkeletonBox(width: 140, height: 16, color: color),
                      const SizedBox(height: 8),
                      _SkeletonBox(width: 100, height: 16, color: color),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
          _SkeletonBox(width: 120, height: 18, color: color),
          const SizedBox(height: 8),
          _SkeletonBox(width: double.infinity, height: 14, color: color),
          const SizedBox(height: 6),
          _SkeletonBox(width: double.infinity, height: 14, color: color),
          const SizedBox(height: 6),
          _SkeletonBox(width: 220, height: 14, color: color),
          const SizedBox(height: 20),
          _SkeletonBox(width: 160, height: 18, color: color),
          const SizedBox(height: 10),
          Row(
            children: [
              _SkeletonBox(width: 44, height: 44, color: color),
              const SizedBox(width: 8),
              _SkeletonBox(width: 44, height: 44, color: color),
              const SizedBox(width: 8),
              _SkeletonBox(width: 44, height: 44, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
  );
}
