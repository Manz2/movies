import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../application/auth_actions.dart';
import '../application/auth_providers.dart';
import '../application/email_verification.dart';
import 'auth_error_message.dart';
import 'auth_scaffold.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(currentUidProvider);
    if (uid == null) return const SizedBox.shrink();
    return _VerifyEmailForm(
      key: ValueKey(uid),
      uid: uid,
      onContinue: onContinue,
    );
  }
}

class _VerifyEmailForm extends ConsumerStatefulWidget {
  const _VerifyEmailForm({
    required this.uid,
    required this.onContinue,
    super.key,
  });

  final String uid;
  final VoidCallback onContinue;

  @override
  ConsumerState<_VerifyEmailForm> createState() => _VerifyEmailFormState();
}

class _VerifyEmailFormState extends ConsumerState<_VerifyEmailForm> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && ref.read(currentUidProvider) == widget.uid) {
        unawaited(
          ref
              .read(verificationHistoryProvider.notifier)
              .recordPrompt(widget.uid),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final required = ref.watch(
      verificationHistoryProvider.select(
        (history) => history.registered.contains(widget.uid),
      ),
    );
    final initialFailure = ref.watch(
      registrationProvider.select(
        (registration) =>
            registration.uid == widget.uid ? registration.emailFailure : null,
      ),
    );
    final provider = verificationActionsProvider(widget.uid);
    final action = ref.watch(provider);
    final (message, isError) = switch (action) {
      AsyncError(:final error) => (authErrorMessage(l10n, error), true),
      AsyncData(value: VerificationFeedback.sent) => (
        l10n.authVerificationSent,
        false,
      ),
      AsyncData(value: VerificationFeedback.stillUnverified) => (
        l10n.authStillUnverified,
        false,
      ),
      AsyncData() when initialFailure != null => (
        authErrorMessage(l10n, initialFailure),
        true,
      ),
      _ => (null, false),
    };

    return AuthScaffold(
      title: l10n.authVerifyTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(required ? l10n.authVerifyRequired : l10n.authVerifyOptional),
          if (message != null) AuthFeedback(message: message, isError: isError),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: action.isLoading
                ? null
                : () => ref.read(provider.notifier).reload(),
            child: Text(l10n.authVerifyConfirmed),
          ),
          OutlinedButton(
            onPressed: action.isLoading
                ? null
                : () => ref.read(provider.notifier).resend(),
            child: Text(l10n.authVerifyResend),
          ),
          if (!required)
            TextButton(
              onPressed: action.isLoading ? null : widget.onContinue,
              child: Text(l10n.authVerifyLater),
            ),
          TextButton(
            onPressed: action.isLoading
                ? null
                : () => ref.read(provider.notifier).signOut(),
            child: Text(l10n.authSignOut),
          ),
          if (action.isLoading)
            LinearProgressIndicator(semanticsLabel: l10n.loading),
        ],
      ),
    );
  }
}
