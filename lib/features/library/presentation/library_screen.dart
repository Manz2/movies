import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../auth/application/auth_providers.dart';
import '../application/library_actions.dart';
import '../application/library_filter_providers.dart';
import '../application/library_providers.dart';
import '../domain/library_entry.dart';
import 'library_cover_grid.dart';
import 'library_error_message.dart';
import 'library_filter_sheet.dart';

/// Startseite der App: Cover-Raster mit lokaler Suche, Filter und Sortierung.
/// Langes Drücken löscht nach Rückfrage, mit UID-gebundenem Undo.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({
    this.onSelectEntry,
    this.onOpenDiscover,
    this.onOpenWatchlists,
    this.onOpenSettings,
    super.key,
  });

  final void Function(LibraryEntry entry)? onSelectEntry;
  final VoidCallback? onOpenDiscover;
  final VoidCallback? onOpenWatchlists;
  final VoidCallback? onOpenSettings;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(libraryFilterProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
    ref.read(libraryActionsProvider.notifier).deleteEntry(entry);
  }

  void _showUndoSnackBar(PendingLibraryUndo undo) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.libraryDeletedMessage(undo.entry.summary.title)),
        action: SnackBarAction(
          label: l10n.libraryUndo,
          onPressed: () =>
              ref.read(libraryActionsProvider.notifier).undoDelete(undo),
        ),
      ),
    );
    unawaited(
      controller.closed.then((reason) {
        if (!mounted || reason == SnackBarClosedReason.action) return;
        ref.read(libraryActionsProvider.notifier).clearUndo(undo.id);
      }),
    );
  }

  void _showErrorSnackBar(LibraryCommandError commandError) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(libraryErrorMessage(l10n, commandError.failure))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    ref.listen(currentUidProvider, (_, _) {
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    });
    ref.listen(
      libraryFilterProvider.select((filter) => filter.searchQuery),
      (_, next) {
        if (_searchController.text != next) {
          _searchController.value = TextEditingValue(
            text: next,
            selection: TextSelection.collapsed(offset: next.length),
          );
        }
      },
    );
    ref.listen(
      libraryActionsProvider.select((state) => state.pendingUndo),
      (previous, next) {
        if (next == null) {
          if (previous != null) {
            ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
          }
          return;
        }
        if (next.id != previous?.id) {
          _showUndoSnackBar(next);
        }
      },
    );
    ref.listen(
      libraryActionsProvider.select((state) => state.lastError),
      (previous, next) {
        if (next != null && next.id != previous?.id) {
          _showErrorSnackBar(next);
        }
      },
    );

    final filtered = ref.watch(filteredLibraryProvider);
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

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.libraryTitle),
            if (hasLibraryData)
              Text(
                l10n.libraryTotalCount(totalCount),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.watchlistsOpenAction,
            icon: const Icon(Icons.bookmarks_outlined),
            onPressed: () {
              if (widget.onOpenWatchlists case final callback?) {
                callback();
                return;
              }
              final router = GoRouter.maybeOf(context);
              if (router != null) {
                unawaited(router.push<void>('/watchlists'));
              }
            },
          ),
          IconButton(
            tooltip: l10n.libraryOpenFilters,
            icon: Badge(
              isLabelVisible: activeFilterCount > 0,
              label: Text('$activeFilterCount'),
              child: const Icon(Icons.tune),
            ),
            onPressed: () => unawaited(showLibraryFilterSheet(context)),
          ),
          IconButton(
            tooltip: l10n.settingsOpenAction,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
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
        ],
      ),
      body: switch (filtered) {
        AsyncLoading() => Center(
          child: Semantics(
            label: l10n.loading,
            child: const CircularProgressIndicator(),
          ),
        ),
        AsyncError(:final error) => _LibraryMessageState(
          icon: Icons.error_outline,
          title: l10n.libraryLoadErrorTitle,
          body: libraryErrorMessage(l10n, error),
          actionLabel: l10n.retry,
          onAction: () => ref.read(libraryActionsProvider.notifier).retry(),
        ),
        AsyncData() when totalCount == 0 => _LibraryMessageState(
          icon: Icons.movie_outlined,
          title: l10n.libraryEmptyTitle,
          body: l10n.libraryEmptyBody,
        ),
        AsyncData(:final value) => CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            // Blendet beim Scrollen nach unten aus und nach oben wieder ein.
            SliverFloatingHeader(
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: l10n.librarySearchHint,
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: hasSearchQuery
                            ? IconButton(
                                tooltip: l10n.libraryClearSearch,
                                icon: const Icon(Icons.clear),
                                onPressed: () => ref
                                    .read(libraryFilterProvider.notifier)
                                    .clearSearch(),
                              )
                            : null,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (query) => ref
                          .read(libraryFilterProvider.notifier)
                          .setSearchQuery(query),
                    ),
                  ),
                ),
              ),
            ),
            if (value.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _LibraryMessageState(
                  icon: Icons.search_off,
                  title: l10n.libraryNoMatchesTitle,
                  body: l10n.libraryNoMatchesBody,
                  actionLabel: l10n.libraryResetFilters,
                  onAction: () =>
                      ref.read(libraryFilterProvider.notifier).resetAll(),
                ),
              )
            else
              SliverSafeArea(
                top: false,
                minimum: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverPadding(
                  // Unten Platz, damit der FAB die letzte Reihe nicht verdeckt.
                  padding: const EdgeInsets.only(top: 4, bottom: 88),
                  sliver: LibraryCoverGrid(
                    entries: value,
                    onSelectEntry: widget.onSelectEntry,
                    onDeleteEntry: (entry) => unawaited(_confirmDelete(entry)),
                  ),
                ),
              ),
          ],
        ),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.discoverOpenTooltip,
        onPressed: () {
          final handler = widget.onOpenDiscover;
          if (handler != null) {
            handler();
            return;
          }
          final router = GoRouter.maybeOf(context);
          if (router != null) {
            unawaited(router.push<void>(Routes.discover));
          }
        },
        child: const Icon(Icons.add),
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
