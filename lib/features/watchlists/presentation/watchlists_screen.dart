import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/inline_notice.dart';
import '../../../shared/widgets/undo_poster_tile.dart';
import '../../auth/application/auth_providers.dart';
import '../application/watchlist_actions.dart';
import '../domain/watchlist.dart';
import 'watchlist_cover_grid.dart';
import 'watchlist_dialogs.dart';
import 'watchlist_error_message.dart';

/// Ansicht zum Verwalten von Watchlists und deren Einträgen.
///
/// Aufgebaut wie die Startseite: großer Seitenkopf, Listen als Chips, darunter
/// das Cover-Raster. Unterstützt direkten Aufruf einer Liste über
/// [initialWatchlistId] (`/watchlists/:id`), Anlegen, Umbenennen, Löschen sowie
/// Entfernen von Einträgen per langem Drücken mit UID-gebundenem Undo.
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
  /// Platz im Raster, an dem der zuletzt entfernte Eintrag stand.
  var _undoIndex = 0;

  /// Fehlermeldung, die der Nutzer schon weggeklickt hat.
  int? _dismissedErrorId;

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Hält eine noch nachlaufende Liste an, sobald der Kopf berührt wird.
  /// Sonst schiebt der Rest der Bewegung den Kopf beim Antippen weg.
  void _stopScrollMotion() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.isScrollingNotifier.value) position.jumpTo(position.pixels);
  }

  /// Wählt eine Liste und zeigt sie von oben, damit der Kopf mit der
  /// Listenauswahl sichtbar bleibt, auch wenn die neue Liste kürzer ist.
  void _selectWatchlist(String id) {
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    ref.read(watchlistActionsProvider.notifier).selectWatchlist(id);
  }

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
    final uid = ref.read(currentUidProvider);
    final name = await showCreateWatchlistDialog(context);
    if (!mounted || name == null || ref.read(currentUidProvider) != uid) return;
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

  /// Menü nach langem Drücken: Eintrag nach oben schieben oder entfernen.
  Future<void> _onItemMenu(
    String watchlistId,
    WatchlistItem item,
    String? uid,
    List<WatchlistItem> shown,
  ) async {
    if (uid == null || ref.read(currentUidProvider) != uid) return;
    final choice = await showWatchlistItemMenu(
      context,
      itemTitle: item.title,
      canMoveToTop: shown.isNotEmpty && shown.first != item,
    );
    if (!mounted || choice == null || ref.read(currentUidProvider) != uid) {
      return;
    }
    switch (choice) {
      case WatchlistItemAction.moveToTop:
        ref
            .read(watchlistActionsProvider.notifier)
            .moveItemToTop(watchlistId, item);
      case WatchlistItemAction.remove:
        await _onRemoveItem(watchlistId, item, uid, shown);
    }
  }

  Future<void> _onRemoveItem(
    String watchlistId,
    WatchlistItem item,
    String? uid,
    List<WatchlistItem> shown,
  ) async {
    if (uid == null || ref.read(currentUidProvider) != uid) return;
    final confirmed = await showRemoveWatchlistItemDialog(
      context,
      itemTitle: item.title,
    );
    if (!mounted || !confirmed || ref.read(currentUidProvider) != uid) return;
    _undoIndex = shown.indexOf(item).clamp(0, shown.length);
    ref.read(watchlistActionsProvider.notifier).removeItem(watchlistId, item);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(currentUidProvider);

    final itemUndo = ref.watch(
      watchlistActionsProvider.select((state) => state.pendingUndo),
    );
    final listUndo = ref.watch(
      watchlistActionsProvider.select((state) => state.pendingDeleteUndo),
    );
    final lastError = ref.watch(
      watchlistActionsProvider.select((state) => state.lastError),
    );
    final actions = ref.read(watchlistActionsProvider.notifier);

    final listsAsync = ref.watch(visibleWatchlistsProvider);
    final activeAsync = ref.watch(
      activeWatchlistProvider(requestedId: widget.initialWatchlistId),
    );
    final active = activeAsync.value;
    final itemsAsync = active == null
        ? null
        : ref.watch(visibleWatchlistItemsProvider(active.id));
    final itemCount = itemsAsync?.value?.length;

    final lists = listsAsync.value ?? const <Watchlist>[];
    // Der Undo-Platzhalter gehört nur in die Liste, aus der er stammt.
    final hasItemUndo =
        itemUndo != null && active != null && itemUndo.watchlistId == active.id;

    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Wie auf der Startseite: Kopf samt Listenauswahl blendet beim
          // Scrollen nach unten aus und nach oben wieder ein.
          SliverFloatingHeader(
            child: Listener(
              onPointerDown: (_) => _stopScrollMotion(),
              child: ColoredBox(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _WatchlistsHeader(
                      countLabel: itemCount == null
                          ? null
                          : l10n.watchlistsItemCount(itemCount),
                      onCreate: () => unawaited(_onCreateWatchlist()),
                      onRename: active == null
                          ? null
                          : () => unawaited(_onRenameWatchlist(active)),
                      onDelete: active == null
                          ? null
                          : () => unawaited(_onDeleteWatchlist(active, uid)),
                    ),
                    if (lists.isNotEmpty)
                      _WatchlistSelectorBar(
                        watchlists: lists,
                        activeId: active?.id,
                        onSelect: _selectWatchlist,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (lastError != null && lastError.id != _dismissedErrorId)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              sliver: SliverToBoxAdapter(
                child: InlineNotice(
                  message: watchlistErrorMessage(l10n, lastError.failure),
                  dismissLabel: l10n.noticeDismiss,
                  onDismiss: () =>
                      setState(() => _dismissedErrorId = lastError.id),
                ),
              ),
            ),
          if (listUndo != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              sliver: SliverToBoxAdapter(
                child: InlineNotice(
                  key: ValueKey(listUndo.id),
                  tone: InlineNoticeTone.info,
                  message: l10n.watchlistsDeletedMessage(
                    listUndo.watchlist.name,
                  ),
                  actionLabel: l10n.watchlistsUndo,
                  onAction: () => actions.undoDeleteWatchlist(listUndo),
                  countdown: UndoPosterTile.defaultDuration,
                  onElapsed: () => actions.clearUndo(listUndo.id),
                ),
              ),
            ),
          switch (listsAsync) {
            AsyncLoading() => const _LoadingSliver(),
            AsyncError(:final error) => _WatchlistsMessageState(
              icon: Icons.error_outline,
              title: l10n.watchlistsLoadErrorTitle,
              body: watchlistErrorMessage(l10n, error),
              actionLabel: l10n.retry,
              onAction: () =>
                  ref.read(watchlistActionsProvider.notifier).retryWatchlists(),
            ),
            AsyncData(:final value) when value.isEmpty =>
              _WatchlistsMessageState(
                icon: Icons.bookmarks_outlined,
                title: l10n.watchlistsEmptyNoListsTitle,
                body: l10n.watchlistsEmptyNoListsBody,
                actionLabel: l10n.watchlistsCreateAction,
                onAction: () => unawaited(_onCreateWatchlist()),
              ),
            AsyncData() => switch (itemsAsync) {
              null || AsyncLoading() => const _LoadingSliver(),
              AsyncError(:final error) => _WatchlistsMessageState(
                icon: Icons.error_outline,
                title: l10n.watchlistsItemsLoadErrorTitle,
                body: watchlistErrorMessage(l10n, error),
                actionLabel: l10n.retry,
                onAction: () => ref
                    .read(watchlistActionsProvider.notifier)
                    .retryItems(active!.id),
              ),
              AsyncData(:final value) when value.isEmpty && !hasItemUndo =>
                _WatchlistsMessageState(
                  icon: Icons.movie_outlined,
                  title: l10n.watchlistsEmptyListTitle,
                  body: l10n.watchlistsEmptyListBody,
                ),
              AsyncData(:final value) => SliverSafeArea(
                top: false,
                minimum: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverPadding(
                  // Unten Platz, damit der FAB die letzte Reihe nicht verdeckt.
                  padding: const EdgeInsets.only(top: 4, bottom: 96),
                  sliver: WatchlistCoverGrid(
                    key: ValueKey((uid, active!.id)),
                    items: value,
                    undoItem: hasItemUndo ? itemUndo.item : null,
                    undoIndex: _undoIndex,
                    onUndo: hasItemUndo
                        ? () => actions.undoRemoveItem(itemUndo)
                        : null,
                    onUndoElapsed: hasItemUndo
                        ? () => actions.clearUndo(itemUndo.id)
                        : null,
                    onRemoveItem: (item) =>
                        unawaited(_onRemoveItem(active.id, item, uid, value)),
                    onMoveItemToTop: (item) => ref
                        .read(watchlistActionsProvider.notifier)
                        .moveItemToTop(active.id, item),
                    onItemMenu: (item) =>
                        unawaited(_onItemMenu(active.id, item, uid, value)),
                    onSelectItem: _onSelectItem,
                  ),
                ),
              ),
            },
          },
        ],
      ),
    );
  }
}

