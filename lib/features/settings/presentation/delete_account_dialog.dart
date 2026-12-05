import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Fragt das Passwort für die Re-Authentifizierung ab; `null` bei Abbruch.
Future<String?> showDeleteAccountDialog(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_password.text.isEmpty) return;
    Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.settingsDeleteTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Text(l10n.settingsDeleteBody),
          TextField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(labelText: l10n.settingsPasswordLabel),
            onSubmitted: (_) => _confirm(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.settingsCancel),
        ),
        ValueListenableBuilder(
          valueListenable: _password,
          builder: (context, value, _) => FilledButton(
            onPressed: value.text.isEmpty ? null : _confirm,
            child: Text(l10n.settingsDeleteConfirm),
          ),
        ),
      ],
    );
  }
}
