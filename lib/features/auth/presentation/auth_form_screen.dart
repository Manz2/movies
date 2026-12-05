import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/auth_actions.dart';
import 'auth_error_message.dart';
import 'auth_scaffold.dart';

/// Anmeldung und Registrierung auf einer Seite; der Link unter dem Knopf
/// schaltet um, die Eingaben bleiben stehen.
class LoginScreen extends StatelessWidget {
  const LoginScreen({required this.onResetPassword, super.key});

  static const image = 'assets/images/login.png';

  final VoidCallback onResetPassword;

  @override
  Widget build(BuildContext context) =>
      _AuthForm(onResetPassword: onResetPassword);
}

class PasswordResetScreen extends StatelessWidget {
  const PasswordResetScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AuthForm();
}

/// Mit [onResetPassword] die Anmeldeseite, sonst das Zurücksetzen.
class _AuthForm extends ConsumerStatefulWidget {
  const _AuthForm({this.onResetPassword});

  final VoidCallback? onResetPassword;

  @override
  ConsumerState<_AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<_AuthForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _registering = false;

  AuthFormKind get _kind => switch (widget.onResetPassword) {
    null => AuthFormKind.passwordReset,
    _ when _registering => AuthFormKind.registration,
    _ => AuthFormKind.login,
  };

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggleMode() => setState(() => _registering = !_registering);

  Future<void> _submit() async {
    final provider = authFormActionsProvider(_kind);
    if (ref.read(provider).isLoading || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await ref
        .read(provider.notifier)
        .submit(email: _email.text.trim(), password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = _kind;
    final action = ref.watch(authFormActionsProvider(kind));
    final sessionBusy = ref.watch(authSessionSubmissionProvider);
    final isReset = kind == AuthFormKind.passwordReset;
    final isRegistration = kind == AuthFormKind.registration;
    final isBusy = action.isLoading || (!isReset && sessionBusy);
    final submitLabel = switch (kind) {
      AuthFormKind.login => l10n.authLogin,
      AuthFormKind.registration => l10n.authRegister,
      AuthFormKind.passwordReset => l10n.authReset,
    };
    final message = switch (action) {
      AsyncError(:final error) => authErrorMessage(l10n, error),
      AsyncData(value: true) when isReset => l10n.authResetSent,
      _ => null,
    };

    return AuthScaffold(
      title: isReset ? l10n.authResetTitle : null,
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!isReset) ...[
                const _LoginImage(),
                const SizedBox(height: 32),
              ],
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
              if (widget.onResetPassword case final onResetPassword?) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: isBusy ? null : _toggleMode,
                  child: Text(
                    isRegistration
                        ? l10n.authLoginPrompt
                        : l10n.authRegisterPrompt,
                    textAlign: TextAlign.center,
                  ),
                ),
                if (!isRegistration)
                  TextButton(
                    onPressed: isBusy ? null : onResetPassword,
                    child: Text(
                      l10n.authResetTitle,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginImage extends StatelessWidget {
  const _LoginImage();

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    // Feste Fläche, damit das Formular beim Laden nicht springt.
    child: AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) => Image.asset(
          LoginScreen.image,
          fit: BoxFit.cover,
          semanticLabel: AppLocalizations.of(context).authImageLabel,
          cacheWidth:
              (constraints.maxWidth * MediaQuery.devicePixelRatioOf(context))
                  .round(),
        ),
      ),
    ),
  );
}
