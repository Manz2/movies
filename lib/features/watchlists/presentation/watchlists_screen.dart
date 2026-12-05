import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../auth/application/auth_providers.dart';
import '../application/watchlist_actions.dart';
import '../domain/watchlist.dart';
import 'watchlist_dialogs.dart';
import 'watchlist_error_message.dart';
import 'watchlist_items_list.dart';

/// Ansicht zum Verwalten von Watchlists und deren Einträgen.
///
/// Unterstützt direkten Aufruf einer Liste über [initialWatchlistId]
/// (`/watchlists/:id`), Anlegen, Umbenennen, Löschen sowie Wischlöschen von
/// Einträgen mit UID-gebundenem Undo.
class WatchlistsScreen extends ConsumerStatefulWidget {
  const WatchlistsScreen({
    this.initialWatchlistId,
    this.onSelectItem,
    super.key,
  });

  final String? initialWatchlistId;
  final void Function(WatchlistItem item)? onSelectItem;

  @override
  ConsumerState<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends ConsumerState<WatchlistsScreen> {
  @override
  void didUpdateWidget(covariant WatchlistsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialWatchlistId != widget.initialWatchlistId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(watchlistActionsProvider.notifier).clearLocalSelection();
      });
    }
  }

  Future<void> _onCreateWatchlist() async {
    final l10n = AppLocalizations.of(context);
    final name = await showWatchlistNameDialog(
      context,
      title: l10n.watchlistsCreateTitle,
      confirmLabel: l10n.watchlistsCreate,
    );
    if (!mounted || name == null) return;
    ref.read(watchlistActionsProvider.notifier).createWatchlist(name);
  }

  Future<void> _onRenameWatchlist(Watchlist watchlist) async {
    final l10n = AppLocalizations.of(context);
    final name = await showWatchlistNameDialog(
      context,
      title: l10n.watchlistsRenameTitle,
      confirmLabel: l10n.watchlistsSave,
      initialName: watchlist.name,
    );
    if (!mounted || name == null) return;
    ref
        .read(watchlistActionsProvider.notifier)
        .renameWatchlist(watchlist.id, name);
  }

  Future<void> _onDeleteWatchlist(Watchlist watchlist, String? uid) async {
    if (uid == null || ref.read(currentUidProvider) != uid) return;
    final confirmed = await showDeleteWatchlistDialog(
      context,
      watchlistName: watchlist.name,
    );
    if (!mounted || !confirmed || ref.read(currentUidProvider) != uid) return;
    ref
        .read(watchlistActionsProvider.notifier)
        .deleteWatchlistWithUndo(watchlist);
  }

  Future<bool> _confirmRemoveItem(WatchlistItem item, String? uid) async {
    if (uid == null || ref.read(currentUidProvider) != uid) return false;
    final confirmed = await showRemoveWatchlistItemDialog(
      context,
      itemTitle: item.title,
    );
    return mounted && confirmed && ref.read(currentUidProvider) == uid;
  }

  void _onSelectItem(WatchlistItem item) {
    if (widget.onSelectItem case final callback?) {
      callback(item);
      return;
    }
    unawaited(
      context.push<void>('/title/${item.ref.type.name}/${item.ref.tmdbId}'),
    );
  }

  void _showUndoSnackBar(int undoId, String message, VoidCallback onUndo) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    final controller = messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(
          label: l10n.watchlistsUndo,
          onPressed: () {
            if (mounted) onUndo();
          },
        ),
      ),
    );
    unawaited(
      controller.closed.then((reason) {
        if (!mounted || reason == SnackBarClosedReason.action) return;
        ref.read(watchlistActionsProvider.notifier).clearUndo(undoId);
      }),
    );
  }

  void _showErrorSnackBar(WatchlistCommandError commandError) {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(watchlistErrorMessage(l10n, commandError.failure)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(currentUidProvider);

    ref.listen(currentUidProvider, (_, _) {
      ScaffoldMessenger.maybeOf(context)?.removeCurrentSnackBar();
    });
    ref.listen(
      watchlistActionsProvider.select(
        (state) => (state.pendingUndo, state.pendingDeleteUndo),
      ),
      (previous, next) {
        switch (next) {
          case (final item?, _):
            _showUndoSnackBar(
              item.id,
              l10n.watchlistsItemRemovedMessage(item.item.title),
              () => ref
                  .read(watchlistActionsProvider.notifier)
                  .undoRemoveItem(item),
            );
          case (_, final list?):
            _showUndoSnackBar(
              list.id,
              l10n.watchlistsDeletedMessage(list.watchlist.name),
              () => ref
                  .read(watchlistActionsProvider.notifier)
                  .undoDeleteWatchlist(list),
            );
          case (null, null) when previous != (null, null):
            ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
          case (null, null):
            break;
        }
      },
    );
    ref.listen(watchlistActionsProvider.select((state) => state.lastError), (
      previous,
      next,
    ) {
      if (next != null && next.id != previous?.id) {
        _showErrorSnackBar(next);
      }
    });

    final listsAsync = ref.watch(visibleWatchlistsProvider);
    final activeAsync = ref.watch(
      activeWatchlistProvider(requestedId: widget.initialWatchlistId),
    );
    final active = activeAsync.value;
    final itemsAsync = active == null
        ? null
        : ref.watch(visibleWatchlistItemsProvider(active.id));
    final itemCount = itemsAsync?.value?.length;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.watchlistsTitle),
            if (itemCount != null)
              Text(
                l10n.watchlistsItemCount(itemCount),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.watchlistsCreateAction,
            icon: const Icon(Icons.add),
            onPressed: () => unawaited(_onCreateWatchlist()),
          ),
          if (active != null) ...[
            IconButton(
              tooltip: l10n.watchlistsRenameAction,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => unawaited(_onRenameWatchlist(active)),
            ),
            IconButton(
              tooltip: l10n.watchlistsDeleteAction,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => unawaited(_onDeleteWatchlist(active, uid)),
            ),
          ],
        ],
      ),
      body: switch (listsAsync) {
        AsyncLoading() => Center(
          child: Semantics(
            label: l10n.loading,
            child: const CircularProgressIndicator(),
          ),
        ),
        AsyncError(:final error) => _WatchlistsMessageState(
          icon: Icons.error_outline,
          title: l10n.watchlistsLoadErrorTitle,
          body: watchlistErrorMessage(l10n, error),
          actionLabel: l10n.retry,
          onAction: () =>
              ref.read(watchlistActionsProvider.notifier).retryWatchlists(),
        ),
        AsyncData(:final value) when value.isEmpty => _WatchlistsMessageState(
          icon: Icons.bookmarks_outlined,
          title: l10n.watchlistsEmptyNoListsTitle,
          body: l10n.watchlistsEmptyNoListsBody,
          actionLabel: l10n.watchlistsCreateAction,
          onAction: () => unawaited(_onCreateWatchlist()),
        ),
        AsyncData(:final value) => Column(
          children: [
            _WatchlistSelectorBar(
              watchlists: value,
              activeId: active?.id,
              onSelect: (id) => ref
                  .read(watchlistActionsProvider.notifier)
                  .selectWatchlist(id),
            ),
            const Divider(height: 1),
            Expanded(
              child: switch (itemsAsync) {
                null || AsyncLoading() => Center(
                  child: Semantics(
                    label: l10n.loading,
                    child: const CircularProgressIndicator(),
                  ),
                ),
                AsyncError(:final error) => _WatchlistsMessageState(
                  icon: Icons.error_outline,
                  title: l10n.watchlistsItemsLoadErrorTitle,
                  body: watchlistErrorMessage(l10n, error),
                  actionLabel: l10n.retry,
                  onAction: () => ref
                      .read(watchlistActionsProvider.notifier)
                      .retryItems(active!.id),
                ),
                AsyncData(:final value) when value.isEmpty =>
                  _WatchlistsMessageState(
                    icon: Icons.movie_outlined,
                    title: l10n.watchlistsEmptyListTitle,
                    body: l10n.watchlistsEmptyListBody,
                  ),
                AsyncData(:final value) => WatchlistItemsList(
                  key: ValueKey((uid, active!.id)),
                  watchlistId: active.id,
                  items: value,
                  confirmRemove: (item) => _confirmRemoveItem(item, uid),
                  onRemove: (item) {
                    if (ref.read(currentUidProvider) != uid) return;
                    ref
                        .read(watchlistActionsProvider.notifier)
                        .removeItem(active.id, item);
                  },
                  onSelectItem: _onSelectItem,
                ),
              },
            ),
          ],
        ),
      },
    );
  }
}

class _WatchlistSelectorBar extends StatelessWidget {
  const _WatchlistSelectorBar({
    required this.watchlists,
    required this.activeId,
    required this.onSelect,
  });

  final List<Watchlist> watchlists;
  final String? activeId;
  final void Function(String watchlistId) onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: watchlists.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final list = watchlists[index];
        return ChoiceChip(
          label: Text(list.name),
          selected: list.id == activeId,
          onSelected: (selected) {
            if (selected) onSelect(list.id);
          },
        );
      },
    ),
  );
}

class _WatchlistsMessageState extends StatelessWidget {
  const _WatchlistsMessageState({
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
      child: Padding(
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
