import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../auth/application/auth_providers.dart';

/// Öffnet einen Dialog zum Anlegen oder Umbenennen einer Watchlist und liefert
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
