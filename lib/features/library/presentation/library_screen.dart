import 'dart:async';

import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/discover_result.dart';
import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/discover_result_slivers.dart';
import '../../../shared/widgets/inline_notice.dart';
import '../../ai_search/application/ai_search_providers.dart';
import '../../ai_search/presentation/ai_gradient_frame.dart';
import '../../ai_search/presentation/ai_search_intro.dart';
import '../../ai_search/presentation/ai_search_section.dart';
import '../../auth/application/auth_providers.dart';
import '../../discover/application/discover_providers.dart';
import '../application/library_actions.dart';
import '../application/library_catalog_providers.dart';
import '../application/library_filter_providers.dart';
import '../application/library_providers.dart';
import '../domain/library_entry.dart';
import 'library_cover_grid.dart';
import 'library_error_message.dart';
import 'library_filter_sheet.dart';

/// Startseite der App: Cover-Raster mit lokaler Suche, Filter und Sortierung.
/// Langes Drücken löscht nach Rückfrage, mit UID-gebundenem Undo. Findet die
/// Suche in der Bibliothek nichts, schwenkt sie in den Katalog um.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({
    this.onSelectEntry,
    this.onOpenWatchlists,
    this.onOpenSettings,
    this.onSelectCatalogTitle,
    this.onSelectCatalogPerson,
    super.key,
  });

  final void Function(LibraryEntry entry)? onSelectEntry;
  final VoidCallback? onOpenWatchlists;
  final VoidCallback? onOpenSettings;
  final void Function(MediaRef ref)? onSelectCatalogTitle;
  final void Function(int personId)? onSelectCatalogPerson;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late final TextEditingController _searchController;
  final FocusNode _searchFocus = FocusNode();
  final ValueNotifier<double> _headerHeight = ValueNotifier(0);

  /// Vertikale Verschiebung des Seitenkopfs: 0 = sichtbar, -Höhe = ausgeblendet.
  final ValueNotifier<double> _headerOffset = ValueNotifier(0);

  /// Platz im Raster, an dem der zuletzt gelöschte Titel stand.
  var _undoIndex = 0;

  /// Fehlermeldung, die der Nutzer schon weggeklickt hat.
  int? _dismissedErrorId;

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth != 0) return false;
    // Mit Fokus im Suchfeld bleibt der Kopf stehen, auch wenn die Liste
    // noch nachläuft.
    if (_searchFocus.hasFocus || notification.metrics.pixels <= 0) {
      _headerOffset.value = 0;
      return false;
    }
    final delta = notification.scrollDelta ?? 0;
    _headerOffset.value = (_headerOffset.value - delta).clamp(
      -_headerHeight.value,
      0.0,
    );
    return false;
  }

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(libraryFilterProvider).searchQuery,
    );
    _searchFocus.addListener(() {
      if (_searchFocus.hasFocus) _headerOffset.value = 0;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    _headerHeight.dispose();
    _headerOffset.dispose();
    super.dispose();
  }

  /// Übernimmt das Beispiel aus dem Einführungshinweis in die Suche.
  void _tryExample(String text) {
    _searchController.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    ref.read(libraryFilterProvider.notifier).setSearchQuery(text);
  }

  void _openCatalogTitle(MediaRef mediaRef) {
    if (widget.onSelectCatalogTitle case final callback?) {
      callback(mediaRef);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) unawaited(router.push<void>(Routes.title(mediaRef)));
  }

  void _openCatalogPerson(int personId) {
    if (widget.onSelectCatalogPerson case final callback?) {
      callback(personId);
      return;
    }
    final router = GoRouter.maybeOf(context);
    if (router != null) unawaited(router.push<void>(Routes.person(personId)));
  }

  Future<void> _confirmDelete(LibraryEntry entry) async {
    final uid = ref.read(currentUidProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => _DeleteEntryDialog(title: entry.summary.title),
    );
    // Nach einem Kontowechsel darf die Antwort nichts mehr löschen.
    if (confirmed != true || !mounted || ref.read(currentUidProvider) != uid) {
      return;
    }
    final shown = ref.read(filteredLibraryProvider).value;
    _undoIndex = (shown?.indexOf(entry) ?? 0).clamp(0, shown?.length ?? 0);
    ref.read(libraryActionsProvider.notifier).deleteEntry(entry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    ref.listen(libraryFilterProvider.select((filter) => filter.searchQuery), (
      _,
      next,
    ) {
      if (_searchController.text != next) {
        _searchController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.length),
        );
      }
    });
    // Der geteilte Entdecken-Suchbegriff entprellt die Katalogsuche.
    ref.listen(libraryCatalogQueryProvider, (_, next) {
      final discoverQuery = ref.read(discoverQueryProvider.notifier);
      if (next == null) {
        discoverQuery.clear();
      } else {
        discoverQuery.setQuery(next);
      }
    });
    final filtered = ref.watch(filteredLibraryProvider);
    final pendingUndo = ref.watch(
      libraryActionsProvider.select((state) => state.pendingUndo),
    );
    final lastError = ref.watch(
      libraryActionsProvider.select((state) => state.lastError),
    );
    final hasLibraryData = ref.watch(
      libraryProvider.select((state) => state.hasValue),
    );
    final totalCount = ref.watch(libraryTotalCountProvider);
    final activeFilterCount = ref.watch(
      libraryFilterProvider.select((filter) => filter.activeFilterCount),
    );
    final hasSearchQuery = ref.watch(
      libraryFilterProvider.select((filter) => filter.hasSearchQuery),
    );

    final emptyLibrary = filtered is AsyncData && totalCount == 0;
    final catalogQuery = ref.watch(libraryCatalogQueryProvider);
    final catalogResults = ref.watch(libraryCatalogResultsProvider);
    final aiActive = catalogQuery != null && ref.watch(aiSearchActiveProvider);
    final aiSearching =
        aiActive && ref.watch(aiSearchProvider(catalogQuery)).isLoading;

    return Scaffold(
      body: Stack(
        children: [
          NotificationListener<ScrollUpdateNotification>(
            onNotification: _onScroll,
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                // Platzhalter in Höhe des Seitenkopfs, der darüber schwebt.
                SliverToBoxAdapter(
                  child: ValueListenableBuilder<double>(
                    valueListenable: _headerHeight,
                    builder: (_, height, _) => SizedBox(height: height),
                  ),
                ),
                if (lastError != null && lastError.id != _dismissedErrorId)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: InlineNotice(
                        message: libraryErrorMessage(l10n, lastError.failure),
                        dismissLabel: l10n.noticeDismiss,
                        onDismiss: () =>
                            setState(() => _dismissedErrorId = lastError.id),
                      ),
                    ),
                  ),
                if (catalogResults != null && catalogQuery != null)
                  _CatalogSearchSlivers(
                    query: catalogQuery,
                    results: catalogResults,
                    aiActive: aiActive,
                    libraryIsEmpty: emptyLibrary,
                    onSelectTitle: _openCatalogTitle,
                    onSelectPerson: _openCatalogPerson,
                  )
                else
                  switch (filtered) {
                    AsyncLoading() => SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Semantics(
                          label: l10n.loading,
                          child: const CircularProgressIndicator(),
                        ),
                      ),
                    ),
                    AsyncError(:final error) => SliverFillRemaining(
                      hasScrollBody: false,
                      child: _LibraryMessageState(
                        icon: Icons.error_outline,
                        title: l10n.libraryLoadErrorTitle,
                        body: libraryErrorMessage(l10n, error),
                        actionLabel: l10n.retry,
                        onAction: () =>
                            ref.read(libraryActionsProvider.notifier).retry(),
                      ),
                    ),
                    AsyncData() when emptyLibrary && pendingUndo == null =>
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _LibraryMessageState(
                          icon: Icons.movie_outlined,
                          title: l10n.libraryEmptyTitle,
                          body: l10n.libraryEmptyBody,
                        ),
                      ),
                    AsyncData(:final value)
                        when value.isEmpty && pendingUndo == null =>
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _LibraryMessageState(
                          icon: Icons.search_off,
                          title: l10n.libraryNoMatchesTitle,
                          body: l10n.libraryNoMatchesBody,
                          actionLabel: l10n.libraryResetFilters,
                          onAction: () => ref
                              .read(libraryFilterProvider.notifier)
                              .resetAll(),
                        ),
                      ),
                    AsyncData(:final value) => SliverSafeArea(
                      top: false,
                      minimum: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverPadding(
                        padding: const EdgeInsets.only(top: 4, bottom: 24),
                        sliver: LibraryCoverGrid(
                          entries: value,
                          undoEntry: pendingUndo?.entry,
                          undoIndex: _undoIndex,
                          onUndo: pendingUndo == null
                              ? null
                              : () => ref
                                    .read(libraryActionsProvider.notifier)
                                    .undoDelete(pendingUndo),
                          onUndoElapsed: pendingUndo == null
                              ? null
                              : () => ref
                                    .read(libraryActionsProvider.notifier)
                                    .clearUndo(pendingUndo.id),
                          onSelectEntry: widget.onSelectEntry,
                          onDeleteEntry: (entry) =>
                              unawaited(_confirmDelete(entry)),
                        ),
                      ),
                    ),
                  },
              ],
            ),
          ),
          // Seitenkopf samt Suche: blendet beim Scrollen nach unten aus und
          // nach oben wieder ein, bleibt aber komplett stehen, solange das
          // Suchfeld den Fokus hat.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _headerOffset,
              builder: (_, offset, child) =>
                  Transform.translate(offset: Offset(0, offset), child: child),
              child: _MeasureSize(
                onChange: (size) => _headerHeight.value = size.height,
                child: ColoredBox(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _LibraryHeader(
                        totalCount: hasLibraryData ? totalCount : null,
                        shownCount:
                            hasLibraryData &&
                                catalogQuery == null &&
                                (activeFilterCount > 0 || hasSearchQuery)
                            ? filtered.value?.length
                            : null,
                        activeFilterCount: activeFilterCount,
                        onOpenWatchlists: () {
                          if (widget.onOpenWatchlists case final callback?) {
                            callback();
                            return;
                          }
                          final router = GoRouter.maybeOf(context);
                          if (router != null) {
                            unawaited(router.push<void>('/watchlists'));
                          }
                        },
                        onOpenFilters: () =>
                            unawaited(showLibraryFilterSheet(context)),
                        onOpenSettings: () {
                          if (widget.onOpenSettings case final callback?) {
                            callback();
                            return;
                          }
                          final router = GoRouter.maybeOf(context);
                          if (router != null) {
                            unawaited(router.push<void>(Routes.settings));
                          }
                        },
                      ),
                      if (filtered is AsyncData)
                        SafeArea(
                          top: false,
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AiSearchIntro(
                                  active: !hasSearchQuery,
                                  onTryExample: _tryExample,
                                ),
                                _SearchPill(
                                  controller: _searchController,
                                  focusNode: _searchFocus,
                                  hasQuery: hasSearchQuery,
                                  catalogMode: catalogQuery != null,
                                  aiActive: aiActive,
                                  aiSearching: aiSearching,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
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

/// Meldet die Größe des Kindes nach dem Layout.
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onChange, required super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMeasureSize renderObject,
  ) => renderObject.onChange = onChange;
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onChange);

  ValueChanged<Size> onChange;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _last) return;
    _last = size;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(size));
  }
}

