import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/list_row_extent.dart';
import '../../../shared/widgets/poster_image.dart';
import '../domain/watchlist.dart';

/// Lazy gebaute Listenansicht der Einträge einer Watchlist mit Wischlöschen.
class WatchlistItemsList extends StatelessWidget {
  const WatchlistItemsList({
    required this.watchlistId,
    required this.items,
    required this.confirmRemove,
    required this.onRemove,
    required this.onSelectItem,
    super.key,
  });

  static const double itemExtent = 104;

  final String watchlistId;
  final List<WatchlistItem> items;
  final Future<bool> Function(WatchlistItem item) confirmRemove;
  final void Function(WatchlistItem item) onRemove;
  final void Function(WatchlistItem item) onSelectItem;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: items.length,
    itemExtent: listRowExtent(context, itemExtent),
    padding: const EdgeInsets.symmetric(vertical: 4),
    itemBuilder: (context, index) {
      final item = items[index];
      return _WatchlistItemRow(
        watchlistId: watchlistId,
        item: item,
        confirmRemove: () => confirmRemove(item),
        onRemove: () => onRemove(item),
        onTap: () => onSelectItem(item),
      );
    },
  );
}

class _WatchlistItemRow extends StatelessWidget {
  const _WatchlistItemRow({
    required this.watchlistId,
    required this.item,
    required this.confirmRemove,
    required this.onRemove,
    required this.onTap,
  });

  final String watchlistId;
  final WatchlistItem item;
  final Future<bool> Function() confirmRemove;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final typeLabel = switch (item.ref.type) {
      MediaType.movie => l10n.watchlistsMediaTypeMovie,
      MediaType.tv => l10n.watchlistsMediaTypeTv,
    };

    return Dismissible(
      key: ValueKey('${watchlistId}_${item.ref.key}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmRemove(),
      background: ColoredBox(
        color: colorScheme.errorContainer,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Semantics(
              label: l10n.watchlistsRemoveItemAction,
              child: Icon(
                Icons.delete_outline,
                color: colorScheme.onErrorContainer,
              ),
            ),
          ),
        ),
      ),
      onDismissed: (_) => onRemove(),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              PosterImage(
                posterPath: item.posterPath,
                size: ImageSize.w185,
                width: 56,
                height: 84,
                placeholderLabel: l10n.watchlistsNoPosterLabel,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      typeLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
