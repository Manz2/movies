import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../auth/application/auth_providers.dart';

Future<String?> showCreateWatchlistDialog(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (context) => CreateWatchlistDialog(
        onCancel: () => Navigator.pop(context),
        onSubmit: (name) => Navigator.pop(context, name),
      ),
    );

/// Öffnet einen Dialog zum Umbenennen einer Watchlist und liefert
/// den getrimmten Namen oder `null` bei Abbruch.
Future<String?> showWatchlistNameDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initialName = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _WatchlistNameDialog(
    title: title,
    confirmLabel: confirmLabel,
    initialName: initialName,
  ),
);

/// Öffnet einen Bestätigungsdialog zum Löschen einer Watchlist.
Future<bool> showDeleteWatchlistDialog(
  BuildContext context, {
  required String watchlistName,
}) {
  final l10n = AppLocalizations.of(context);
  return _showConfirmation(
    context,
    title: l10n.watchlistsDeleteConfirmTitle,
    message: l10n.watchlistsDeleteConfirmBody(watchlistName),
    confirmLabel: l10n.watchlistsDelete,
  );
}

/// Wahl im Listenmenü hinter den drei Punkten.
enum WatchlistListAction { rename, delete }

/// Menü zur ausgewählten Watchlist im selben Bottom-Sheet-Stil wie das
/// Eintragsmenü. Liefert `null` bei Abbruch.
Future<WatchlistListAction?> showWatchlistListMenu(
  BuildContext context, {
  required String? listName,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<WatchlistListAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (listName case final name?)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
            ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.watchlistsRenameAction),
            onTap: () =>
                Navigator.pop(sheetContext, WatchlistListAction.rename),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.watchlistsDeleteAction),
            onTap: () =>
                Navigator.pop(sheetContext, WatchlistListAction.delete),
          ),
        ],
      ),
    ),
  );
}

/// Wahl im Menü nach langem Drücken auf einen Eintrag.
enum WatchlistItemAction { moveToTop, remove }

/// Menü zu einem Eintrag der Watchlist: „Nach oben schieben“ (nur wenn der
/// Eintrag nicht schon oben steht) und „Entfernen“. Liefert `null` bei Abbruch.
Future<WatchlistItemAction?> showWatchlistItemMenu(
  BuildContext context, {
  required String itemTitle,
  required bool canMoveToTop,
}) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<WatchlistItemAction>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              itemTitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
          ),
          if (canMoveToTop)
            ListTile(
              leading: const Icon(Icons.vertical_align_top),
              title: Text(l10n.watchlistsMoveToTopAction),
              onTap: () =>
                  Navigator.pop(sheetContext, WatchlistItemAction.moveToTop),
            ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(l10n.watchlistsRemoveItemAction),
            onTap: () =>
                Navigator.pop(sheetContext, WatchlistItemAction.remove),
          ),
        ],
      ),
    ),
  );
}

Future<bool> showRemoveWatchlistItemDialog(
  BuildContext context, {
  required String itemTitle,
}) {
  final l10n = AppLocalizations.of(context);
  return _showConfirmation(
    context,
    title: l10n.watchlistsRemoveItemConfirmTitle,
    message: l10n.watchlistsRemoveItemConfirmMessage(itemTitle),
    confirmLabel: l10n.watchlistsRemoveItemAction,
  );
}

Future<bool> _showConfirmation(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => _AccountConfirmation(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
    ),
  );
  return confirmed ?? false;
}

class _AccountConfirmation extends ConsumerWidget {
  const _AccountConfirmation({
    required this.title,
    required this.message,
    required this.confirmLabel,
  });

  final String title;
  final String message;
  final String confirmLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(currentUidProvider, (_, _) {
      final route = ModalRoute.of(context);
      if (route == null || !route.isActive) return;
      final navigator = Navigator.of(context);
      if (route.isCurrent) {
        navigator.pop(false);
      } else {
        navigator.removeRoute(route, false);
      }
    });
    return ConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: AppLocalizations.of(context).watchlistsCancel,
    );
  }
}

class WatchlistDialog extends StatelessWidget {
  const WatchlistDialog({
    required this.title,
    required this.onClose,
    required this.body,
    required this.footer,
    super.key,
  });

  final String title;
  final VoidCallback onClose;
  final Widget body;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      constraints: const BoxConstraints(maxWidth: 366),
      backgroundColor: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 12, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    namesRoute: true,
                    child: Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                  tooltip: AppLocalizations.of(context).titleDialogClose,
                ),
              ],
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: body,
              ),
            ),
            const SizedBox(height: 6),
            footer,
          ],
        ),
      ),
    );
  }
}

class WatchlistTitlePreview extends StatelessWidget {
  const WatchlistTitlePreview({
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 19, color: colors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CreateWatchlistDialog extends StatefulWidget {
  const CreateWatchlistDialog({
    required this.onCancel,
    required this.onSubmit,
    this.titlePreview,
    super.key,
  });

  final VoidCallback onCancel;
  final ValueChanged<String> onSubmit;
  final WatchlistTitlePreview? titlePreview;

  @override
  State<CreateWatchlistDialog> createState() => _CreateWatchlistDialogState();
}

class _CreateWatchlistDialogState extends State<CreateWatchlistDialog> {
  var _name = '';

  void _submit() {
    if (_name.isNotEmpty) widget.onSubmit(_name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final preview = widget.titlePreview;
    return WatchlistDialog(
      title: l10n.watchlistsCreateTitle,
      onClose: widget.onCancel,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 8, bottom: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: l10n.watchlistsNameLabel,
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: l10n.watchlistsNameHint,
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => _name = value.trim()),
              onSubmitted: (_) => _submit(),
            ),
            if (preview != null) ...[const SizedBox(height: 12), preview],
          ],
        ),
      ),
      footer: OverflowBar(
        alignment: MainAxisAlignment.end,
        spacing: 6,
        overflowSpacing: 4,
        children: [
          TextButton(
            onPressed: widget.onCancel,
            child: Text(l10n.watchlistsCancel),
          ),
          FilledButton(
            onPressed: _name.isEmpty ? null : _submit,
            child: Text(
              preview == null
                  ? l10n.watchlistsCreate
                  : l10n.titleWatchlistCreateAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchlistNameDialog extends StatefulWidget {
  const _WatchlistNameDialog({
    required this.title,
    required this.confirmLabel,
    required this.initialName,
  });

  final String title;
  final String confirmLabel;
  final String initialName;

  @override
  State<_WatchlistNameDialog> createState() => _WatchlistNameDialogState();
}

class _WatchlistNameDialogState extends State<_WatchlistNameDialog> {
  late final TextEditingController _controller;
  var _showValidationError = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _showValidationError = true);
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l10n.watchlistsNameLabel,
          errorText: _showValidationError ? l10n.watchlistsNameRequired : null,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) {
          if (_showValidationError) {
            setState(() => _showValidationError = false);
          }
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.watchlistsCancel),
        ),
        FilledButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}
