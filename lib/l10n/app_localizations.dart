import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('de')];

  /// Name der App, z. B. im App-Switcher.
  ///
  /// In de, this message translates to:
  /// **'movies'**
  String get appTitle;

  /// Hinweis, während Daten geladen werden.
  ///
  /// In de, this message translates to:
  /// **'Lädt …'**
  String get loading;

  /// Überschrift des Platzhalter-Startscreens bis Phase 3.
  ///
  /// In de, this message translates to:
  /// **'Neue App im Aufbau'**
  String get placeholderHomeTitle;

  /// Text des Platzhalter-Startscreens bis Phase 3.
  ///
  /// In de, this message translates to:
  /// **'Bibliothek, Suche und Watchlists werden gerade neu gebaut.'**
  String get placeholderHomeBody;

  /// Meldung bei NetworkFailure.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Bitte später erneut versuchen.'**
  String get errorNetwork;

  /// Meldung bei TmdbFailure.
  ///
  /// In de, this message translates to:
  /// **'Die Filmdaten konnten nicht geladen werden.'**
  String get errorTmdb;

  /// Meldung bei NotFoundFailure.
  ///
  /// In de, this message translates to:
  /// **'Nicht gefunden.'**
  String get errorNotFound;

  /// Meldung bei PermissionFailure.
  ///
  /// In de, this message translates to:
  /// **'Keine Berechtigung. Bitte erneut anmelden.'**
  String get errorPermission;

  /// Allgemeine Meldung für unbekannte Auth-Fehler.
  ///
  /// In de, this message translates to:
  /// **'Die Aktion ist fehlgeschlagen. Bitte versuche es erneut.'**
  String get errorAuth;

  /// Meldung bei UnexpectedFailure.
  ///
  /// In de, this message translates to:
  /// **'Etwas ist schiefgelaufen.'**
  String get errorUnexpected;

  /// No description provided for @authLoginTitle.
  ///
  /// In de, this message translates to:
  /// **'Anmeldung'**
  String get authLoginTitle;

  /// No description provided for @authLogin.
  ///
  /// In de, this message translates to:
  /// **'Anmelden'**
  String get authLogin;

  /// No description provided for @authRegisterTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto erstellen'**
  String get authRegisterTitle;

  /// No description provided for @authRegister.
  ///
  /// In de, this message translates to:
  /// **'Registrieren'**
  String get authRegister;

  /// No description provided for @authResetTitle.
  ///
  /// In de, this message translates to:
  /// **'Passwort vergessen?'**
  String get authResetTitle;

  /// No description provided for @authReset.
  ///
  /// In de, this message translates to:
  /// **'Link zum Zurücksetzen anfordern'**
  String get authReset;

  /// No description provided for @authEmail.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse'**
  String get authEmail;

  /// No description provided for @authEmailRequired.
  ///
  /// In de, this message translates to:
  /// **'Gib deine E-Mail-Adresse ein.'**
  String get authEmailRequired;

  /// No description provided for @authPassword.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get authPassword;

  /// No description provided for @authPasswordRequired.
  ///
  /// In de, this message translates to:
  /// **'Gib dein Passwort ein.'**
  String get authPasswordRequired;

  /// No description provided for @authResetSent.
  ///
  /// In de, this message translates to:
  /// **'Wenn zu dieser E-Mail-Adresse ein Konto existiert, erhältst du einen Link zum Zurücksetzen deines Passworts.'**
  String get authResetSent;

  /// No description provided for @authVerifyTitle.
  ///
  /// In de, this message translates to:
  /// **'E-Mail bestätigen'**
  String get authVerifyTitle;

  /// No description provided for @authVerifyRequired.
  ///
  /// In de, this message translates to:
  /// **'Öffne den Link in der Bestätigungsmail, um dein Konto zu nutzen.'**
  String get authVerifyRequired;

  /// No description provided for @authVerifyOptional.
  ///
  /// In de, this message translates to:
  /// **'Bestätige deine E-Mail-Adresse über den Link in der Bestätigungsmail. Wenn du noch keine Mail erhalten hast, kannst du sie anfordern.'**
  String get authVerifyOptional;

  /// No description provided for @authVerifyConfirmed.
  ///
  /// In de, this message translates to:
  /// **'Ich habe bestätigt'**
  String get authVerifyConfirmed;

  /// No description provided for @authVerifyResend.
  ///
  /// In de, this message translates to:
  /// **'Bestätigungsmail erneut senden'**
  String get authVerifyResend;

  /// No description provided for @authVerifyLater.
  ///
  /// In de, this message translates to:
  /// **'Später bestätigen'**
  String get authVerifyLater;

  /// No description provided for @authVerificationSent.
  ///
  /// In de, this message translates to:
  /// **'Wir haben dir eine neue Bestätigungsmail geschickt.'**
  String get authVerificationSent;

  /// No description provided for @authStillUnverified.
  ///
  /// In de, this message translates to:
  /// **'Deine E-Mail-Adresse ist noch unbestätigt. Öffne den Link in der Bestätigungsmail und versuche es erneut.'**
  String get authStillUnverified;

  /// No description provided for @authSignOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get authSignOut;

  /// No description provided for @authErrorCredentials.
  ///
  /// In de, this message translates to:
  /// **'E-Mail-Adresse oder Passwort ist falsch.'**
  String get authErrorCredentials;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In de, this message translates to:
  /// **'Gib eine gültige E-Mail-Adresse ein.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In de, this message translates to:
  /// **'Für diese E-Mail-Adresse gibt es bereits ein Konto.'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist zu schwach. Wähle ein stärkeres Passwort.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Bitte warte etwas, bevor du es erneut versuchst.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In de, this message translates to:
  /// **'Dieses Konto wurde deaktiviert.'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorSession.
  ///
  /// In de, this message translates to:
  /// **'Deine Sitzung ist abgelaufen. Melde dich erneut an.'**
  String get authErrorSession;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In de, this message translates to:
  /// **'Diese Aktion ist derzeit nicht verfügbar.'**
  String get authErrorOperationNotAllowed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
