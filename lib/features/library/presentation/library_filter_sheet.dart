import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/sort_option.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/fsk_logo.dart';
import '../../auth/application/auth_providers.dart';
import '../application/library_filter_providers.dart';
import '../domain/library_filter.dart';
import 'library_labels.dart';

/// Öffnet das Filter- und Sortier-Sheet für die Bibliothek.
Future<void> showLibraryFilterSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const LibraryFilterSheet(),
    );

class LibraryFilterSheet extends ConsumerStatefulWidget {
  const LibraryFilterSheet({super.key});

  @override
  ConsumerState<LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends ConsumerState<LibraryFilterSheet> {
  /// Mindestbewertungen zur Auswahl; 0 heißt „alle“.
  static const _ratingSteps = <double>[0, 3, 3.5, 4, 4.5, 5];

  late LibraryFilter _draft;
  var _showAllGenres = false;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(libraryFilterProvider);
  }

  void _reset() {
    setState(() {
      _draft = LibraryFilter(searchQuery: _draft.searchQuery);
    });
  }

  void _toggleFsk(String rating) {
    final next = {..._draft.fskRatings};
    if (!next.remove(rating)) next.add(rating);
    setState(() => _draft = _draft.copyWith(fskRatings: next));
  }

  void _toggleGenre(int genreId) {
    final next = {..._draft.genreIds};
    if (!next.remove(genreId)) next.add(genreId);
    setState(() => _draft = _draft.copyWith(genreIds: next));
  }

  void _togglePeriod(ReleasePeriod period) {
    final next = {..._draft.releasePeriods};
    if (!next.remove(period)) next.add(period);
    setState(() => _draft = _draft.copyWith(releasePeriods: next));
  }

  void _toggleRuntime(RuntimePreset preset) {
    final selected = _draft.runtimePreset == preset;
    setState(() {
      _draft = _draft.copyWith(
        minRuntimeMinutes: selected ? null : preset.minMinutes,
        maxRuntimeMinutes: selected ? null : preset.maxMinutes,
        // Bei Serien ist die Dauer nur die Folgenlänge: Wer die Dauer
        // einschränkt, sucht Filme.
        mediaType: selected ? _draft.mediaType : MediaType.movie,
      );
    });
  }

  void _apply() {
    ref.read(libraryFilterProvider.notifier).applyFilter(_draft);
    Navigator.of(context).pop();
  }