/// Großer Seitenkopf: Anzahl der Titel, rechts Watchlists, Filter (mit Zähler
/// aktiver Filter) und Einstellungen.
class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader({
    required this.totalCount,
    required this.shownCount,
    required this.activeFilterCount,
    required this.onOpenWatchlists,
    required this.onOpenFilters,
    required this.onOpenSettings,
  });

  final int? totalCount;

  /// Anzahl der Treffer bei aktiver Suche oder aktiven Filtern, sonst `null`.
  final int? shownCount;
  final int activeFilterCount;
  final VoidCallback onOpenWatchlists;
  final VoidCallback onOpenFilters;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: switch (totalCount) {
                final count? => Text(
                  switch (shownCount) {
                    final shown? when shown != count =>
                      l10n.libraryFilteredCount(shown, count),
                    _ => l10n.libraryTotalCount(count),
                  },
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.normal,
                    letterSpacing: -1,
                    height: 1.05,
                  ),
                ),
                null => const SizedBox.shrink(),
              },
            ),
            IconButton(
              tooltip: l10n.watchlistsOpenAction,
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: onOpenWatchlists,
            ),
            IconButton(
              tooltip: l10n.libraryOpenFilters,
              icon: Badge(
                isLabelVisible: activeFilterCount > 0,
                label: Text('$activeFilterCount'),
                child: const Icon(Icons.tune),
              ),
              onPressed: onOpenFilters,
            ),
            IconButton(
              tooltip: l10n.settingsOpenAction,
              icon: const Icon(Icons.settings_outlined),
              onPressed: onOpenSettings,
            ),
          ],
        ),
      ),
    );
  }
}

