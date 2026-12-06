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

  /// Button zum Wiederholen nach einem Ladefehler.
  ///
  /// In de, this message translates to:
  /// **'Erneut versuchen'**
  String get retry;

  /// No description provided for @noticeDismiss.
  ///
  /// In de, this message translates to:
  /// **'Hinweis schließen'**
  String get noticeDismiss;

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

  /// No description provided for @authLogin.
  ///
  /// In de, this message translates to:
  /// **'Einloggen'**
  String get authLogin;

  /// No description provided for @authRegisterPrompt.
  ///
  /// In de, this message translates to:
  /// **'Noch kein Konto? Registrieren'**
  String get authRegisterPrompt;

  /// No description provided for @authLoginPrompt.
  ///
  /// In de, this message translates to:
  /// **'Schon ein Konto? Einloggen'**
  String get authLoginPrompt;

  /// No description provided for @authImageLabel.
  ///
  /// In de, this message translates to:
  /// **'Movies'**
  String get authImageLabel;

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

  /// No description provided for @libraryTitle.
  ///
  /// In de, this message translates to:
  /// **'Bibliothek'**
  String get libraryTitle;

  /// No description provided for @backToLibrary.
  ///
  /// In de, this message translates to:
  /// **'Zur Bibliothek'**
  String get backToLibrary;

  /// Gesamtzahl der gespeicherten Titel in der Bibliothek.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{0 Titel} =1{1 Titel} other{{count} Titel}}'**
  String libraryTotalCount(int count);

  /// No description provided for @libraryOpenFilters.
  ///
  /// In de, this message translates to:
  /// **'Filter und Sortierung'**
  String get libraryOpenFilters;

  /// No description provided for @librarySearchHint.
  ///
  /// In de, this message translates to:
  /// **'In Bibliothek suchen'**
  String get librarySearchHint;

  /// No description provided for @libraryClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche leeren'**
  String get libraryClearSearch;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Deine Bibliothek ist noch leer'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Gespeicherte Filme und Serien erscheinen hier.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryNoMatchesTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Treffer'**
  String get libraryNoMatchesTitle;

  /// No description provided for @libraryNoMatchesBody.
  ///
  /// In de, this message translates to:
  /// **'Keine Titel passen zu deiner aktuellen Suche oder den Filtern.'**
  String get libraryNoMatchesBody;

  /// No description provided for @libraryResetFilters.
  ///
  /// In de, this message translates to:
  /// **'Filter zurücksetzen'**
  String get libraryResetFilters;

  /// No description provided for @libraryCatalogBannerTitle.
  ///
  /// In de, this message translates to:
  /// **'Nicht in deiner Bibliothek'**
  String get libraryCatalogBannerTitle;

  /// No description provided for @libraryCatalogBannerBody.
  ///
  /// In de, this message translates to:
  /// **'Du siehst jetzt Treffer aus dem Katalog.'**
  String get libraryCatalogBannerBody;

  /// No description provided for @libraryCatalogBack.
  ///
  /// In de, this message translates to:
  /// **'Zurück'**
  String get libraryCatalogBack;

  /// No description provided for @libraryLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Bibliothek konnte nicht geladen werden'**
  String get libraryLoadErrorTitle;

  /// No description provided for @libraryMediaTypeAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get libraryMediaTypeAll;

  /// No description provided for @libraryMediaTypeMovie.
  ///
  /// In de, this message translates to:
  /// **'Film'**
  String get libraryMediaTypeMovie;

  /// No description provided for @libraryMediaTypeTv.
  ///
  /// In de, this message translates to:
  /// **'Serie'**
  String get libraryMediaTypeTv;

  /// No description provided for @libraryMediaTypeMoviesPlural.
  ///
  /// In de, this message translates to:
  /// **'Filme'**
  String get libraryMediaTypeMoviesPlural;

  /// No description provided for @libraryMediaTypeTvPlural.
  ///
  /// In de, this message translates to:
  /// **'Serien'**
  String get libraryMediaTypeTvPlural;

  /// No description provided for @titleRuntimeMinutes.
  ///
  /// In de, this message translates to:
  /// **'{minutes}min'**
  String titleRuntimeMinutes(int minutes);

  /// No description provided for @titleRuntimeHours.
  ///
  /// In de, this message translates to:
  /// **'{hours}h'**
  String titleRuntimeHours(int hours);

  /// No description provided for @titleRuntimeHoursMinutes.
  ///
  /// In de, this message translates to:
  /// **'{hours}h {minutes}min'**
  String titleRuntimeHoursMinutes(int hours, int minutes);

  /// No description provided for @libraryFskBadge.
  ///
  /// In de, this message translates to:
  /// **'FSK {rating}'**
  String libraryFskBadge(String rating);

  /// No description provided for @libraryDeleteAction.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get libraryDeleteAction;

  /// No description provided for @libraryDeletedTileLabel.
  ///
  /// In de, this message translates to:
  /// **'Gelöscht'**
  String get libraryDeletedTileLabel;

  /// No description provided for @libraryDeleteConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel löschen?'**
  String get libraryDeleteConfirmTitle;

  /// No description provided for @libraryDeleteConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du „{title}“ wirklich löschen?'**
  String libraryDeleteConfirmMessage(String title);

  /// No description provided for @libraryDeleteCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get libraryDeleteCancel;

  /// No description provided for @libraryUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get libraryUndo;

  /// No description provided for @libraryNoPosterLabel.
  ///
  /// In de, this message translates to:
  /// **'Kein Poster verfügbar'**
  String get libraryNoPosterLabel;

  /// No description provided for @libraryFilterTitle.
  ///
  /// In de, this message translates to:
  /// **'Filter'**
  String get libraryFilterTitle;

  /// No description provided for @libraryFilterTabWithCount.
  ///
  /// In de, this message translates to:
  /// **'Filter ({count})'**
  String libraryFilterTabWithCount(int count);

  /// No description provided for @libraryFilterApply.
  ///
  /// In de, this message translates to:
  /// **'Anwenden'**
  String get libraryFilterApply;

  /// No description provided for @libraryFilterMediaType.
  ///
  /// In de, this message translates to:
  /// **'Typ'**
  String get libraryFilterMediaType;

  /// No description provided for @libraryFilterAll.
  ///
  /// In de, this message translates to:
  /// **'Alle'**
  String get libraryFilterAll;

  /// No description provided for @libraryFilterRuntimeAny.
  ///
  /// In de, this message translates to:
  /// **'Beliebig'**
  String get libraryFilterRuntimeAny;

  /// No description provided for @libraryFilterYearAny.
  ///
  /// In de, this message translates to:
  /// **'Jederzeit'**
  String get libraryFilterYearAny;

  /// No description provided for @libraryFilterReset.
  ///
  /// In de, this message translates to:
  /// **'Zurücksetzen'**
  String get libraryFilterReset;

  /// No description provided for @libraryFilterFsk.
  ///
  /// In de, this message translates to:
  /// **'Altersfreigabe'**
  String get libraryFilterFsk;

  /// No description provided for @libraryFilterRuntime.
  ///
  /// In de, this message translates to:
  /// **'Laufzeit'**
  String get libraryFilterRuntime;

  /// No description provided for @libraryFilterRuntimeShort.
  ///
  /// In de, this message translates to:
  /// **'bis 90 Min.'**
  String get libraryFilterRuntimeShort;

  /// No description provided for @libraryFilterRuntimeMedium.
  ///
  /// In de, this message translates to:
  /// **'90–120 Min.'**
  String get libraryFilterRuntimeMedium;

  /// No description provided for @libraryFilterRuntimeLong.
  ///
  /// In de, this message translates to:
  /// **'2–2,5 Std.'**
  String get libraryFilterRuntimeLong;

  /// No description provided for @libraryFilterRuntimeVeryLong.
  ///
  /// In de, this message translates to:
  /// **'über 2,5 Std.'**
  String get libraryFilterRuntimeVeryLong;

  /// No description provided for @libraryFilterPrivateRating.
  ///
  /// In de, this message translates to:
  /// **'Deine Bewertung'**
  String get libraryFilterPrivateRating;

  /// No description provided for @libraryFilterPrivateRatingFrom.
  ///
  /// In de, this message translates to:
  /// **'ab ★ {rating}'**
  String libraryFilterPrivateRatingFrom(String rating);

  /// No description provided for @libraryFilterPrivateRatingMax.
  ///
  /// In de, this message translates to:
  /// **'★ 5'**
  String get libraryFilterPrivateRatingMax;

  /// No description provided for @libraryFilterGenres.
  ///
  /// In de, this message translates to:
  /// **'Genres'**
  String get libraryFilterGenres;

  /// No description provided for @libraryFilterShowMoreGenres.
  ///
  /// In de, this message translates to:
  /// **'Mehr'**
  String get libraryFilterShowMoreGenres;

  /// No description provided for @libraryFilterShowFewerGenres.
  ///
  /// In de, this message translates to:
  /// **'Weniger'**
  String get libraryFilterShowFewerGenres;

  /// No description provided for @libraryFilterYear.
  ///
  /// In de, this message translates to:
  /// **'Erschienen'**
  String get libraryFilterYear;

  /// No description provided for @libraryFilterDecade.
  ///
  /// In de, this message translates to:
  /// **'{decade}er'**
  String libraryFilterDecade(String decade);

  /// No description provided for @libraryFilterBefore2000.
  ///
  /// In de, this message translates to:
  /// **'Vor 2000'**
  String get libraryFilterBefore2000;

  /// No description provided for @libraryFilterSort.
  ///
  /// In de, this message translates to:
  /// **'Sortierung'**
  String get libraryFilterSort;

  /// No description provided for @librarySortFlipHint.
  ///
  /// In de, this message translates to:
  /// **'Erneut antippen dreht die Richtung um.'**
  String get librarySortFlipHint;

  /// No description provided for @librarySortAscending.
  ///
  /// In de, this message translates to:
  /// **'Aufsteigend'**
  String get librarySortAscending;

  /// No description provided for @librarySortDescending.
  ///
  /// In de, this message translates to:
  /// **'Absteigend'**
  String get librarySortDescending;

  /// No description provided for @librarySortSaveDefault.
  ///
  /// In de, this message translates to:
  /// **'Als Standard speichern'**
  String get librarySortSaveDefault;

  /// No description provided for @librarySortSaved.
  ///
  /// In de, this message translates to:
  /// **'Gespeichert'**
  String get librarySortSaved;

  /// No description provided for @librarySortUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get librarySortUndo;

  /// No description provided for @librarySortIsDefault.
  ///
  /// In de, this message translates to:
  /// **'Das ist dein Standard'**
  String get librarySortIsDefault;

  /// No description provided for @librarySortDefaultLine.
  ///
  /// In de, this message translates to:
  /// **'Dein Standard: {sort} · {direction}'**
  String librarySortDefaultLine(String sort, String direction);

  /// No description provided for @ratingStarsValue.
  ///
  /// In de, this message translates to:
  /// **'{rating} von 5 Sternen'**
  String ratingStarsValue(String rating);

  /// No description provided for @sortOptionAdded.
  ///
  /// In de, this message translates to:
  /// **'Hinzugefügt'**
  String get sortOptionAdded;

  /// No description provided for @sortOptionTitle.
  ///
  /// In de, this message translates to:
  /// **'Alphabetisch'**
  String get sortOptionTitle;

  /// No description provided for @sortOptionRuntime.
  ///
  /// In de, this message translates to:
  /// **'Laufzeit'**
  String get sortOptionRuntime;

  /// No description provided for @sortOptionVoteAverage.
  ///
  /// In de, this message translates to:
  /// **'TMDB-Bewertung'**
  String get sortOptionVoteAverage;

  /// No description provided for @sortOptionPrivateRating.
  ///
  /// In de, this message translates to:
  /// **'Eigene Bewertung'**
  String get sortOptionPrivateRating;

  /// No description provided for @sortOptionYear.
  ///
  /// In de, this message translates to:
  /// **'Jahr'**
  String get sortOptionYear;

  /// No description provided for @genreAction.
  ///
  /// In de, this message translates to:
  /// **'Action'**
  String get genreAction;

  /// No description provided for @genreComedy.
  ///
  /// In de, this message translates to:
  /// **'Komödie'**
  String get genreComedy;

  /// No description provided for @genreDrama.
  ///
  /// In de, this message translates to:
  /// **'Drama'**
  String get genreDrama;

  /// No description provided for @genreThriller.
  ///
  /// In de, this message translates to:
  /// **'Thriller'**
  String get genreThriller;

  /// No description provided for @genreAdventure.
  ///
  /// In de, this message translates to:
  /// **'Abenteuer'**
  String get genreAdventure;

  /// No description provided for @genreAnimation.
  ///
  /// In de, this message translates to:
  /// **'Animation'**
  String get genreAnimation;

  /// No description provided for @genreCrime.
  ///
  /// In de, this message translates to:
  /// **'Krimi'**
  String get genreCrime;

  /// No description provided for @genreDocumentary.
  ///
  /// In de, this message translates to:
  /// **'Dokumentarfilm'**
  String get genreDocumentary;

  /// No description provided for @genreFamily.
  ///
  /// In de, this message translates to:
  /// **'Familie'**
  String get genreFamily;

  /// No description provided for @genreFantasy.
  ///
  /// In de, this message translates to:
  /// **'Fantasy'**
  String get genreFantasy;

  /// No description provided for @genreHistory.
  ///
  /// In de, this message translates to:
  /// **'Historie'**
  String get genreHistory;

  /// No description provided for @genreHorror.
  ///
  /// In de, this message translates to:
  /// **'Horror'**
  String get genreHorror;

  /// No description provided for @genreMusic.
  ///
  /// In de, this message translates to:
  /// **'Musik'**
  String get genreMusic;

  /// No description provided for @genreMystery.
  ///
  /// In de, this message translates to:
  /// **'Mystery'**
  String get genreMystery;

  /// No description provided for @genreRomance.
  ///
  /// In de, this message translates to:
  /// **'Liebesfilm'**
  String get genreRomance;

  /// No description provided for @genreScienceFiction.
  ///
  /// In de, this message translates to:
  /// **'Science Fiction'**
  String get genreScienceFiction;

  /// No description provided for @genreTvMovie.
  ///
  /// In de, this message translates to:
  /// **'TV-Film'**
  String get genreTvMovie;

  /// No description provided for @genreWar.
  ///
  /// In de, this message translates to:
  /// **'Kriegsfilm'**
  String get genreWar;

  /// No description provided for @genreWestern.
  ///
  /// In de, this message translates to:
  /// **'Western'**
  String get genreWestern;

  /// No description provided for @genreActionAndAdventure.
  ///
  /// In de, this message translates to:
  /// **'Action & Adventure'**
  String get genreActionAndAdventure;

  /// No description provided for @genreKids.
  ///
  /// In de, this message translates to:
  /// **'Kids'**
  String get genreKids;

  /// No description provided for @genreNews.
  ///
  /// In de, this message translates to:
  /// **'News'**
  String get genreNews;

  /// No description provided for @genreReality.
  ///
  /// In de, this message translates to:
  /// **'Reality'**
  String get genreReality;

  /// No description provided for @genreSciFiAndFantasy.
  ///
  /// In de, this message translates to:
  /// **'Sci-Fi & Fantasy'**
  String get genreSciFiAndFantasy;

  /// No description provided for @genreSoap.
  ///
  /// In de, this message translates to:
  /// **'Soap'**
  String get genreSoap;

  /// No description provided for @genreTalk.
  ///
  /// In de, this message translates to:
  /// **'Talk'**
  String get genreTalk;

  /// No description provided for @genreWarAndPolitics.
  ///
  /// In de, this message translates to:
  /// **'War & Politics'**
  String get genreWarAndPolitics;

  /// No description provided for @titleInvalidRouteTitle.
  ///
  /// In de, this message translates to:
  /// **'Titel nicht gefunden'**
  String get titleInvalidRouteTitle;

  /// No description provided for @titleInvalidRouteBody.
  ///
  /// In de, this message translates to:
  /// **'Der angeforderte Link ist ungültig.'**
  String get titleInvalidRouteBody;

  /// No description provided for @titleBackToLibrary.
  ///
  /// In de, this message translates to:
  /// **'Zur Bibliothek'**
  String get titleBackToLibrary;

  /// No description provided for @titleLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Details konnten nicht geladen werden'**
  String get titleLoadErrorTitle;

  /// No description provided for @titleAddToLibrary.
  ///
  /// In de, this message translates to:
  /// **'Zur Bibliothek hinzufügen'**
  String get titleAddToLibrary;

  /// No description provided for @titleInLibrary.
  ///
  /// In de, this message translates to:
  /// **'In der Bibliothek'**
  String get titleInLibrary;

  /// No description provided for @titleUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get titleUndo;

  /// No description provided for @titlePrivateRatingLabel.
  ///
  /// In de, this message translates to:
  /// **'Eigene Bewertung'**
  String get titlePrivateRatingLabel;

  /// No description provided for @titlePrivateRatingValue.
  ///
  /// In de, this message translates to:
  /// **'{rating} / 5'**
  String titlePrivateRatingValue(String rating);

  /// No description provided for @titleTmdbSource.
  ///
  /// In de, this message translates to:
  /// **'TMDB'**
  String get titleTmdbSource;

  /// No description provided for @titleTmdbRating.
  ///
  /// In de, this message translates to:
  /// **'TMDB {rating}'**
  String titleTmdbRating(String rating);

  /// No description provided for @titleSeasonCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Staffel} other{{count} Staffeln}}'**
  String titleSeasonCount(int count);

  /// No description provided for @titleWatchlistButton.
  ///
  /// In de, this message translates to:
  /// **'Watchlist'**
  String get titleWatchlistButton;

  /// No description provided for @titleWatchlistOnList.
  ///
  /// In de, this message translates to:
  /// **'Auf Watchlist'**
  String get titleWatchlistOnList;

  /// No description provided for @titleWatchlistItemAdded.
  ///
  /// In de, this message translates to:
  /// **'Hinzugefügt'**
  String get titleWatchlistItemAdded;

  /// No description provided for @titleWatchlistUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get titleWatchlistUndo;

  /// No description provided for @titleWatchlistAlreadyAdded.
  ///
  /// In de, this message translates to:
  /// **'Bereits hinzugefügt'**
  String get titleWatchlistAlreadyAdded;

  /// No description provided for @titleWatchlistDialogTitle.
  ///
  /// In de, this message translates to:
  /// **'Zur Watchlist hinzufügen'**
  String get titleWatchlistDialogTitle;

  /// No description provided for @titleWatchlistEmpty.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Watchlists vorhanden.'**
  String get titleWatchlistEmpty;

  /// No description provided for @titleWatchlistNewButton.
  ///
  /// In de, this message translates to:
  /// **'Neue Watchlist'**
  String get titleWatchlistNewButton;

  /// No description provided for @titleWatchlistCreateIncludesTitle.
  ///
  /// In de, this message translates to:
  /// **'Kommt direkt auf die neue Watchlist'**
  String get titleWatchlistCreateIncludesTitle;

  /// No description provided for @titleWatchlistCreateAction.
  ///
  /// In de, this message translates to:
  /// **'Anlegen und hinzufügen'**
  String get titleWatchlistCreateAction;

  /// No description provided for @titleDialogCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get titleDialogCancel;

  /// No description provided for @titleDialogClose.
  ///
  /// In de, this message translates to:
  /// **'Schließen'**
  String get titleDialogClose;

  /// No description provided for @titleAlertEnable.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigen'**
  String get titleAlertEnable;

  /// No description provided for @titleAlertDisable.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigung aktiv'**
  String get titleAlertDisable;

  /// No description provided for @titleAlertDenied.
  ///
  /// In de, this message translates to:
  /// **'Nicht erlaubt'**
  String get titleAlertDenied;

  /// No description provided for @titleAlertPermissionDenied.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen sind auf diesem Gerät nicht erlaubt.'**
  String get titleAlertPermissionDenied;

  /// No description provided for @titleOverviewEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Beschreibung verfügbar.'**
  String get titleOverviewEmpty;

  /// No description provided for @titleOverviewShowMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr anzeigen'**
  String get titleOverviewShowMore;

  /// No description provided for @titleOverviewShowLess.
  ///
  /// In de, this message translates to:
  /// **'Weniger anzeigen'**
  String get titleOverviewShowLess;

  /// No description provided for @titleTrailerRotateDevice.
  ///
  /// In de, this message translates to:
  /// **'Gerät drehen, um den Trailer im Vollbild abzuspielen.'**
  String get titleTrailerRotateDevice;

  /// No description provided for @titleTrailerOpenYoutube.
  ///
  /// In de, this message translates to:
  /// **'Trailer auf YouTube öffnen'**
  String get titleTrailerOpenYoutube;

  /// No description provided for @titleTrailerLoading.
  ///
  /// In de, this message translates to:
  /// **'Trailer wird geladen …'**
  String get titleTrailerLoading;

  /// No description provided for @titleTrailerReplay.
  ///
  /// In de, this message translates to:
  /// **'Trailer erneut abspielen'**
  String get titleTrailerReplay;

  /// No description provided for @titleTrailerUnmute.
  ///
  /// In de, this message translates to:
  /// **'Ton einschalten'**
  String get titleTrailerUnmute;

  /// No description provided for @titleTrailerPlaybackError.
  ///
  /// In de, this message translates to:
  /// **'Der Trailer konnte hier nicht gestartet werden.'**
  String get titleTrailerPlaybackError;

  /// No description provided for @titleTrailerTapToPlay.
  ///
  /// In de, this message translates to:
  /// **'Tippe auf Wiedergabe, um den Trailer zu starten.'**
  String get titleTrailerTapToPlay;

  /// No description provided for @titleDirectorLabel.
  ///
  /// In de, this message translates to:
  /// **'Regie'**
  String get titleDirectorLabel;

  /// No description provided for @titleCastHeading.
  ///
  /// In de, this message translates to:
  /// **'Besetzung'**
  String get titleCastHeading;

  /// No description provided for @titleCastShowAll.
  ///
  /// In de, this message translates to:
  /// **'Alle anzeigen'**
  String get titleCastShowAll;

  /// No description provided for @titleCastEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Besetzung vorhanden.'**
  String get titleCastEmpty;

  /// No description provided for @titleProvidersHeading.
  ///
  /// In de, this message translates to:
  /// **'Verfügbar bei'**
  String get titleProvidersHeading;

  /// No description provided for @titleProvidersFlatrate.
  ///
  /// In de, this message translates to:
  /// **'Abo'**
  String get titleProvidersFlatrate;

  /// No description provided for @titleProvidersRent.
  ///
  /// In de, this message translates to:
  /// **'Leihen'**
  String get titleProvidersRent;

  /// No description provided for @titleProvidersBuy.
  ///
  /// In de, this message translates to:
  /// **'Kaufen'**
  String get titleProvidersBuy;

  /// No description provided for @titleProvidersEmpty.
  ///
  /// In de, this message translates to:
  /// **'Aktuell keine Streaming-Anbieter in Deutschland gefunden.'**
  String get titleProvidersEmpty;

  /// No description provided for @titleProvidersAttribution.
  ///
  /// In de, this message translates to:
  /// **'Streaming-Daten: JustWatch'**
  String get titleProvidersAttribution;

  /// No description provided for @titleProvidersOpenLink.
  ///
  /// In de, this message translates to:
  /// **'Alle Angebote'**
  String get titleProvidersOpenLink;

  /// No description provided for @titleRecommendationsHeading.
  ///
  /// In de, this message translates to:
  /// **'Das könnte dir gefallen'**
  String get titleRecommendationsHeading;

  /// No description provided for @titleGalleryHeading.
  ///
  /// In de, this message translates to:
  /// **'Bilder'**
  String get titleGalleryHeading;

  /// No description provided for @galleryOpen.
  ///
  /// In de, this message translates to:
  /// **'Bild {index} von {count} öffnen'**
  String galleryOpen(int index, int count);

  /// No description provided for @galleryOpenAll.
  ///
  /// In de, this message translates to:
  /// **'Alle {count} Bilder ansehen'**
  String galleryOpenAll(int count);

  /// No description provided for @galleryMore.
  ///
  /// In de, this message translates to:
  /// **'+{count}'**
  String galleryMore(int count);

  /// No description provided for @galleryPosition.
  ///
  /// In de, this message translates to:
  /// **'{index} von {count}'**
  String galleryPosition(int index, int count);

  /// No description provided for @galleryImage.
  ///
  /// In de, this message translates to:
  /// **'Bild {index} von {count}'**
  String galleryImage(int index, int count);

  /// No description provided for @titleGalleryEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Bilder vorhanden.'**
  String get titleGalleryEmpty;

  /// No description provided for @titleExternalLinkError.
  ///
  /// In de, this message translates to:
  /// **'Link konnte nicht geöffnet werden.'**
  String get titleExternalLinkError;

  /// No description provided for @titleFskDescription0.
  ///
  /// In de, this message translates to:
  /// **'Völlig harmlos. Das Gefährlichste hier ist ein sprechendes Eichhörnchen mit sehr starken Meinungen. Auch für Opas geeignet, die nach zehn Minuten einschlafen.'**
  String get titleFskDescription0;

  /// No description provided for @titleFskDescription6.
  ///
  /// In de, this message translates to:
  /// **'Es wird spannend! Jemand verliert vielleicht seinen Luftballon. Keine Sorge: Spätestens beim Abspann haben sich alle wieder lieb.'**
  String get titleFskDescription6;

  /// No description provided for @titleFskDescription12.
  ///
  /// In de, this message translates to:
  /// **'Offiziell zu alt für Kinderfilme, offiziell zu jung für alles Spannende. Die Welt wird gerettet – aber bitte ohne Blutflecken und vor dem Abendessen.'**
  String get titleFskDescription12;

  /// No description provided for @titleFskDescription16.
  ///
  /// In de, this message translates to:
  /// **'Jetzt wird geflucht, geblutet und schlecht entschieden. Wer in den dunklen Keller geht, kommt nicht wieder hoch. Er geht trotzdem.'**
  String get titleFskDescription16;

  /// No description provided for @titleFskDescription18.
  ///
  /// In de, this message translates to:
  /// **'Die gute Nachricht: Am Ende sind alle Probleme gelöst. Die schlechte: weil niemand mehr da ist, der welche haben könnte. Bitte nicht beim Essen schauen – es sei denn, du wolltest ohnehin Vegetarier werden.'**
  String get titleFskDescription18;

  /// No description provided for @titleFskDescriptionUnknown.
  ///
  /// In de, this message translates to:
  /// **'Keine FSK-Information verfügbar.'**
  String get titleFskDescriptionUnknown;

  /// No description provided for @oscarWinsCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Oscar} other{{count} Oscars}}'**
  String oscarWinsCount(int count);

  /// No description provided for @watchlistsTitle.
  ///
  /// In de, this message translates to:
  /// **'Watchlists'**
  String get watchlistsTitle;

  /// No description provided for @watchlistsOpenAction.
  ///
  /// In de, this message translates to:
  /// **'Watchlists öffnen'**
  String get watchlistsOpenAction;

  /// Anzahl der Titel in der aktiven Watchlist.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{0 Titel} =1{1 Titel} other{{count} Titel}}'**
  String watchlistsItemCount(int count);

  /// No description provided for @watchlistsCreateAction.
  ///
  /// In de, this message translates to:
  /// **'Neue Watchlist'**
  String get watchlistsCreateAction;

  /// No description provided for @watchlistsCreateTitle.
  ///
  /// In de, this message translates to:
  /// **'Neue Watchlist anlegen'**
  String get watchlistsCreateTitle;

  /// No description provided for @watchlistsRenameAction.
  ///
  /// In de, this message translates to:
  /// **'Watchlist umbenennen'**
  String get watchlistsRenameAction;

  /// No description provided for @watchlistsRenameTitle.
  ///
  /// In de, this message translates to:
  /// **'Watchlist umbenennen'**
  String get watchlistsRenameTitle;

  /// No description provided for @watchlistsDeleteAction.
  ///
  /// In de, this message translates to:
  /// **'Watchlist löschen'**
  String get watchlistsDeleteAction;

  /// No description provided for @watchlistsDeleteConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Watchlist löschen?'**
  String get watchlistsDeleteConfirmTitle;

  /// No description provided for @watchlistsDeleteConfirmBody.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du „{name}“ wirklich löschen? Alle enthaltenen Einträge werden entfernt.'**
  String watchlistsDeleteConfirmBody(String name);

  /// No description provided for @watchlistsNameLabel.
  ///
  /// In de, this message translates to:
  /// **'Name der Watchlist'**
  String get watchlistsNameLabel;

  /// No description provided for @watchlistsNameHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Filmabend'**
  String get watchlistsNameHint;

  /// No description provided for @watchlistsNameRequired.
  ///
  /// In de, this message translates to:
  /// **'Bitte gib einen Namen ein.'**
  String get watchlistsNameRequired;

  /// No description provided for @watchlistsCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get watchlistsCancel;

  /// No description provided for @watchlistsSave.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get watchlistsSave;

  /// No description provided for @watchlistsCreate.
  ///
  /// In de, this message translates to:
  /// **'Anlegen'**
  String get watchlistsCreate;

  /// No description provided for @watchlistsDelete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get watchlistsDelete;

  /// No description provided for @watchlistsEmptyNoListsTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Watchlist angelegt'**
  String get watchlistsEmptyNoListsTitle;

  /// No description provided for @watchlistsEmptyNoListsBody.
  ///
  /// In de, this message translates to:
  /// **'Lege eine Watchlist an, um Filme und Serien für später zu merken.'**
  String get watchlistsEmptyNoListsBody;

  /// No description provided for @watchlistsEmptyListTitle.
  ///
  /// In de, this message translates to:
  /// **'Diese Watchlist ist leer'**
  String get watchlistsEmptyListTitle;

  /// No description provided for @watchlistsEmptyListBody.
  ///
  /// In de, this message translates to:
  /// **'Füge Filme oder Serien über die Detailseite hinzu.'**
  String get watchlistsEmptyListBody;

  /// No description provided for @watchlistsLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Watchlists konnten nicht geladen werden'**
  String get watchlistsLoadErrorTitle;

  /// No description provided for @watchlistsItemsLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Einträge konnten nicht geladen werden'**
  String get watchlistsItemsLoadErrorTitle;

  /// No description provided for @watchlistsRemoveItemAction.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get watchlistsRemoveItemAction;

  /// No description provided for @watchlistsRemoveItemConfirmTitle.
  ///
  /// In de, this message translates to:
  /// **'Eintrag entfernen?'**
  String get watchlistsRemoveItemConfirmTitle;

  /// No description provided for @watchlistsRemoveItemConfirmMessage.
  ///
  /// In de, this message translates to:
  /// **'Möchtest du „{title}“ wirklich von der Watchlist entfernen?'**
  String watchlistsRemoveItemConfirmMessage(String title);

  /// No description provided for @watchlistsDeletedMessage.
  ///
  /// In de, this message translates to:
  /// **'„{name}“ wurde gelöscht'**
  String watchlistsDeletedMessage(String name);

  /// No description provided for @watchlistsUndo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get watchlistsUndo;

  /// No description provided for @watchlistsRemovedTileLabel.
  ///
  /// In de, this message translates to:
  /// **'Entfernt'**
  String get watchlistsRemovedTileLabel;

  /// No description provided for @watchlistsNoPosterLabel.
  ///
  /// In de, this message translates to:
  /// **'Kein Poster verfügbar'**
  String get watchlistsNoPosterLabel;

  /// No description provided for @watchlistsMediaTypeMovie.
  ///
  /// In de, this message translates to:
  /// **'Film'**
  String get watchlistsMediaTypeMovie;

  /// No description provided for @watchlistsMediaTypeTv.
  ///
  /// In de, this message translates to:
  /// **'Serie'**
  String get watchlistsMediaTypeTv;

  /// No description provided for @discoverTitle.
  ///
  /// In de, this message translates to:
  /// **'Entdecken'**
  String get discoverTitle;

  /// No description provided for @discoverOpenTooltip.
  ///
  /// In de, this message translates to:
  /// **'Filme, Serien und Personen suchen'**
  String get discoverOpenTooltip;

  /// No description provided for @discoverSearchHint.
  ///
  /// In de, this message translates to:
  /// **'Filme, Serien oder Personen suchen'**
  String get discoverSearchHint;

  /// No description provided for @discoverClearSearch.
  ///
  /// In de, this message translates to:
  /// **'Suche leeren'**
  String get discoverClearSearch;

  /// No description provided for @discoverPopularMovies.
  ///
  /// In de, this message translates to:
  /// **'Beliebte Filme'**
  String get discoverPopularMovies;

  /// No description provided for @discoverPopularTv.
  ///
  /// In de, this message translates to:
  /// **'Beliebte Serien'**
  String get discoverPopularTv;

  /// No description provided for @discoverFeaturedLabel.
  ///
  /// In de, this message translates to:
  /// **'Gerade beliebt'**
  String get discoverFeaturedLabel;

  /// No description provided for @discoverResultCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{0 Treffer} =1{1 Treffer} other{{count} Treffer}}'**
  String discoverResultCount(int count);

  /// No description provided for @discoverMediaTypeMovie.
  ///
  /// In de, this message translates to:
  /// **'Film'**
  String get discoverMediaTypeMovie;

  /// No description provided for @discoverMediaTypeTv.
  ///
  /// In de, this message translates to:
  /// **'Serie'**
  String get discoverMediaTypeTv;

  /// No description provided for @discoverMediaTypePerson.
  ///
  /// In de, this message translates to:
  /// **'Person'**
  String get discoverMediaTypePerson;

  /// No description provided for @libraryMembershipLabel.
  ///
  /// In de, this message translates to:
  /// **'In Bibliothek'**
  String get libraryMembershipLabel;

  /// No description provided for @discoverNoResultsTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Treffer'**
  String get discoverNoResultsTitle;

  /// No description provided for @discoverNoResultsBody.
  ///
  /// In de, this message translates to:
  /// **'Für „{query}“ wurden keine Filme, Serien oder Personen gefunden.'**
  String discoverNoResultsBody(String query);

  /// No description provided for @discoverPopularEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine beliebten Titel'**
  String get discoverPopularEmptyTitle;

  /// No description provided for @discoverPopularEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Derzeit sind keine beliebten Titel verfügbar.'**
  String get discoverPopularEmptyBody;

  /// No description provided for @discoverLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Inhalte konnten nicht geladen werden'**
  String get discoverLoadErrorTitle;

  /// No description provided for @discoverNoImageLabel.
  ///
  /// In de, this message translates to:
  /// **'Kein Bild verfügbar'**
  String get discoverNoImageLabel;

  /// No description provided for @aiSearchBarLabel.
  ///
  /// In de, this message translates to:
  /// **'KI-Suche'**
  String get aiSearchBarLabel;

  /// No description provided for @aiSearchIntroTitle.
  ///
  /// In de, this message translates to:
  /// **'Die Suche versteht dich jetzt'**
  String get aiSearchIntroTitle;

  /// No description provided for @aiSearchIntroBody.
  ///
  /// In de, this message translates to:
  /// **'Beschreib einfach, was du sehen willst. Tippfehler sind kein Problem.'**
  String get aiSearchIntroBody;

  /// No description provided for @aiSearchIntroExampleLabel.
  ///
  /// In de, this message translates to:
  /// **'Probier es aus'**
  String get aiSearchIntroExampleLabel;

  /// No description provided for @aiSearchIntroExample.
  ///
  /// In de, this message translates to:
  /// **'Weihnachtsfilm mit Tom Hanks'**
  String get aiSearchIntroExample;

  /// No description provided for @aiSearchIntroDismiss.
  ///
  /// In de, this message translates to:
  /// **'Verstanden'**
  String get aiSearchIntroDismiss;

  /// No description provided for @aiSearchHintTitle.
  ///
  /// In de, this message translates to:
  /// **'Das klingt nach einer Beschreibung'**
  String get aiSearchHintTitle;

  /// No description provided for @aiSearchHintBody.
  ///
  /// In de, this message translates to:
  /// **'Die KI sucht passende Filme, Serien und Personen.'**
  String get aiSearchHintBody;

  /// No description provided for @aiSearchTitleOnly.
  ///
  /// In de, this message translates to:
  /// **'Nur nach Titel suchen'**
  String get aiSearchTitleOnly;

  /// No description provided for @aiSearchLoading.
  ///
  /// In de, this message translates to:
  /// **'KI sucht passende Treffer …'**
  String get aiSearchLoading;

  /// No description provided for @aiSearchResultsHeading.
  ///
  /// In de, this message translates to:
  /// **'Vorschläge der KI'**
  String get aiSearchResultsHeading;

  /// No description provided for @aiSearchInterpretationLabel.
  ///
  /// In de, this message translates to:
  /// **'Verstanden als'**
  String get aiSearchInterpretationLabel;

  /// No description provided for @aiSearchEmptyTitle.
  ///
  /// In de, this message translates to:
  /// **'Keine Vorschläge'**
  String get aiSearchEmptyTitle;

  /// No description provided for @aiSearchEmptyBody.
  ///
  /// In de, this message translates to:
  /// **'Auch die KI hat zu „{query}“ keinen passenden Treffer gefunden.'**
  String aiSearchEmptyBody(String query);

  /// No description provided for @aiSearchErrorQuota.
  ///
  /// In de, this message translates to:
  /// **'Das Tageslimit der KI-Suche ist erreicht. Die Titelsuche funktioniert weiter.'**
  String get aiSearchErrorQuota;

  /// No description provided for @aiSearchErrorUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Die KI-Suche ist gerade nicht erreichbar.'**
  String get aiSearchErrorUnavailable;

  /// No description provided for @personTitle.
  ///
  /// In de, this message translates to:
  /// **'Person'**
  String get personTitle;

  /// No description provided for @personInvalidIdTitle.
  ///
  /// In de, this message translates to:
  /// **'Person nicht gefunden'**
  String get personInvalidIdTitle;

  /// No description provided for @personInvalidIdBody.
  ///
  /// In de, this message translates to:
  /// **'Die angegebene Personen-ID ist ungültig.'**
  String get personInvalidIdBody;

  /// No description provided for @personLoadErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Person konnte nicht geladen werden'**
  String get personLoadErrorTitle;

  /// No description provided for @personShowMore.
  ///
  /// In de, this message translates to:
  /// **'Mehr anzeigen'**
  String get personShowMore;

  /// No description provided for @personShowLess.
  ///
  /// In de, this message translates to:
  /// **'Weniger anzeigen'**
  String get personShowLess;

  /// No description provided for @personBornDate.
  ///
  /// In de, this message translates to:
  /// **'Geboren am {date} ({age} Jahre)'**
  String personBornDate(String date, int age);

  /// No description provided for @personBornDateOnly.
  ///
  /// In de, this message translates to:
  /// **'Geboren am {date}'**
  String personBornDateOnly(String date);

  /// No description provided for @personDiedDate.
  ///
  /// In de, this message translates to:
  /// **'Verstorben am {date} ({age} Jahre)'**
  String personDiedDate(String date, int age);

  /// No description provided for @personDiedDateOnly.
  ///
  /// In de, this message translates to:
  /// **'Verstorben am {date}'**
  String personDiedDateOnly(String date);

  /// No description provided for @personGalleryHeading.
  ///
  /// In de, this message translates to:
  /// **'Fotos'**
  String get personGalleryHeading;

  /// No description provided for @personGalleryEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Fotos vorhanden.'**
  String get personGalleryEmpty;

  /// No description provided for @personFilmographyTitle.
  ///
  /// In de, this message translates to:
  /// **'Filmografie'**
  String get personFilmographyTitle;

  /// No description provided for @personFilmographyEmpty.
  ///
  /// In de, this message translates to:
  /// **'Keine Einträge in der Filmografie.'**
  String get personFilmographyEmpty;

  /// No description provided for @personRoleDirector.
  ///
  /// In de, this message translates to:
  /// **'Regie'**
  String get personRoleDirector;

  /// No description provided for @personDepartmentActing.
  ///
  /// In de, this message translates to:
  /// **'Schauspiel'**
  String get personDepartmentActing;

  /// No description provided for @personAge.
  ///
  /// In de, this message translates to:
  /// **'{age} Jahre'**
  String personAge(int age);

  /// No description provided for @personFilterMovies.
  ///
  /// In de, this message translates to:
  /// **'Filme'**
  String get personFilterMovies;

  /// No description provided for @personFilterTv.
  ///
  /// In de, this message translates to:
  /// **'Serien'**
  String get personFilterTv;

  /// No description provided for @personNoPhotoLabel.
  ///
  /// In de, this message translates to:
  /// **'Kein Profilbild verfügbar'**
  String get personNoPhotoLabel;

  /// No description provided for @pushChannelName.
  ///
  /// In de, this message translates to:
  /// **'Verfügbarkeit'**
  String get pushChannelName;

  /// No description provided for @settingsOpenAction.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen öffnen'**
  String get settingsOpenAction;

  /// No description provided for @settingsTitle.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settingsTitle;

  /// No description provided for @settingsDeviceSection.
  ///
  /// In de, this message translates to:
  /// **'Dieses Gerät'**
  String get settingsDeviceSection;

  /// No description provided for @settingsTheme.
  ///
  /// In de, this message translates to:
  /// **'Design'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In de, this message translates to:
  /// **'Automatisch'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeSystemHint.
  ///
  /// In de, this message translates to:
  /// **'Folgt dem System: Matinee oder Spätvorstellung'**
  String get settingsThemeSystemHint;

  /// No description provided for @settingsThemeMatinee.
  ///
  /// In de, this message translates to:
  /// **'Matinee'**
  String get settingsThemeMatinee;

  /// No description provided for @settingsThemeMatineeHint.
  ///
  /// In de, this message translates to:
  /// **'Hell, Petrol und Koralle'**
  String get settingsThemeMatineeHint;

  /// No description provided for @settingsThemeLateShow.
  ///
  /// In de, this message translates to:
  /// **'Spätvorstellung'**
  String get settingsThemeLateShow;

  /// No description provided for @settingsThemeLateShowHint.
  ///
  /// In de, this message translates to:
  /// **'Dunkel, Petrol und Koralle'**
  String get settingsThemeLateShowHint;

  /// No description provided for @settingsThemeVelvet.
  ///
  /// In de, this message translates to:
  /// **'Samtsaal'**
  String get settingsThemeVelvet;

  /// No description provided for @settingsThemeVelvetHint.
  ///
  /// In de, this message translates to:
  /// **'Dunkel, Pflaumenrot und Messing'**
  String get settingsThemeVelvetHint;

  /// No description provided for @settingsThemeCredits.
  ///
  /// In de, this message translates to:
  /// **'Abspann'**
  String get settingsThemeCredits;

  /// No description provided for @settingsThemeCreditsHint.
  ///
  /// In de, this message translates to:
  /// **'Dunkel, Schwarz und Weiß'**
  String get settingsThemeCreditsHint;

  /// No description provided for @settingsFontSize.
  ///
  /// In de, this message translates to:
  /// **'Schriftgröße'**
  String get settingsFontSize;

  /// No description provided for @settingsDefaultSort.
  ///
  /// In de, this message translates to:
  /// **'Standardsortierung'**
  String get settingsDefaultSort;

  /// No description provided for @settingsSortAscending.
  ///
  /// In de, this message translates to:
  /// **'Aufsteigend sortieren'**
  String get settingsSortAscending;

  /// No description provided for @settingsAccountSection.
  ///
  /// In de, this message translates to:
  /// **'Konto'**
  String get settingsAccountSection;

  /// No description provided for @settingsSignOut.
  ///
  /// In de, this message translates to:
  /// **'Abmelden'**
  String get settingsSignOut;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In de, this message translates to:
  /// **'Konto löschen'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsUnsyncedTitle.
  ///
  /// In de, this message translates to:
  /// **'Noch nicht synchronisiert'**
  String get settingsUnsyncedTitle;

  /// No description provided for @settingsUnsyncedBody.
  ///
  /// In de, this message translates to:
  /// **'Der Server hat nicht alle Änderungen bestätigt. Wenn du trotzdem abmeldest, gehen sie verloren und dieses Gerät kann weiterhin Benachrichtigungen erhalten.'**
  String get settingsUnsyncedBody;

  /// No description provided for @settingsSignOutAnyway.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem abmelden'**
  String get settingsSignOutAnyway;

  /// No description provided for @settingsDeleteTitle.
  ///
  /// In de, this message translates to:
  /// **'Konto endgültig löschen?'**
  String get settingsDeleteTitle;

  /// No description provided for @settingsDeleteBody.
  ///
  /// In de, this message translates to:
  /// **'Bibliothek, Watchlists, Bewertungen und Benachrichtigungen werden gelöscht. Das kann nicht rückgängig gemacht werden.'**
  String get settingsDeleteBody;

  /// No description provided for @settingsPasswordLabel.
  ///
  /// In de, this message translates to:
  /// **'Passwort zur Bestätigung'**
  String get settingsPasswordLabel;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In de, this message translates to:
  /// **'Endgültig löschen'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsCancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get settingsCancel;

  /// No description provided for @settingsErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt'**
  String get settingsErrorTitle;

  /// No description provided for @settingsOk.
  ///
  /// In de, this message translates to:
  /// **'OK'**
  String get settingsOk;

  /// No description provided for @settingsWrongPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist falsch.'**
  String get settingsWrongPassword;

  /// No description provided for @settingsTooManyRequests.
  ///
  /// In de, this message translates to:
  /// **'Zu viele Versuche. Bitte warte kurz.'**
  String get settingsTooManyRequests;

  /// No description provided for @settingsNetworkError.
  ///
  /// In de, this message translates to:
  /// **'Keine Verbindung. Bitte versuche es erneut.'**
  String get settingsNetworkError;

  /// No description provided for @settingsGenericError.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt. Bitte versuche es erneut.'**
  String get settingsGenericError;

  /// No description provided for @settingsAlertsSection.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen'**
  String get settingsAlertsSection;

  /// No description provided for @settingsDeleteAlerts.
  ///
  /// In de, this message translates to:
  /// **'Alle Benachrichtigungen löschen'**
  String get settingsDeleteAlerts;

  /// No description provided for @settingsAlertCount.
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{1 Titel vorgemerkt} other{{count} Titel vorgemerkt}}'**
  String settingsAlertCount(int count);

  /// No description provided for @settingsNoAlerts.
  ///
  /// In de, this message translates to:
  /// **'Keine Benachrichtigungen aktiv'**
  String get settingsNoAlerts;

  /// No description provided for @settingsAlertsUnavailable.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen konnten nicht geladen werden'**
  String get settingsAlertsUnavailable;

  /// No description provided for @settingsDeleteAlertsTitle.
  ///
  /// In de, this message translates to:
  /// **'Alle Benachrichtigungen löschen?'**
  String get settingsDeleteAlertsTitle;

  /// No description provided for @settingsDeleteAlertsBody.
  ///
  /// In de, this message translates to:
  /// **'Du wirst für keinen vorgemerkten Titel mehr benachrichtigt, auch nicht auf deinen anderen Geräten.'**
  String get settingsDeleteAlertsBody;

  /// No description provided for @settingsDeleteAlertsConfirm.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get settingsDeleteAlertsConfirm;

  /// No description provided for @settingsAboutSection.
  ///
  /// In de, this message translates to:
  /// **'Über'**
  String get settingsAboutSection;

  /// No description provided for @aboutTmdbLogoLabel.
  ///
  /// In de, this message translates to:
  /// **'TMDB-Logo'**
  String get aboutTmdbLogoLabel;

  /// No description provided for @aboutTmdbNotice.
  ///
  /// In de, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get aboutTmdbNotice;

  /// No description provided for @aboutJustWatch.
  ///
  /// In de, this message translates to:
  /// **'Streaming-Daten: JustWatch'**
  String get aboutJustWatch;

  /// No description provided for @aboutOscarData.
  ///
  /// In de, this message translates to:
  /// **'Oscar-Daten von David V. Lu (oscar_data), verwendet unter der BSD 2-Clause License.'**
  String get aboutOscarData;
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
