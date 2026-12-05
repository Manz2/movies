import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../domain/watchlist.dart';

/// Lazy gebautes Cover-Raster der Einträge einer Watchlist als Sliver, in
/// denselben Maßen wie die Bibliothek. Langes Drücken entfernt.
class WatchlistCoverGrid extends StatelessWidget {
  const WatchlistCoverGrid({
    required this.items,
    required this.onRemoveItem,
    required this.onSelectItem,
    super.key,
  });

  final List<WatchlistItem> items;
  final void Function(WatchlistItem item) onRemoveItem;
  final void Function(WatchlistItem item) onSelectItem;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2 / 3,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        void remove() => onRemoveItem(item);
        return Semantics(
          key: ValueKey(item.ref.key),
          customSemanticsActions: {
            CustomSemanticsAction(label: l10n.watchlistsRemoveItemAction):
                remove,
          },
          child: PosterTitleTile(
            posterPath: item.posterPath,
            title: item.title,
            subtitle: switch (item.ref.type) {
              MediaType.movie => l10n.watchlistsMediaTypeMovie,
              MediaType.tv => l10n.watchlistsMediaTypeTv,
            },
            placeholderLabel: l10n.watchlistsNoPosterLabel,
            onTap: () => onSelectItem(item),
            onLongPress: remove,
          ),
        );
      },
    );
  }
}
