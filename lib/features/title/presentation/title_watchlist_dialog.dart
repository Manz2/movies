import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/countdown_line.dart';
import '../../auth/application/auth_providers.dart';
import '../../watchlists/application/watchlist_providers.dart';
import '../../watchlists/domain/watchlist.dart';
import '../../watchlists/presentation/watchlist_dialogs.dart';
import '../application/title_actions.dart';
import 'title_labels.dart';

/// Öffnet den Dialog zum Zuordnen eines Titels zu bestehenden Watchlists sowie
/// zum direkten Anlegen einer neuen Watchlist.
Future<void> showTitleWatchlistDialog(
  BuildContext context, {
  required MediaRef media,
  required String title,
  int? year,
  String? posterPath,
}) => showDialog<void>(
  context: context,
  builder: (_) => TitleWatchlistDialog(
    media: media,
    title: title,
    year: year,
    posterPath: posterPath,
  ),
);

class TitleWatchlistDialog extends ConsumerStatefulWidget {
  const TitleWatchlistDialog({
    required this.media,
    required this.title,
    this.year,
    this.posterPath,
    super.key,
  });

  final MediaRef media;
  final String title;
  final int? year;
  final String? posterPath;

  @override
  ConsumerState<TitleWatchlistDialog> createState() =>
      _TitleWatchlistDialogState();
}

class _TitleWatchlistDialogState extends ConsumerState<TitleWatchlistDialog> {
  /// Zeit, in der „Rückgängig“ gilt, bevor der Dialog sich schließt.
  static const _undoDuration = Duration(milliseconds: 2500);

  String? _createForUid;

  /// Watchlist, zu der der Titel eben hinzugefügt wurde. Ihre Kachel zeigt
  /// „Hinzugefügt“ samt „Rückgängig“, danach schließt der Dialog.
  String? _pendingId;

  void _cancelCreate() => setState(() => _createForUid = null);

  void _createAndAdd(String name) {
    final uid = _createForUid;
    if (uid == null || ref.read(currentUidProvider) != uid) return;
    _createForUid = null;
    ref
        .read(titleActionsProvider.notifier)
        .createWatchlistAndAddTitle(
          name,
          media: widget.media,
          title: widget.title,
          posterPath: widget.posterPath,
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final watchlistsAsync = ref.watch(watchlistsProvider);
    final uid = ref.watch(currentUidProvider);
    ref.listen(currentUidProvider, (_, next) {
      if (_createForUid != null && _createForUid != next) _cancelCreate();
    });
    final icon = widget.media.type == MediaType.movie
        ? Icons.movie_outlined
        : Icons.tv_outlined;
    if (_createForUid != null) {
      return PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _cancelCreate();
        },
        child: CreateWatchlistDialog(
          onCancel: _cancelCreate,
          onSubmit: _createAndAdd,
          titlePreview: WatchlistTitlePreview(
            title: widget.title,
            subtitle: l10n.titleWatchlistCreateIncludesTitle,
            icon: icon,
          ),
        ),
      );
    }

    final subtitle = [
      titleMediaTypeLabel(l10n, widget.media.type),
      if (widget.year case final year?) '$year',
    ].join(' · ');
    final status = switch (watchlistsAsync) {
      AsyncLoading() => Center(
        heightFactor: 2,
        child: Semantics(
          label: l10n.loading,
          child: const CircularProgressIndicator(),
        ),
      ),
      AsyncError(:final error) => Text(titleErrorMessage(l10n, error)),
      AsyncData(:final value) when value.isEmpty => Text(
        l10n.titleWatchlistEmpty,
      ),
      _ => null,
    };
    final watchlists = watchlistsAsync.value ?? const <Watchlist>[];

    return WatchlistDialog(
      title: l10n.titleWatchlistDialogTitle,
      onClose: () => Navigator.pop(context),
      body: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 330),
        child: CustomScrollView(
          primary: false,
          shrinkWrap: true,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 12),
                child: WatchlistTitlePreview(
                  title: widget.title,
                  subtitle: subtitle,
                  icon: icon,
                ),
              ),
            ),
            if (status != null)
              SliverToBoxAdapter(child: status)
            else
              SliverList.builder(
                itemCount: watchlists.length,
                itemBuilder: (_, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: _WatchlistTile(
                    watchlist: watchlists[index],
                    media: widget.media,
                    title: widget.title,
                    posterPath: widget.posterPath,
                    pending: _pendingId == watchlists[index].id,
                    blocked:
                        _pendingId != null &&
                        _pendingId != watchlists[index].id,
                    undoDuration: _undoDuration,
                    onAdded: () =>
                        setState(() => _pendingId = watchlists[index].id),
                    onUndone: () => setState(() => _pendingId = null),
                    onElapsed: () {
                      if (mounted) Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
      footer: Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: uid == null
              ? null
              : () => setState(() => _createForUid = uid),
          icon: const Icon(Icons.add),
          label: Text(l10n.titleWatchlistNewButton),
        ),
      ),
    );
  }
}