enum _ListAction { rename, delete }

/// Seitenkopf im Stil der Startseite: Zurück und Listenaktionen, darunter der
/// große Titel mit der Anzahl der Einträge.
class _WatchlistsHeader extends StatelessWidget {
  const _WatchlistsHeader({
    required this.countLabel,
    required this.onCreate,
    required this.onRename,
    required this.onDelete,
  });

  final String? countLabel;
  final VoidCallback onCreate;

  /// `null`, solange keine Liste ausgewählt ist.
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Row(
              children: [
                if (Navigator.canPop(context)) const BackButton(),
                const Spacer(),
                IconButton(
                  tooltip: l10n.watchlistsCreateAction,
                  icon: const Icon(Icons.playlist_add),
                  onPressed: onCreate,
                ),
                if (onRename != null && onDelete != null)
                  PopupMenuButton<_ListAction>(
                    icon: const Icon(Icons.more_horiz),
                    onSelected: (action) => switch (action) {
                      _ListAction.rename => onRename!(),
                      _ListAction.delete => onDelete!(),
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: _ListAction.rename,
                        child: Text(l10n.watchlistsRenameAction),
                      ),
                      PopupMenuItem(
                        value: _ListAction.delete,
                        child: Text(l10n.watchlistsDeleteAction),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.watchlistsTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.05,
                    ),
                  ),
                ),
                if (countLabel case final label?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      label,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Listen als gefüllte Pillen in einer seitlich scrollenden Reihe.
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            spacing: 8,
            children: [
              for (final list in watchlists)
                ChoiceChip(
                  label: Text(list.name),
                  selected: list.id == activeId,
                  showCheckmark: false,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  backgroundColor: colorScheme.surfaceContainerHigh,
                  selectedColor: colorScheme.primary,
                  labelStyle: theme.textTheme.labelLarge?.copyWith(
                    color: list.id == activeId
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  onSelected: (selected) {
                    if (selected) onSelect(list.id);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingSliver extends StatelessWidget {
  const _LoadingSliver();

  @override
  Widget build(BuildContext context) => SliverFillRemaining(
    hasScrollBody: false,
    child: Center(
      child: Semantics(
        label: AppLocalizations.of(context).loading,
        child: const CircularProgressIndicator(),
      ),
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
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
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
      ),
    );
  }
}