/// Suchfeld als gefüllte Pille ohne Rahmen; „×“ leert die Suche. Im
/// Katalogmodus zeigt sie eine Weltkugel und eine Kontur in der Akzentfarbe.
class _SearchPill extends ConsumerWidget {
  const _SearchPill({
    required this.controller,
    required this.focusNode,
    required this.hasQuery,
    required this.catalogMode,
    required this.aiActive,
    required this.aiSearching,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasQuery;
  final bool catalogMode;

  /// Die KI ist für den Suchbegriff zuständig: KI-Zeichen und KI-Rand.
  final bool aiActive;
  final bool aiSearching;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const shape = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(999)),
      borderSide: BorderSide.none,
    );
    final accentBorder = shape.copyWith(
      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
    );
    // Der Rand muss bei Fokuswechsel neu gezeichnet werden, ebenso der
    // Tastatur-Button.
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, _) => AiGradientFrame(
        borderRadius: const BorderRadius.all(Radius.circular(999)),
        visible: aiActive,
        rotating: aiSearching,
        child: TextField(
          controller: controller,
          focusNode: focusNode,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n.librarySearchHint,
            prefixIcon: Padding(
              padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
              child: aiActive
                  ? Icon(
                      aiSearchIcon,
                      key: const ValueKey('search-pill-ai-icon'),
                      color: AppColors.of(theme).ai,
                      semanticLabel: l10n.aiSearchBarLabel,
                    )
                  : catalogMode
                  ? Icon(Icons.public, color: colorScheme.primary)
                  : const Icon(Icons.search),
            ),
            suffixIcon: hasQuery
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Nach dem Absenden ist die Tastatur weg; dieser Knopf
                      // holt sie zurück.
                      if (!focusNode.hasFocus)
                        IconButton(
                          tooltip: l10n.librarySearchShowKeyboard,
                          icon: const Icon(Icons.keyboard_outlined),
                          onPressed: focusNode.requestFocus,
                        ),
                      IconButton(
                        tooltip: l10n.libraryClearSearch,
                        icon: const Icon(Icons.clear),
                        onPressed: () => ref
                            .read(libraryFilterProvider.notifier)
                            .clearSearch(),
                      ),
                    ],
                  )
                : null,
            filled: true,
            fillColor: colorScheme.surfaceContainerHigh,
            border: shape,
            enabledBorder: catalogMode && !aiActive ? accentBorder : shape,
            // Mit KI-Rand trägt der Verlauf den Rahmen.
            focusedBorder: aiActive ? shape : accentBorder,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
          ),
          onChanged: (query) =>
              ref.read(libraryFilterProvider.notifier).setSearchQuery(query),
          // „Suchen“ blendet die Tastatur aus, damit die Treffer frei liegen.
          onSubmitted: (_) => focusNode.unfocus(),
        ),
      ),
    );
  }
}

