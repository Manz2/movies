import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';

/// Nutzertext zu einem Fehler beim Laden einer Person.
String personErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      TmdbFailure() => l10n.errorTmdb,
      NotFoundFailure() => l10n.errorNotFound,
      PermissionFailure() => l10n.errorPermission,
      AuthFailure() => l10n.errorAuth,
      _ => l10n.errorUnexpected,
    };
