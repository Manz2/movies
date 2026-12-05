import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';

String authErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      AuthFailure(:final code) => switch (code) {
        'invalid-credential' ||
        'invalid-login-credentials' ||
        'wrong-password' ||
        'user-not-found' ||
        'invalid-email-credential' => l10n.authErrorCredentials,
        'invalid-email' => l10n.authErrorInvalidEmail,
        'email-already-in-use' ||
        'credential-already-in-use' => l10n.authErrorEmailInUse,
        'weak-password' ||
        'password-does-not-meet-requirements' => l10n.authErrorWeakPassword,
        'too-many-requests' ||
        'quota-exceeded' => l10n.authErrorTooManyRequests,
        'network-request-failed' => l10n.errorNetwork,
        'user-disabled' => l10n.authErrorUserDisabled,
        'requires-recent-login' ||
        'user-token-expired' ||
        'invalid-user-token' ||
        'user-mismatch' => l10n.authErrorSession,
        'operation-not-allowed' => l10n.authErrorOperationNotAllowed,
        _ => l10n.errorAuth,
      },
      _ => l10n.errorUnexpected,
    };
