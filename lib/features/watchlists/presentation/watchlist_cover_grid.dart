import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../../../shared/widgets/undo_poster_tile.dart';
import '../../title/application/title_providers.dart';
import '../domain/watchlist.dart';

/// Lazy gebautes Cover-Raster der Einträge einer Watchlist als Sliver, in
/// denselben Maßen wie die Bibliothek. Langes Drücken entfernt; der entfernte
/// Eintrag bleibt als [UndoPosterTile] an seinem Platz ([undoItem] bei
/// [undoIndex]), bis die Rückgängig-Frist abläuft.
class WatchlistCoverGrid extends StatelessWidget {
  const WatchlistCoverGrid({
    required this.items,
    required this.onRemoveItem,
    required this.onMoveItemToTop,
    required this.onItemMenu,
    required this.onSelectItem,
    this.undoItem,
    this.undoIndex = 0,
    this.onUndo,
    this.onUndoElapsed,
    super.key,
  });

  final List<WatchlistItem> items;
  final void Function(WatchlistItem item) onRemoveItem;
  final void Function(WatchlistItem item) onMoveItemToTop;

  /// Langes Drücken auf eine Kachel: Menü mit „Nach oben schieben“ und
  /// „Entfernen“.
  final void Function(WatchlistItem item) onItemMenu;
  final void Function(WatchlistItem item) onSelectItem;

  /// Gerade entfernter Eintrag, der noch zurückgeholt werden kann.
  final WatchlistItem? undoItem;

  /// Platz in [items], an dem der Eintrag vor dem Entfernen stand.
  final int undoIndex;
  final VoidCallback? onUndo;
  final VoidCallback? onUndoElapsed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final undo = undoItem;
    final slot = undo == null ? -1 : undoIndex.clamp(0, items.length);
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2 / 3,
      ),
      itemCount: items.length + (undo == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (undo != null && index == slot) {
          return UndoPosterTile(
            key: ValueKey('undo-${undo.ref.key}'),
            title: undo.title,
            label: l10n.watchlistsRemovedTileLabel,
            undoLabel: l10n.watchlistsUndo,
            duration: UndoPosterTile.defaultDuration,
            onUndo: onUndo ?? () {},
            onElapsed: onUndoElapsed ?? () {},
          );
        }
        final item = items[undo != null && index > slot ? index - 1 : index];
        void remove() => onRemoveItem(item);
        return Semantics(
          key: ValueKey(item.ref.key),
          customSemanticsActions: {
            if (index > 0)
              CustomSemanticsAction(
                label: l10n.watchlistsMoveToTopAction,
              ): () =>
                  onMoveItemToTop(item),
            CustomSemanticsAction(label: l10n.watchlistsRemoveItemAction):
                remove,
          },
          // Die Bewertung lädt erst für sichtbare Kacheln (lazy Raster).
          child: Consumer(
            builder: (context, ref, _) => PosterTitleTile(
              posterPath: item.posterPath,
              title: item.title,
              subtitle: switch (item.ref.type) {
                MediaType.movie => l10n.watchlistsMediaTypeMovie,
                MediaType.tv => l10n.watchlistsMediaTypeTv,
              },
              rating: ref.watch(tmdbRatingProvider(item.ref)),
              placeholderLabel: l10n.watchlistsNoPosterLabel,
              onTap: () => onSelectItem(item),
              onLongPress: () => onItemMenu(item),
            ),
          ),
        );
      },
    );
  }
}