/// Katalogtreffer unter der Bibliothekssuche, mit Hinweis und Weg zurück.
class _CatalogSearchSlivers extends ConsumerWidget {
  const _CatalogSearchSlivers({
    required this.query,
    required this.results,
    required this.aiActive,
    required this.libraryIsEmpty,
    required this.onSelectTitle,
    required this.onSelectPerson,
  });

  static const _bottomPadding = 24.0;

  final String query;
  final AsyncValue<List<DiscoverResult>> results;

  /// Die Katalogsuche blieb leer und die KI übernimmt.
  final bool aiActive;

  /// Eine leere Bibliothek hat nichts, wohin „Zurück“ führen könnte.
  final bool libraryIsEmpty;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final libraryRefs = ref.watch(discoverLibraryRefsProvider);
    final hasAiOutcome = ref.watch(
      aiLastOutcomeProvider.select((outcome) => outcome != null),
    );
    final aiSection = SliverFillRemaining(
      child: AiSearchSection(
        query: query,
        libraryRefs: libraryRefs,
        onSelectTitle: onSelectTitle,
        onSelectPerson: onSelectPerson,
        bottomPadding: _bottomPadding,
        noResultsFallback: _LibraryMessageState(
          icon: Icons.search_off,
          title: l10n.discoverNoResultsTitle,
          body: l10n.discoverNoResultsBody(query),
        ),
      ),
    );
    return SliverMainAxisGroup(
      slivers: [
        if (!libraryIsEmpty)
          SliverToBoxAdapter(
            child: SafeArea(
              top: false,
              bottom: false,
              child: _CatalogBanner(
                onBack: () => ref
                    .read(libraryCatalogDismissalProvider.notifier)
                    .dismiss(query),
              ),
            ),
          ),
        switch (results) {
          AsyncData(:final value) when value.isNotEmpty => SliverSafeArea(
            top: false,
            minimum: EdgeInsets.zero,
            sliver: DiscoverResultSlivers(
              results: value,
              libraryRefs: libraryRefs,
              onSelectTitle: onSelectTitle,
              onSelectPerson: onSelectPerson,
              bottomPadding: _bottomPadding,
            ),
          ),
          AsyncData() when aiActive => aiSection,
          // Die Titelsuche läuft neu, vorher gab es KI-Treffer: Sie bleiben
          // abgedunkelt stehen, statt das Ergebnis komplett neu zu laden.
          AsyncLoading() when hasAiOutcome => aiSection,
          AsyncData() => SliverFillRemaining(
            hasScrollBody: false,
            child: _LibraryMessageState(
              icon: Icons.search_off,
              title: l10n.discoverNoResultsTitle,
              body: l10n.discoverNoResultsBody(query),
            ),
          ),
          AsyncError(:final error) => SliverFillRemaining(
            hasScrollBody: false,
            child: _LibraryMessageState(
              icon: Icons.error_outline,
              title: l10n.discoverLoadErrorTitle,
              body: libraryErrorMessage(l10n, error),
              actionLabel: l10n.retry,
              onAction: () => ref.invalidate(discoverResultsProvider),
            ),
          ),
          _ => SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Semantics(
                label: l10n.loading,
                child: const CircularProgressIndicator(),
              ),
            ),
          ),
        },
      ],
    );
  }
}

class _CatalogBanner extends StatelessWidget {
  const _CatalogBanner({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Material(
        color: colorScheme.surfaceContainer,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: colorScheme.onSurfaceVariant),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.libraryCatalogBannerTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      l10n.libraryCatalogBannerBody,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onBack,
                child: Text(l10n.libraryCatalogBack),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rückfrage vor dem Löschen; schließt sich bei Abmeldung oder Kontowechsel.
class _DeleteEntryDialog extends ConsumerWidget {
  const _DeleteEntryDialog({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(currentUidProvider, (_, _) {
      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) Navigator.of(context).pop(false);
    });
    return ConfirmDialog(
      title: l10n.libraryDeleteConfirmTitle,
      message: l10n.libraryDeleteConfirmMessage(title),
      confirmLabel: l10n.libraryDeleteAction,
      cancelLabel: l10n.libraryDeleteCancel,
    );
  }
}

class _LibraryMessageState extends StatelessWidget {
  const _LibraryMessageState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      // Bei sehr großer Schrift scrollt der Hinweis, statt überzulaufen.
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