  void _saveAsDefault(SortOption sort, {required bool ascending}) {
    unawaited(
      ref
          .read(deviceSettingsProvider.notifier)
          .setDefaultSort(sort, ascending: ascending),
    );
    setState(() {
      _draft = _draft.copyWith(sortBy: null, ascending: null);
    });
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.librarySortDefaultSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen(currentUidProvider, (_, _) {
      if (mounted) unawaited(Navigator.of(context).maybePop());
    });
    final deviceSettings = ref.watch(deviceSettingsProvider);
    final effectiveSort = _draft.sortBy ?? deviceSettings.defaultSort;
    final effectiveAscending = _draft.ascending ?? deviceSettings.sortAscending;

    final visibleGenres = _showAllGenres
        ? TmdbGenre.values
        : <TmdbGenre>{
            ...TmdbGenre.primary,
            for (final id in _draft.genreIds) ?TmdbGenre.byId(id),
          }.toList();

    final resultCount = ref.watch(libraryFilterPreviewCountProvider(_draft));
    final totalCount = ref.watch(libraryTotalCountProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                // Wie auf der Startseite blendet der Kopf beim Scrollen aus
                // und wieder ein; bei großer Schrift läuft so nichts über.
                SliverFloatingHeader(
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: _SheetHeader(
                      summary: l10n.libraryFilterResultSummary(
                        resultCount,
                        totalCount,
                      ),
                      onReset: _reset,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  sliver: SliverList.list(
                    children: [
                      _MediaTypeSwitch(
                        selected: _draft.mediaType,
                        onChanged: (type) {
                          setState(
                            () => _draft = _draft.copyWith(mediaType: type),
                          );
                        },
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterGenres,
                        child: _PillWrap(
                          children: [
                            for (final genre in visibleGenres)
                              _Pill(
                                label: tmdbGenreLabel(l10n, genre),
                                selected: _draft.genreIds.contains(genre.id),
                                onTap: () => _toggleGenre(genre.id),
                              ),
                            TextButton(
                              onPressed: () {
                                setState(
                                  () => _showAllGenres = !_showAllGenres,
                                );
                              },
                              child: Text(
                                _showAllGenres
                                    ? l10n.libraryFilterShowFewerGenres
                                    : l10n.libraryFilterShowMoreGenres,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterPrivateRating,
                        child: _PillWrap(
                          children: [
                            for (final rating in _ratingSteps)
                              _Pill(
                                label: _ratingLabel(l10n, rating),
                                selected: _draft.minPrivateRating == rating,
                                onTap: () {
                                  setState(() {
                                    _draft = _draft.copyWith(
                                      minPrivateRating: rating,
                                    );
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterRuntime,
                        child: _PillWrap(
                          children: [
                            for (final preset in RuntimePreset.values)
                              _Pill(
                                label: _runtimeLabel(l10n, preset),
                                selected: _draft.runtimePreset == preset,
                                onTap: () => _toggleRuntime(preset),
                              ),
                          ],
                        ),
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterYear,
                        child: _PillWrap(
                          children: [
                            for (final period in ReleasePeriod.values)
                              _Pill(
                                label: _periodLabel(l10n, period),
                                selected: _draft.releasePeriods.contains(
                                  period,
                                ),
                                onTap: () => _togglePeriod(period),
                              ),
                          ],
                        ),
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterFsk,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (final fsk in LibraryFilter.fskValues)
                              Flexible(
                                child: _FskToggle(
                                  rating: fsk,
                                  selected: _draft.fskRatings.contains(fsk),
                                  onTap: () => _toggleFsk(fsk),
                                ),
                              ),
                          ],
                        ),
                      ),
                      _FilterCard(
                        title: l10n.libraryFilterSort,
                        trailing: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _draft = _draft.copyWith(
                                ascending: !effectiveAscending,
                              );
                            });
                          },
                          icon: Icon(
                            effectiveAscending
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                          ),
                          label: Text(
                            effectiveAscending
                                ? l10n.librarySortAscending
                                : l10n.librarySortDescending,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PillWrap(
                              children: [
                                for (final option in SortOption.values)
                                  _Pill(
                                    label: sortOptionLabel(l10n, option),
                                    selected: effectiveSort == option,
                                    onTap: () {
                                      setState(() {
                                        _draft = _draft.copyWith(
                                          sortBy: option,
                                        );
                                      });
                                    },
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () => _saveAsDefault(
                                effectiveSort,
                                ascending: effectiveAscending,
                              ),
                              child: Text(l10n.librarySortSaveDefault),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: _apply,
                child: Text(l10n.libraryFilterShowResults(resultCount)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 5 ist das Maximum, deshalb dort ohne „ab“.
  static String _ratingLabel(AppLocalizations l10n, double rating) {
    if (rating == 0) return l10n.libraryFilterPrivateRatingAny;
    if (rating == 5) return l10n.libraryFilterPrivateRatingMax;
    return l10n.libraryFilterPrivateRatingFrom(_formatRating(rating));
  }

  static String _runtimeLabel(AppLocalizations l10n, RuntimePreset preset) =>
      switch (preset) {
        RuntimePreset.short => l10n.libraryFilterRuntimeShort,
        RuntimePreset.medium => l10n.libraryFilterRuntimeMedium,
        RuntimePreset.long => l10n.libraryFilterRuntimeLong,
        RuntimePreset.veryLong => l10n.libraryFilterRuntimeVeryLong,
      };

  static String _periodLabel(AppLocalizations l10n, ReleasePeriod period) =>
      switch (period) {
        ReleasePeriod.before2000 => l10n.libraryFilterBefore2000,
        _ => l10n.libraryFilterDecade('${period.firstYear}'),
      };

  static String _formatRating(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1).replaceAll('.', ',');
}

/// Großer Kopf wie auf der Startseite: Titel mit Trefferzahl, rechts
/// Zurücksetzen und Schließen.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.summary, required this.onReset});

  final String summary;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.libraryFilterTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.05,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  summary,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Begrenzt, damit große Schrift den Titel nicht verdrängt; „×“ bleibt
          // am rechten Rand.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: TextButton(
              onPressed: onReset,
              child: Text(l10n.libraryFilterReset),
            ),
          ),
          IconButton.filledTonal(
            tooltip: l10n.libraryFilterClose,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

/// Umschalter „Alle / Filme / Serien“ als durchgehende Pille.
class _MediaTypeSwitch extends StatelessWidget {
  const _MediaTypeSwitch({required this.selected, required this.onChanged});

  final MediaType? selected;
  final ValueChanged<MediaType?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          children: [
            for (final (type, label) in [
              (null, l10n.libraryMediaTypeAll),
              (MediaType.movie, l10n.libraryMediaTypeMoviesPlural),
              (MediaType.tv, l10n.libraryMediaTypeTvPlural),
            ])
              Expanded(
                child: _Pill(
                  label: label,
                  selected: selected == type,
                  color: Colors.transparent,
                  onTap: () => onChanged(type),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Weich gefüllte Fläche für eine Filtergruppe.
class _FilterCard extends StatelessWidget {
  const _FilterCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bei großer Schrift rutscht die Aktion unter die Überschrift.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PillWrap extends StatelessWidget {
  const _PillWrap({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// Auswahlpille ohne Rahmen und Häkchen; gewählt ist sie in der Akzentfarbe
/// gefüllt.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Füllung im nicht gewählten Zustand.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colorScheme.primary : color ?? colorScheme.surface,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FskToggle extends StatelessWidget {
  const _FskToggle({
    required this.rating,
    required this.selected,
    required this.onTap,
  });

  final String rating;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    selected: selected,
    label: AppLocalizations.of(context).libraryFskBadge(rating),
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FskLogo(rating: rating, active: selected),
      ),
    ),
  );
}
