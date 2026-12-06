import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/sort_option.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/countdown_line.dart';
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
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => const LibraryFilterSheet(),
    );

class LibraryFilterSheet extends ConsumerStatefulWidget {
  const LibraryFilterSheet({super.key});

  @override
  ConsumerState<LibraryFilterSheet> createState() => _LibraryFilterSheetState();
}

class _LibraryFilterSheetState extends ConsumerState<LibraryFilterSheet> {
  /// Wählbare Mindestbewertungen.
  static const _ratingSteps = <double>[3, 3.5, 4, 4.5, 5];

  late LibraryFilter _draft;
  var _showAllGenres = false;
  var _tab = _SheetTab.filter;

  /// Immer höchstens eine Zeile ist aufgeklappt.
  _FilterRow? _openRow;

  /// Gerade gespeicherter Standard samt dem Stand davor, solange „Rückgängig“
  /// angeboten wird.
  _SavedDefault? _savedDefault;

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

  void _update(LibraryFilter next) => setState(() => _draft = next);

  void _apply() {
    ref.read(libraryFilterProvider.notifier).applyFilter(_draft);
    Navigator.of(context).pop();
  }

  void _saveAsDefault(SortOption sort, {required bool ascending}) {
    final settings = ref.read(deviceSettingsProvider);
    unawaited(
      ref
          .read(deviceSettingsProvider.notifier)
          .setDefaultSort(sort, ascending: ascending),
    );
    setState(() {
      _savedDefault = _SavedDefault(
        previousSort: settings.defaultSort,
        previousAscending: settings.sortAscending,
        sort: sort,
        ascending: ascending,
      );
      _draft = _draft.copyWith(sortBy: null, ascending: null);
    });
  }

