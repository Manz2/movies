import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/sort_option.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/fsk_logo.dart';
import '../../../shared/widgets/star_rating_input.dart';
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
      builder: (_) => const LibraryFilterSheet(),
    );

class LibraryFilterSheet extends ConsumerStatefulWidget {
  const LibraryFilterSheet({super.key});

  @override
  ConsumerState<LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends ConsumerState<LibraryFilterSheet> {
  late LibraryFilter _draft;
  late TextEditingController _yearFromController;
  late TextEditingController _yearToController;
  var _showAllGenres = false;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(libraryFilterProvider);
    _yearFromController = TextEditingController(
      text: _draft.minYear?.toString() ?? '',
    );
    _yearToController = TextEditingController(
      text: _draft.maxYear?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _yearFromController.dispose();
    _yearToController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _draft = LibraryFilter(searchQuery: _draft.searchQuery);
      _yearFromController.clear();
      _yearToController.clear();
    });
  }

  void _toggleFsk(String rating) {
    final next = {..._draft.fskRatings};
    if (!next.remove(rating)) next.add(rating);
    setState(() => _draft = _draft.copyWith(fskRatings: next));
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.librarySortDefaultSaved)),
    );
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

    final runtimeRange = RangeValues(
      (_draft.minRuntimeMinutes ?? LibraryFilter.minRuntimeBound).toDouble(),
      (_draft.maxRuntimeMinutes ?? LibraryFilter.maxRuntimeBound).toDouble(),
    );

    final visibleGenres = _showAllGenres
        ? TmdbGenre.values
        : <TmdbGenre>{
            ...TmdbGenre.primary,
            for (final id in _draft.genreIds) ?TmdbGenre.byId(id),
          }.toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.libraryFilterTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                TextButton(
                  onPressed: _reset,
                  child: Text(l10n.libraryFilterReset),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                _SectionHeader(title: l10n.libraryFilterMediaType),
                const SizedBox(height: 8),
                SegmentedButton<MediaType?>(
                  segments: [
                    ButtonSegment<MediaType?>(
                      value: null,
                      label: Text(l10n.libraryMediaTypeAll),
                    ),
                    ButtonSegment<MediaType?>(
                      value: MediaType.movie,
                      label: Text(l10n.libraryMediaTypeMoviesPlural),
                    ),
                    ButtonSegment<MediaType?>(
                      value: MediaType.tv,
                      label: Text(l10n.libraryMediaTypeTvPlural),
                    ),
                  ],
                  selected: {_draft.mediaType},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _draft = _draft.copyWith(mediaType: selection.first);
                    });
                  },
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: l10n.libraryFilterFsk),
                const SizedBox(height: 8),
                Row(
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
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _SectionHeader(title: l10n.libraryFilterRuntime),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _runtimeLabel(l10n, _draft),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                RangeSlider(
                  values: runtimeRange,
                  min: LibraryFilter.minRuntimeBound.toDouble(),
                  max: LibraryFilter.maxRuntimeBound.toDouble(),
                  divisions: 30,
                  labels: RangeLabels(
                    '${runtimeRange.start.round()}',
                    '${runtimeRange.end.round()}',
                  ),
                  onChanged: (values) {
                    final min = values.start.round();
                    final max = values.end.round();
                    final minRuntime = min <= LibraryFilter.minRuntimeBound
                        ? null
                        : min;
                    final maxRuntime = max >= LibraryFilter.maxRuntimeBound
                        ? null
                        : max;
                    setState(() {
                      _draft = _draft.copyWith(
                        minRuntimeMinutes: minRuntime,
                        maxRuntimeMinutes: maxRuntime,
                        // Bei Serien ist die Dauer nur die Folgenlänge: Wer die
                        // Dauer einschränkt, sucht Filme.
                        mediaType: minRuntime == null && maxRuntime == null
                            ? _draft.mediaType
                            : MediaType.movie,
                      );
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SectionHeader(
                        title: l10n.libraryFilterPrivateRating,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _draft.minPrivateRating <= 0
                          ? l10n.libraryFilterPrivateRatingAny
                          : l10n.libraryFilterPrivateRatingFrom(
                              _formatRating(_draft.minPrivateRating),
                            ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Center(
                  child: StarRatingInput(
                    value: _draft.minPrivateRating,
                    semanticLabel: l10n.libraryFilterPrivateRating,
                    semanticValue: (value) =>
                        l10n.ratingStarsValue(_formatRating(value)),
                    onChanged: (value) {
                      setState(() {
                        _draft = _draft.copyWith(minPrivateRating: value);
                      });
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _SectionHeader(title: l10n.libraryFilterGenres),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final genre in visibleGenres)
                      FilterChip(
                        label: Text(tmdbGenreLabel(l10n, genre)),
                        selected: _draft.genreIds.contains(genre.id),
                        onSelected: (selected) {
                          final next = {..._draft.genreIds};
                          if (selected) {
                            next.add(genre.id);
                          } else {
                            next.remove(genre.id);
                          }
                          setState(() {
                            _draft = _draft.copyWith(genreIds: next);
                          });
                        },
                      ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () {
                      setState(() => _showAllGenres = !_showAllGenres);
                    },
                    child: Text(
                      _showAllGenres
                          ? l10n.libraryFilterShowFewerGenres
                          : l10n.libraryFilterShowMoreGenres,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _SectionHeader(title: l10n.libraryFilterYear),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _yearFromController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.libraryFilterYearFrom,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _draft = _draft.copyWith(
                              minYear: int.tryParse(value),
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _yearToController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.libraryFilterYearTo,
                          border: const OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _draft = _draft.copyWith(
                              maxYear: int.tryParse(value),
                            );
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _SectionHeader(title: l10n.libraryFilterSort),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownMenu<SortOption>(
                        key: ValueKey(effectiveSort),
                        expandedInsets: EdgeInsets.zero,
                        initialSelection: effectiveSort,
                        dropdownMenuEntries: [
                          for (final option in SortOption.values)
                            DropdownMenuEntry<SortOption>(
                              value: option,
                              label: sortOptionLabel(l10n, option),
                            ),
                        ],
                        onSelected: (option) {
                          if (option == null) return;
                          setState(() {
                            _draft = _draft.copyWith(sortBy: option);
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filledTonal(
                      tooltip: effectiveAscending
                          ? l10n.librarySortAscending
                          : l10n.librarySortDescending,
                      icon: Icon(
                        effectiveAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                      ),
                      onPressed: () {
                        setState(() {
                          _draft = _draft.copyWith(
                            ascending: !effectiveAscending,
                          );
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _saveAsDefault(
                    effectiveSort,
                    ascending: effectiveAscending,
                  ),
                  icon: const Icon(Icons.save_outlined),
                  label: Text(l10n.librarySortSaveDefault),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _apply,
                child: Text(l10n.libraryFilterApply),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _runtimeLabel(AppLocalizations l10n, LibraryFilter filter) {
    final min = filter.minRuntimeMinutes;
    final max = filter.maxRuntimeMinutes;
    if (min != null && max != null) {
      return l10n.libraryFilterRuntimeRange(min, max);
    }
    if (min != null) return l10n.libraryFilterRuntimeFrom(min);
    if (max != null) return l10n.libraryFilterRuntimeTo(max);
    return l10n.libraryFilterRuntimeAny;
  }

  static String _formatRating(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1).replaceAll('.', ',');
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) =>
      Text(title, style: Theme.of(context).textTheme.titleSmall);
}