class _WatchlistTile extends ConsumerWidget {
  const _WatchlistTile({
    required this.watchlist,
    required this.media,
    required this.title,
    required this.pending,
    required this.blocked,
    required this.undoDuration,
    required this.onAdded,
    required this.onUndone,
    required this.onElapsed,
    this.posterPath,
  });

  final Watchlist watchlist;
  final MediaRef media;
  final String title;
  final String? posterPath;

  /// Der Titel wurde eben hinzugefügt; „Rückgängig“ gilt noch.
  final bool pending;

  /// Eine andere Liste wartet auf ihr „Rückgängig“.
  final bool blocked;
  final Duration undoDuration;
  final VoidCallback onAdded;
  final VoidCallback onUndone;
  final VoidCallback onElapsed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    final itemsAsync = ref.watch(watchlistItemsProvider(watchlist.id));
    final items = itemsAsync.value;
    final containsTitle =
        items != null && items.any((item) => item.ref == media);

    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    if (pending) {
      return Semantics(
        container: true,
        liveRegion: true,
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          color: colors.secondaryContainer,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 10,
                  end: 4,
                ),
                visualDensity: VisualDensity.compact,
                minTileHeight: 48,
                leading: Icon(
                  Icons.check,
                  size: 20,
                  color: colors.onSecondaryContainer,
                ),
                title: Text(watchlist.name),
                subtitle: Text(
                  l10n.titleWatchlistItemAdded,
                  style: TextStyle(color: colors.onSecondaryContainer),
                ),
                trailing: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onSecondaryContainer,
                  ),
                  onPressed: () {
                    if (ref.read(currentUidProvider) != uid) return;
                    ref
                        .read(titleActionsProvider.notifier)
                        .removeFromWatchlist(watchlist.id, media);
                    onUndone();
                  },
                  child: Text(l10n.titleWatchlistUndo),
                ),
              ),
              CountdownLine(
                duration: undoDuration,
                onElapsed: onElapsed,
                color: colors.onSecondaryContainer,
              ),
            ],
          ),
        ),
      );
    }

    // Keep the row's paint inside the scroll viewport, including ink effects.
    return Material(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      color: containsTitle
          ? colors.secondaryContainer
          : colors.surfaceContainerHighest,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 10),
        visualDensity: VisualDensity.compact,
        minTileHeight: 48,
        leading: Icon(
          Icons.video_library_outlined,
          size: 20,
          color: containsTitle ? colors.onSecondaryContainer : colors.primary,
        ),
        title: Text(watchlist.name),
        subtitle: containsTitle
            ? Text(
                l10n.titleWatchlistAlreadyAdded,
                style: TextStyle(color: colors.onSecondaryContainer),
              )
            : items == null
            ? null
            : Text(l10n.watchlistsItemCount(items.length)),
        trailing: containsTitle
            ? Icon(Icons.check, size: 18, color: colors.onSecondaryContainer)
            : uid != null && itemsAsync.hasValue
            ? Icon(Icons.add, size: 18, color: colors.onSurfaceVariant)
            : null,
        // Ein Tipp schaltet um: Hinzufügen und Entfernen im selben Dialog.
        onTap: uid == null || !itemsAsync.hasValue || blocked
            ? null
            : containsTitle
            ? () {
                if (ref.read(currentUidProvider) != uid) return;
                ref
                    .read(titleActionsProvider.notifier)
                    .removeFromWatchlist(watchlist.id, media);
              }
            : () {
                if (ref.read(currentUidProvider) != uid) return;
                ref
                    .read(titleActionsProvider.notifier)
                    .addToWatchlist(
                      watchlist.id,
                      media: media,
                      title: title,
                      posterPath: posterPath,
                    );
                onAdded();
              },
      ),
    );
  }
}
