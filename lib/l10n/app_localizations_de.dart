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
  String get retry => 'Erneut versuchen';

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

  @override
  String get libraryTitle => 'Bibliothek';

  @override
  String libraryTotalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel',
      one: '1 Titel',
      zero: '0 Titel',
    );
    return '$_temp0';
  }

  @override
  String get librarySwitchToCoverView => 'Cover-Ansicht';

  @override
  String get librarySwitchToListView => 'Listenansicht';

  @override
  String get libraryOpenFilters => 'Filter und Sortierung';

  @override
  String get librarySearchHint => 'In Bibliothek suchen';

  @override
  String get libraryClearSearch => 'Suche leeren';

  @override
  String get libraryEmptyTitle => 'Deine Bibliothek ist noch leer';

  @override
  String get libraryEmptyBody =>
      'Gespeicherte Filme und Serien erscheinen hier.';

  @override
  String get libraryNoMatchesTitle => 'Keine Treffer';

  @override
  String get libraryNoMatchesBody =>
      'Keine Titel passen zu deiner aktuellen Suche oder den Filtern.';

  @override
  String get libraryResetFilters => 'Filter zurücksetzen';

  @override
  String get libraryLoadErrorTitle => 'Bibliothek konnte nicht geladen werden';

  @override
  String get libraryMediaTypeAll => 'Alle';

  @override
  String get libraryMediaTypeMovie => 'Film';

  @override
  String get libraryMediaTypeTv => 'Serie';

  @override
  String get libraryMediaTypeMoviesPlural => 'Filme';

  @override
  String get libraryMediaTypeTvPlural => 'Serien';

  @override
  String libraryRuntimeMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String libraryFskBadge(String rating) {
    return 'FSK $rating';
  }

  @override
  String get libraryDeleteAction => 'Löschen';

  @override
  String libraryDeletedMessage(String title) {
    return '„$title“ wurde gelöscht.';
  }

  @override
  String get libraryUndo => 'Rückgängig';

  @override
  String get libraryNoPosterLabel => 'Kein Poster verfügbar';

  @override
  String get libraryFilterTitle => 'Filter & Sortierung';

  @override
  String get libraryFilterApply => 'Anwenden';

  @override
  String get libraryFilterReset => 'Zurücksetzen';

  @override
  String get libraryFilterMediaType => 'Typ';

  @override
  String get libraryFilterFsk => 'FSK';

  @override
  String get libraryFilterRuntime => 'Laufzeit';

  @override
  String get libraryFilterRuntimeAny => 'Beliebig';

  @override
  String libraryFilterRuntimeRange(int min, int max) {
    return '$min–$max Min.';
  }

  @override
  String libraryFilterRuntimeFrom(int min) {
    return 'Ab $min Min.';
  }

  @override
  String libraryFilterRuntimeTo(int max) {
    return 'Bis $max Min.';
  }

  @override
  String get libraryFilterPrivateRating => 'Mindestbewertung';

  @override
  String get libraryFilterPrivateRatingAny => 'Alle Bewertungen';

  @override
  String libraryFilterPrivateRatingFrom(String rating) {
    return 'Ab $rating ★';
  }

  @override
  String get libraryFilterGenres => 'Genres';

  @override
  String get libraryFilterShowMoreGenres => 'Mehr anzeigen';

  @override
  String get libraryFilterShowFewerGenres => 'Weniger anzeigen';

  @override
  String get libraryFilterYear => 'Erscheinungsjahr';

  @override
  String get libraryFilterYearFrom => 'Von';

  @override
  String get libraryFilterYearTo => 'Bis';

  @override
  String get libraryFilterSort => 'Sortierung';

  @override
  String get librarySortAscending => 'Aufsteigend';

  @override
  String get librarySortDescending => 'Absteigend';

  @override
  String get librarySortSaveDefault => 'Sortierung als Standard speichern';

  @override
  String get librarySortDefaultSaved => 'Standard-Sortierung gespeichert.';

  @override
  String get librarySortDefaultLoading => 'Einstellungen werden geladen …';

  @override
  String get librarySortDefaultUnavailable =>
      'Einstellungen konnten nicht geladen werden. Standard-Sortierung kann derzeit nicht gespeichert werden.';

  @override
  String get sortOptionAdded => 'Hinzugefügt';

  @override
  String get sortOptionTitle => 'Alphabetisch';

  @override
  String get sortOptionRuntime => 'Laufzeit';

  @override
  String get sortOptionVoteAverage => 'TMDB-Bewertung';

  @override
  String get sortOptionPrivateRating => 'Eigene Bewertung';

  @override
  String get sortOptionYear => 'Jahr';

  @override
  String get genreAction => 'Action';

  @override
  String get genreComedy => 'Komödie';

  @override
  String get genreDrama => 'Drama';

  @override
  String get genreThriller => 'Thriller';

  @override
  String get genreAdventure => 'Abenteuer';

  @override
  String get genreAnimation => 'Animation';

  @override
  String get genreCrime => 'Krimi';

  @override
  String get genreDocumentary => 'Dokumentarfilm';

  @override
  String get genreFamily => 'Familie';

  @override
  String get genreFantasy => 'Fantasy';

  @override
  String get genreHistory => 'Historie';

  @override
  String get genreHorror => 'Horror';

  @override
  String get genreMusic => 'Musik';

  @override
  String get genreMystery => 'Mystery';

  @override
  String get genreRomance => 'Liebesfilm';

  @override
  String get genreScienceFiction => 'Science Fiction';

  @override
  String get genreTvMovie => 'TV-Film';

  @override
  String get genreWar => 'Kriegsfilm';

  @override
  String get genreWestern => 'Western';

  @override
  String get genreActionAndAdventure => 'Action & Adventure';

  @override
  String get genreKids => 'Kids';

  @override
  String get genreNews => 'News';

  @override
  String get genreReality => 'Reality';

  @override
  String get genreSciFiAndFantasy => 'Sci-Fi & Fantasy';

  @override
  String get genreSoap => 'Soap';

  @override
  String get genreTalk => 'Talk';

  @override
  String get genreWarAndPolitics => 'War & Politics';

  @override
  String get discoverTitle => 'Entdecken';

  @override
  String get discoverOpenTooltip => 'Filme, Serien und Personen suchen';

  @override
  String get discoverSearchHint => 'Filme, Serien oder Personen suchen';

  @override
  String get discoverClearSearch => 'Suche leeren';

  @override
  String get discoverPopularHeading => 'Beliebt';

  @override
  String get discoverPopularMovies => 'Filme';

  @override
  String get discoverPopularTv => 'Serien';

  @override
  String get discoverMediaTypeMovie => 'Film';

  @override
  String get discoverMediaTypeTv => 'Serie';

  @override
  String get discoverMediaTypePerson => 'Person';

  @override
  String get discoverInLibrary => 'In Bibliothek';

  @override
  String get discoverNoResultsTitle => 'Keine Treffer';

  @override
  String discoverNoResultsBody(String query) {
    return 'Für „$query“ wurden keine Filme, Serien oder Personen gefunden.';
  }

  @override
  String get discoverPopularEmptyTitle => 'Keine beliebten Titel';

  @override
  String get discoverPopularEmptyBody =>
      'Derzeit sind keine beliebten Titel verfügbar.';

  @override
  String get discoverLoadErrorTitle => 'Inhalte konnten nicht geladen werden';

  @override
  String get discoverNoImageLabel => 'Kein Bild verfügbar';

  @override
  String get personTitle => 'Person';

  @override
  String get personInvalidIdTitle => 'Person nicht gefunden';

  @override
  String get personInvalidIdBody => 'Die angegebene Personen-ID ist ungültig.';

  @override
  String get personLoadErrorTitle => 'Person konnte nicht geladen werden';

  @override
  String get personBiographyTitle => 'Biografie';

  @override
  String get personShowMore => 'Mehr anzeigen';

  @override
  String get personShowLess => 'Weniger anzeigen';

  @override
  String personBornDate(String date, int age) {
    return 'Geboren am $date ($age Jahre)';
  }

  @override
  String personBornDateOnly(String date) {
    return 'Geboren am $date';
  }

  @override
  String personDiedDate(String date, int age) {
    return 'Verstorben am $date ($age Jahre)';
  }

  @override
  String personDiedDateOnly(String date) {
    return 'Verstorben am $date';
  }

  @override
  String get personFilmographyTitle => 'Filmografie';

  @override
  String get personFilmographyEmpty => 'Keine Einträge in der Filmografie.';

  @override
  String get personRoleDirector => 'Regie';

  @override
  String get personInLibrary => 'In Bibliothek';

  @override
  String get personNoPhotoLabel => 'Kein Profilbild verfügbar';
}
