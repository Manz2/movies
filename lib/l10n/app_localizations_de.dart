// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'movies';

  @override
  String get loading => 'Lädt …';

  @override
  String get placeholderHomeTitle => 'Neue App im Aufbau';

  @override
  String get placeholderHomeBody =>
      'Bibliothek, Suche und Watchlists werden gerade neu gebaut.';

  @override
  String get errorNetwork => 'Keine Verbindung. Bitte später erneut versuchen.';

  @override
  String get errorTmdb => 'Die Filmdaten konnten nicht geladen werden.';

  @override
  String get errorNotFound => 'Nicht gefunden.';

  @override
  String get errorPermission => 'Keine Berechtigung. Bitte erneut anmelden.';

  @override
  String get errorAuth =>
      'Die Aktion ist fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get errorUnexpected => 'Etwas ist schiefgelaufen.';

  @override
  String get authLoginTitle => 'Anmeldung';

  @override
  String get authLogin => 'Anmelden';

  @override
  String get authRegisterTitle => 'Konto erstellen';

  @override
  String get authRegister => 'Registrieren';

  @override
  String get authResetTitle => 'Passwort vergessen?';

  @override
  String get authReset => 'Link zum Zurücksetzen anfordern';

  @override
  String get authEmail => 'E-Mail-Adresse';

  @override
  String get authEmailRequired => 'Gib deine E-Mail-Adresse ein.';

  @override
  String get authPassword => 'Passwort';

  @override
  String get authPasswordRequired => 'Gib dein Passwort ein.';

  @override
  String get authResetSent =>
      'Wenn zu dieser E-Mail-Adresse ein Konto existiert, erhältst du einen Link zum Zurücksetzen deines Passworts.';

  @override
  String get authVerifyTitle => 'E-Mail bestätigen';

  @override
  String get authVerifyRequired =>
      'Öffne den Link in der Bestätigungsmail, um dein Konto zu nutzen.';

  @override
  String get authVerifyOptional =>
      'Bestätige deine E-Mail-Adresse über den Link in der Bestätigungsmail. Wenn du noch keine Mail erhalten hast, kannst du sie anfordern.';

  @override
  String get authVerifyConfirmed => 'Ich habe bestätigt';

  @override
  String get authVerifyResend => 'Bestätigungsmail erneut senden';

  @override
  String get authVerifyLater => 'Später bestätigen';

  @override
  String get authVerificationSent =>
      'Wir haben dir eine neue Bestätigungsmail geschickt.';

  @override
  String get authStillUnverified =>
      'Deine E-Mail-Adresse ist noch unbestätigt. Öffne den Link in der Bestätigungsmail und versuche es erneut.';

  @override
  String get authSignOut => 'Abmelden';

  @override
  String get authErrorCredentials => 'E-Mail-Adresse oder Passwort ist falsch.';

  @override
  String get authErrorInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein.';

  @override
  String get authErrorEmailInUse =>
      'Für diese E-Mail-Adresse gibt es bereits ein Konto.';

  @override
  String get authErrorWeakPassword =>
      'Das Passwort ist zu schwach. Wähle ein stärkeres Passwort.';

  @override
  String get authErrorTooManyRequests =>
      'Zu viele Versuche. Bitte warte etwas, bevor du es erneut versuchst.';

  @override
  String get authErrorUserDisabled => 'Dieses Konto wurde deaktiviert.';

  @override
  String get authErrorSession =>
      'Deine Sitzung ist abgelaufen. Melde dich erneut an.';

  @override
  String get authErrorOperationNotAllowed =>
      'Diese Aktion ist derzeit nicht verfügbar.';
}
