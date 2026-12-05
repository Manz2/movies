import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../watchlists/application/watchlist_providers.dart';
import '../../watchlists/domain/watchlist.dart';
import '../application/title_actions.dart';
import 'title_labels.dart';

/// Öffnet den Dialog zum Zuordnen eines Titels zu bestehenden Watchlists sowie
/// zum direkten Anlegen einer neuen Watchlist.
Future<void> showTitleWatchlistDialog(
  BuildContext context, {
  required MediaRef media,
  required String title,
  String? posterPath,
}) => showDialog<void>(
  context: context,
  builder: (_) => TitleWatchlistDialog(
    media: media,
    title: title,
    posterPath: posterPath,
  ),
);

class TitleWatchlistDialog extends ConsumerWidget {
  const TitleWatchlistDialog({
    required this.media,
    required this.title,
    this.posterPath,
    super.key,
  });

  final MediaRef media;
  final String title;
  final String? posterPath;

  Future<void> _openCreateWatchlistDialog(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _CreateWatchlistNameDialog(),
    );
    if (name == null || name.trim().isEmpty) return;
    await ref
        .read(titleActionsProvider.notifier)
        .createWatchlistAndAddTitle(
          name,
          media: media,
          title: title,
          posterPath: posterPath,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final watchlistsAsync = ref.watch(watchlistsProvider);
    final isCreating = ref.watch(
      titleActionsProvider.select((state) => state.isCreatingWatchlist),
    );

    return AlertDialog(
      title: Text(l10n.titleWatchlistDialogTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: switch (watchlistsAsync) {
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
          AsyncData(:final value) => ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: value.length,
              itemBuilder: (_, index) => _WatchlistCheckboxTile(
                watchlist: value[index],
                media: media,
                title: title,
                posterPath: posterPath,
              ),
            ),
          ),
        },
      ),
      actions: [
        TextButton.icon(
          onPressed: isCreating
              ? null
              : () => unawaited(_openCreateWatchlistDialog(context, ref)),
          icon: const Icon(Icons.add),
          label: Text(l10n.titleWatchlistNewButton),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.titleDialogClose),
        ),
      ],
    );
  }
}

class _WatchlistCheckboxTile extends ConsumerWidget {
  const _WatchlistCheckboxTile({
    required this.watchlist,
    required this.media,
    required this.title,
    this.posterPath,
  });

  final Watchlist watchlist;
  final MediaRef media;
  final String title;
  final String? posterPath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemsAsync = ref.watch(watchlistItemsProvider(watchlist.id));
    final items = itemsAsync.value;
    final containsTitle =
        items != null && items.any((item) => item.ref == media);

    return CheckboxListTile(
      value: containsTitle,
      title: Text(watchlist.name),
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: itemsAsync.isLoading
          ? null
          : (checked) {
              final actions = ref.read(titleActionsProvider.notifier);
              if (checked == true) {
                actions.addToWatchlist(
                  watchlist.id,
                  media: media,
                  title: title,
                  posterPath: posterPath,
                );
              } else {
                actions.removeFromWatchlist(watchlist.id, media);
              }
            },
    );
  }
}

class _CreateWatchlistNameDialog extends StatefulWidget {
  const _CreateWatchlistNameDialog();

  @override
  State<_CreateWatchlistNameDialog> createState() =>
      _CreateWatchlistNameDialogState();
}

class _CreateWatchlistNameDialogState
    extends State<_CreateWatchlistNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) return;
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.titleWatchlistCreateTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.titleWatchlistNameLabel,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.titleDialogCancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.titleWatchlistCreateAction),
        ),
      ],
    );
  }
}