  /// Stellt den früheren Standard wieder her und behält die Auswahl, damit
  /// nichts anderes springt.
  void _undoDefault() {
    final saved = _savedDefault;
    if (saved == null) return;
    unawaited(
      ref
          .read(deviceSettingsProvider.notifier)
          .setDefaultSort(
            saved.previousSort,
            ascending: saved.previousAscending,
          ),
    );
    setState(() {
      _savedDefault = null;
      _draft = _draft.copyWith(sortBy: saved.sort, ascending: saved.ascending);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    ref.listen(currentUidProvider, (_, _) {
      if (mounted) unawaited(Navigator.of(context).maybePop());
    });

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Column(
        children: [
          Expanded(
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                // Die Reiter scrollen mit und kommen beim Hochscrollen zurück;
                // bei großer Schrift läuft so nichts über.
                SliverFloatingHeader(
                  child: ColoredBox(
                    color: theme.colorScheme.surface,
                    child: _SheetTabs(
                      selected: _tab,
                      activeFilterCount: _draft.activeFilterCount,
                      onSelected: (tab) => setState(() => _tab = tab),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverToBoxAdapter(
                    child: switch (_tab) {
                      _SheetTab.filter => _buildFilterTab(l10n),
                      _SheetTab.sort => _buildSortTab(l10n),
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: TextButton(
                    onPressed: _reset,
                    child: Text(l10n.libraryFilterReset),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      textStyle: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: _apply,
                    child: Text(l10n.libraryFilterApply),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTab(AppLocalizations l10n) {
    final visibleGenres = _showAllGenres
        ? TmdbGenre.values
        : <TmdbGenre>{
            ...TmdbGenre.primary,
            for (final id in _draft.genreIds) ?TmdbGenre.byId(id),
          }.toList();
    final type = _draft.mediaType;
    final rating = _draft.minPrivateRating;
    final preset = _draft.runtimePreset;

    Widget row(
      _FilterRow id, {
      required String title,
      required String emptyValue,
      required List<String> selected,
      required Widget child,
    }) => _ExpandableRow(
      title: title,
      value: selected.isEmpty ? emptyValue : selected.join(', '),
      active: selected.isNotEmpty,
      expanded: _openRow == id,
      onToggle: () {
        setState(() => _openRow = _openRow == id ? null : id);
      },
      child: child,
    );

    return _RowGroup(
      children: [
        row(
          _FilterRow.type,
          title: l10n.libraryFilterMediaType,
          emptyValue: l10n.libraryFilterAll,
          selected: [if (type != null) _typeLabel(l10n, type)],
          child: _PillWrap(
            children: [
              for (final option in MediaType.values)
                _Pill(
                  label: _typeLabel(l10n, option),
                  selected: type == option,
                  onTap: () => _update(
                    _draft.copyWith(mediaType: type == option ? null : option),
                  ),
                ),
            ],
          ),
        ),
        row(
          _FilterRow.genres,
          title: l10n.libraryFilterGenres,
          emptyValue: l10n.libraryFilterAll,
          selected: [
            for (final genre in TmdbGenre.values)
              if (_draft.genreIds.contains(genre.id))
                tmdbGenreLabel(l10n, genre),
          ],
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
                  setState(() => _showAllGenres = !_showAllGenres);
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
        row(
          _FilterRow.rating,
          title: l10n.libraryFilterPrivateRating,
          emptyValue: l10n.libraryFilterAll,
          selected: [if (rating > 0) _ratingLabel(l10n, rating)],
          child: _PillWrap(
            children: [
              for (final step in _ratingSteps)
                _Pill(
                  label: _ratingLabel(l10n, step),
                  selected: rating == step,
                  onTap: () => _update(
                    _draft.copyWith(
                      minPrivateRating: rating == step ? 0 : step,
                    ),
                  ),
                ),
            ],
          ),
        ),
        row(
          _FilterRow.runtime,
          title: l10n.libraryFilterRuntime,
          emptyValue: l10n.libraryFilterRuntimeAny,
          selected: [if (preset != null) _runtimeLabel(l10n, preset)],
          child: _PillWrap(
            children: [
              for (final option in RuntimePreset.values)
                _Pill(
                  label: _runtimeLabel(l10n, option),
                  selected: preset == option,
                  onTap: () => _toggleRuntime(option),
                ),
            ],
          ),
        ),
        row(
          _FilterRow.year,
          title: l10n.libraryFilterYear,
          emptyValue: l10n.libraryFilterYearAny,
          selected: [
            for (final period in ReleasePeriod.values)
              if (_draft.releasePeriods.contains(period))
                _periodLabel(l10n, period),
          ],
          child: _PillWrap(
            children: [
              for (final period in ReleasePeriod.values)
                _Pill(
                  label: _periodLabel(l10n, period),
                  selected: _draft.releasePeriods.contains(period),
                  onTap: () => _togglePeriod(period),
                ),
            ],
          ),
        ),
        row(
          _FilterRow.fsk,
          title: l10n.libraryFilterFsk,
          emptyValue: l10n.libraryFilterAll,
          selected: [
            for (final fsk in LibraryFilter.fskValues)
              if (_draft.fskRatings.contains(fsk)) l10n.libraryFskBadge(fsk),
          ],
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
      ],
    );
  }

  Widget _buildSortTab(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final deviceSettings = ref.watch(deviceSettingsProvider);
    final sort = _draft.sortBy ?? deviceSettings.defaultSort;
    final ascending = _draft.ascending ?? deviceSettings.sortAscending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _RowGroup(
          children: [
            for (final option in SortOption.values)
              _SortRow(
                label: sortOptionLabel(l10n, option),
                selected: sort == option,
                ascending: ascending,
                // Erneutes Antippen dreht die Richtung um.
                onTap: () {
                  _savedDefault = null;
                  _update(
                    _draft.copyWith(
                      sortBy: option,
                      ascending: sort == option ? !ascending : ascending,
                    ),
                  );
                },
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            l10n.librarySortFlipHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 18,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.librarySortDefaultLine(
                    sortOptionLabel(l10n, deviceSettings.defaultSort),
                    deviceSettings.sortAscending
                        ? l10n.librarySortAscending
                        : l10n.librarySortDescending,
                  ),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: switch (_savedDefault) {
            final saved? => _DefaultSavedBar(
              key: ValueKey(saved),
              savedLabel: l10n.librarySortSaved,
              undoLabel: l10n.librarySortUndo,
              onUndo: _undoDefault,
              onElapsed: () {
                if (mounted && _savedDefault == saved) {
                  setState(() => _savedDefault = null);
                }
              },
            ),
            _
                when sort == deviceSettings.defaultSort &&
                    ascending == deviceSettings.sortAscending =>
              _DefaultInfoBar(
                key: const ValueKey('is-default'),
                label: l10n.librarySortIsDefault,
              ),
            _ => FilledButton.tonal(
              key: const ValueKey('save-default'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => _saveAsDefault(sort, ascending: ascending),
              child: Text(l10n.librarySortSaveDefault),
            ),
          },
        ),
      ],
    );
  }

  static String _typeLabel(AppLocalizations l10n, MediaType type) =>
      switch (type) {
        MediaType.movie => l10n.libraryMediaTypeMoviesPlural,
        MediaType.tv => l10n.libraryMediaTypeTvPlural,
      };

  /// 5 ist das Maximum, deshalb dort ohne „ab“.
  static String _ratingLabel(AppLocalizations l10n, double rating) {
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

enum _SheetTab { filter, sort }

enum _FilterRow { type, genres, rating, runtime, year, fsk }

/// Die beiden Reiter „Filter“ und „Sortierung“ als große Überschriften wie auf
/// der Startseite.
class _SheetTabs extends StatelessWidget {
  const _SheetTabs({
    required this.selected,
    required this.activeFilterCount,
    required this.onSelected,
  });

  final _SheetTab selected;
  final int activeFilterCount;
  final ValueChanged<_SheetTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Wrap(
        spacing: 20,
        children: [
          for (final (tab, label) in [
            (
              _SheetTab.filter,
              activeFilterCount > 0
                  ? l10n.libraryFilterTabWithCount(activeFilterCount)
                  : l10n.libraryFilterTitle,
            ),
            (_SheetTab.sort, l10n.libraryFilterSort),
          ])
            Semantics(
              container: true,
              button: true,
              selected: selected == tab,
              child: InkWell(
                onTap: () => onSelected(tab),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    label,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: selected == tab
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.7,
                            ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Zusammenhängende Zeilen mit gemeinsamer Rundung und schmalen Fugen.
class _RowGroup extends StatelessWidget {
  const _RowGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        for (final child in children)
          Material(
            color: Theme.of(context).colorScheme.surfaceContainer,
            child: child,
          ),
      ],
    ),
  );
}

/// Filterzeile mit aktuellem Wert; Antippen klappt die Auswahl auf.
class _ExpandableRow extends StatelessWidget {
  const _ExpandableRow({
    required this.title,
    required this.value,
    required this.active,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  final String title;
  final String value;
  final bool active;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          button: true,
          expanded: expanded,
          child: InkWell(
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    // Nicht flexibel, damit Wert und Symbol am rechten Rand
                    // stehen; bei großer Schrift bricht der Titel um.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.5,
                      ),
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: active
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          fontWeight: active ? FontWeight.w700 : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      expanded ? Icons.remove : Icons.add,
                      size: 20,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (expanded)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: child,
          ),
      ],
    );
  }
}

/// Sortieroption; die gewählte zeigt die Richtung als Pfeil.
class _SortRow extends StatelessWidget {
  const _SortRow({
    required this.label,
    required this.selected,
    required this.ascending,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool ascending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurface;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Icon(
                    ascending ? Icons.arrow_upward : Icons.arrow_downward,
                    color: color,
                    semanticLabel: ascending
                        ? l10n.librarySortAscending
                        : l10n.librarySortDescending,
                  ),
              ],
            ),
          ),
        ),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? colorScheme.primary
            : colorScheme.surfaceContainerHighest,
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

/// Gerade gespeicherter Standard und der Stand davor.
@immutable
class _SavedDefault {
  const _SavedDefault({
    required this.previousSort,
    required this.previousAscending,
    required this.sort,
    required this.ascending,
  });

  final SortOption previousSort;
  final bool previousAscending;
  final SortOption sort;
  final bool ascending;

  @override
  bool operator ==(Object other) =>
      other is _SavedDefault &&
      other.previousSort == previousSort &&
      other.previousAscending == previousAscending &&
      other.sort == sort &&
      other.ascending == ascending;

  @override
  int get hashCode =>
      Object.hash(previousSort, previousAscending, sort, ascending);
}

/// Quittung für „Als Standard speichern“: Der Knopf selbst zeigt
/// „Gespeichert“ und bietet kurz „Rückgängig“ an.
class _DefaultSavedBar extends StatelessWidget {
  const _DefaultSavedBar({
    required this.savedLabel,
    required this.undoLabel,
    required this.onUndo,
    required this.onElapsed,
    super.key,
  });

  static const duration = Duration(seconds: 4);

  final String savedLabel;
  final String undoLabel;
  final VoidCallback onUndo;
  final VoidCallback onElapsed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(26)),
        child: ColoredBox(
          color: colors.primary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 49,
                child: Row(
                  children: [
                    const SizedBox(width: 20),
                    Icon(Icons.check, size: 20, color: colors.onPrimary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        savedLabel,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onPrimary,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      onPressed: onUndo,
                      child: Text(undoLabel),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
              CountdownLine(
                duration: duration,
                onElapsed: onElapsed,
                color: colors.onPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Zeigt, dass die gewählte Sortierung schon der Standard ist.
class _DefaultInfoBar extends StatelessWidget {
  const _DefaultInfoBar({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(Radius.circular(26)),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: colors.onSurfaceVariant),
      ),
    );
  }
}
