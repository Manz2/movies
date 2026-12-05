import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/auth_actions.dart';
import 'auth_error_message.dart';
import 'auth_scaffold.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({
    required this.onRegister,
    required this.onResetPassword,
    super.key,
  });

  final VoidCallback onRegister;
  final VoidCallback onResetPassword;

  @override
  Widget build(BuildContext context) => _AuthFormScreen(
    kind: AuthFormKind.login,
    onRegister: onRegister,
    onResetPassword: onResetPassword,
  );
}

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const _AuthFormScreen(kind: AuthFormKind.registration);
}

class PasswordResetScreen extends StatelessWidget {
  const PasswordResetScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const _AuthFormScreen(kind: AuthFormKind.passwordReset);
}

class _AuthFormScreen extends ConsumerStatefulWidget {
  const _AuthFormScreen({
    required this.kind,
    this.onRegister,
    this.onResetPassword,
  });

  final AuthFormKind kind;
  final VoidCallback? onRegister;
  final VoidCallback? onResetPassword;

  @override
  ConsumerState<_AuthFormScreen> createState() => _AuthFormScreenState();
}

class _AuthFormScreenState extends ConsumerState<_AuthFormScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = authFormActionsProvider(widget.kind);
    if (ref.read(provider).isLoading || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(provider.notifier)
        .submit(email: _email.text.trim(), password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final action = ref.watch(authFormActionsProvider(widget.kind));
    final sessionBusy = ref.watch(authSessionSubmissionProvider);
    final isReset = widget.kind == AuthFormKind.passwordReset;
    final isRegistration = widget.kind == AuthFormKind.registration;
    final isBusy = action.isLoading || (!isReset && sessionBusy);
    final (title, submitLabel) = switch (widget.kind) {
      AuthFormKind.login => (l10n.authLoginTitle, l10n.authLogin),
      AuthFormKind.registration => (l10n.authRegisterTitle, l10n.authRegister),
      AuthFormKind.passwordReset => (l10n.authResetTitle, l10n.authReset),
    };
    final message = switch (action) {
      AsyncError(:final error) => authErrorMessage(l10n, error),
      AsyncData(value: true) when isReset => l10n.authResetSent,
      _ => null,
    };

    return AuthScaffold(
      title: title,
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                enabled: !isBusy,
                decoration: InputDecoration(labelText: l10n.authEmail),
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                textInputAction: isReset
                    ? TextInputAction.done
                    : TextInputAction.next,
                onFieldSubmitted: isReset ? (_) => _submit() : null,
                validator: (value) => value == null || value.trim().isEmpty
                    ? l10n.authEmailRequired
                    : null,
              ),
              if (!isReset) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  enabled: !isBusy,
                  decoration: InputDecoration(labelText: l10n.authPassword),
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  autofillHints: [
                    isRegistration
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) => value == null || value.isEmpty
                      ? l10n.authPasswordRequired
                      : null,
                ),
              ],
              if (message != null)
                AuthFeedback(message: message, isError: action.hasError),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: isBusy ? null : _submit,
                child: Text(submitLabel),
              ),
              if (isBusy) LinearProgressIndicator(semanticsLabel: l10n.loading),
              if (widget.onResetPassword case final onResetPassword?)
                TextButton(
                  onPressed: isBusy ? null : onResetPassword,
                  child: Text(l10n.authResetTitle),
                ),
              if (widget.onRegister case final onRegister?)
                TextButton(
                  onPressed: isBusy ? null : onRegister,
                  child: Text(l10n.authRegisterTitle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
