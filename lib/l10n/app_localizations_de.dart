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
  String get noticeDismiss => 'Hinweis schließen';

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
  String get authLogin => 'Einloggen';

  @override
  String get authRegisterPrompt => 'Noch kein Konto? Registrieren';

  @override
  String get authLoginPrompt => 'Schon ein Konto? Einloggen';

  @override
  String get authImageLabel => 'Movies';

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
  String get backToLibrary => 'Zur Bibliothek';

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
  String get libraryCatalogBannerTitle => 'Nicht in deiner Bibliothek';

  @override
  String get libraryCatalogBannerBody =>
      'Du siehst jetzt Treffer aus dem Katalog.';

  @override
  String get libraryCatalogBack => 'Zurück';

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
  String titleRuntimeMinutes(int minutes) {
    return '${minutes}min';
  }

  @override
  String titleRuntimeHours(int hours) {
    return '${hours}h';
  }

  @override
  String titleRuntimeHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String libraryFskBadge(String rating) {
    return 'FSK $rating';
  }

  @override
  String get libraryDeleteAction => 'Löschen';

  @override
  String get libraryDeletedTileLabel => 'Gelöscht';

  @override
  String get libraryDeleteConfirmTitle => 'Titel löschen?';

  @override
  String libraryDeleteConfirmMessage(String title) {
    return 'Möchtest du „$title“ wirklich löschen?';
  }

  @override
  String get libraryDeleteCancel => 'Abbrechen';

  @override
  String get libraryUndo => 'Rückgängig';

  @override
  String get libraryNoPosterLabel => 'Kein Poster verfügbar';

  @override
  String get libraryFilterTitle => 'Filter';

  @override
  String libraryFilterTabWithCount(int count) {
    return 'Filter ($count)';
  }

  @override
  String get libraryFilterApply => 'Anwenden';

  @override
  String get libraryFilterMediaType => 'Typ';

  @override
  String get libraryFilterAll => 'Alle';

  @override
  String get libraryFilterRuntimeAny => 'Beliebig';

  @override
  String get libraryFilterYearAny => 'Jederzeit';

  @override
  String get libraryFilterReset => 'Zurücksetzen';

  @override
  String get libraryFilterFsk => 'Altersfreigabe';

  @override
  String get libraryFilterRuntime => 'Laufzeit';

  @override
  String get libraryFilterRuntimeShort => 'bis 90 Min.';

  @override
  String get libraryFilterRuntimeMedium => '90–120 Min.';

  @override
  String get libraryFilterRuntimeLong => '2–2,5 Std.';

  @override
  String get libraryFilterRuntimeVeryLong => 'über 2,5 Std.';

  @override
  String get libraryFilterPrivateRating => 'Deine Bewertung';

  @override
  String libraryFilterPrivateRatingFrom(String rating) {
    return 'ab ★ $rating';
  }

  @override
  String get libraryFilterPrivateRatingMax => '★ 5';

  @override
  String get libraryFilterGenres => 'Genres';

  @override
  String get libraryFilterShowMoreGenres => 'Mehr';

  @override
  String get libraryFilterShowFewerGenres => 'Weniger';

  @override
  String get libraryFilterYear => 'Erschienen';

  @override
  String libraryFilterDecade(String decade) {
    return '${decade}er';
  }

  @override
  String get libraryFilterBefore2000 => 'Vor 2000';

  @override
  String get libraryFilterSort => 'Sortierung';

  @override
  String get librarySortFlipHint => 'Erneut antippen dreht die Richtung um.';

  @override
  String get librarySortAscending => 'Aufsteigend';

  @override
  String get librarySortDescending => 'Absteigend';

  @override
  String get librarySortSaveDefault => 'Als Standard speichern';

  @override
  String get librarySortSaved => 'Gespeichert';

  @override
  String get librarySortUndo => 'Rückgängig';

  @override
  String get librarySortIsDefault => 'Das ist dein Standard';

  @override
  String librarySortDefaultLine(String sort, String direction) {
    return 'Dein Standard: $sort · $direction';
  }

  @override
  String ratingStarsValue(String rating) {
    return '$rating von 5 Sternen';
  }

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
  String get titleInvalidRouteTitle => 'Titel nicht gefunden';

  @override
  String get titleInvalidRouteBody => 'Der angeforderte Link ist ungültig.';

  @override
  String get titleBackToLibrary => 'Zur Bibliothek';

  @override
  String get titleLoadErrorTitle => 'Details konnten nicht geladen werden';

  @override
  String get titleAddToLibrary => 'Zur Bibliothek hinzufügen';

  @override
  String get titleInLibrary => 'In der Bibliothek';

  @override
  String get titleUndo => 'Rückgängig';

  @override
  String get titlePrivateRatingLabel => 'Eigene Bewertung';

  @override
  String titlePrivateRatingValue(String rating) {
    return '$rating / 5';
  }

  @override
  String get titleTmdbSource => 'TMDB';

  @override
  String titleTmdbRating(String rating) {
    return 'TMDB $rating';
  }

  @override
  String titleSeasonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Staffeln',
      one: '1 Staffel',
    );
    return '$_temp0';
  }

  @override
  String get titleWatchlistButton => 'Watchlist';

  @override
  String get titleWatchlistOnList => 'Auf Watchlist';

  @override
  String get titleWatchlistItemAdded => 'Hinzugefügt';

  @override
  String get titleWatchlistUndo => 'Rückgängig';

  @override
  String get titleWatchlistAlreadyAdded => 'Bereits hinzugefügt';

  @override
  String get titleWatchlistDialogTitle => 'Zur Watchlist hinzufügen';

  @override
  String get titleWatchlistEmpty => 'Noch keine Watchlists vorhanden.';

  @override
  String get titleWatchlistNewButton => 'Neue Watchlist';

  @override
  String get titleWatchlistCreateIncludesTitle =>
      'Kommt direkt auf die neue Watchlist';

  @override
  String get titleWatchlistCreateAction => 'Anlegen und hinzufügen';

  @override
  String get titleDialogCancel => 'Abbrechen';

  @override
  String get titleDialogClose => 'Schließen';

  @override
  String get titleAlertEnable => 'Benachrichtigen';

  @override
  String get titleAlertDisable => 'Benachrichtigung aktiv';

  @override
  String get titleAlertDenied => 'Nicht erlaubt';

  @override
  String get titleAlertPermissionDenied =>
      'Benachrichtigungen sind auf diesem Gerät nicht erlaubt.';

  @override
  String get titleOverviewEmpty => 'Keine Beschreibung verfügbar.';

  @override
  String get titleOverviewShowMore => 'Mehr anzeigen';

  @override
  String get titleOverviewShowLess => 'Weniger anzeigen';

  @override
  String get titleTrailerRotateDevice =>
      'Gerät drehen, um den Trailer im Vollbild abzuspielen.';

  @override
  String get titleTrailerOpenYoutube => 'Trailer auf YouTube öffnen';

  @override
  String get titleTrailerLoading => 'Trailer wird geladen …';

  @override
  String get titleTrailerReplay => 'Trailer erneut abspielen';

  @override
  String get titleTrailerUnmute => 'Ton einschalten';

  @override
  String get titleTrailerPlaybackError =>
      'Der Trailer konnte hier nicht gestartet werden.';

  @override
  String get titleTrailerTapToPlay =>
      'Tippe auf Wiedergabe, um den Trailer zu starten.';

  @override
  String get titleDirectorLabel => 'Regie';

  @override
  String get titleCastHeading => 'Besetzung';

  @override
  String get titleCastShowAll => 'Alle anzeigen';

  @override
  String get titleCastEmpty => 'Keine Besetzung vorhanden.';

  @override
  String get titleProvidersHeading => 'Verfügbar bei';

  @override
  String get titleProvidersFlatrate => 'Abo';

  @override
  String get titleProvidersRent => 'Leihen';

  @override
  String get titleProvidersBuy => 'Kaufen';

  @override
  String get titleProvidersEmpty =>
      'Aktuell keine Streaming-Anbieter in Deutschland gefunden.';

  @override
  String get titleProvidersAttribution => 'Streaming-Daten: JustWatch';

  @override
  String get titleProvidersOpenLink => 'Alle Angebote';

  @override
  String get titleRecommendationsHeading => 'Das könnte dir gefallen';

  @override
  String get titleGalleryHeading => 'Bilder';

  @override
  String galleryOpen(int index, int count) {
    return 'Bild $index von $count öffnen';
  }

  @override
  String galleryOpenAll(int count) {
    return 'Alle $count Bilder ansehen';
  }

  @override
  String galleryMore(int count) {
    return '+$count';
  }

  @override
  String galleryPosition(int index, int count) {
    return '$index von $count';
  }

  @override
  String galleryImage(int index, int count) {
    return 'Bild $index von $count';
  }

  @override
  String get titleGalleryEmpty => 'Keine Bilder vorhanden.';

  @override
  String get titleExternalLinkError => 'Link konnte nicht geöffnet werden.';

  @override
  String get titleFskDescription0 =>
      'Völlig harmlos. Das Gefährlichste hier ist ein sprechendes Eichhörnchen mit sehr starken Meinungen. Auch für Opas geeignet, die nach zehn Minuten einschlafen.';

  @override
  String get titleFskDescription6 =>
      'Es wird spannend! Jemand verliert vielleicht seinen Luftballon. Keine Sorge: Spätestens beim Abspann haben sich alle wieder lieb.';

  @override
  String get titleFskDescription12 =>
      'Offiziell zu alt für Kinderfilme, offiziell zu jung für alles Spannende. Die Welt wird gerettet – aber bitte ohne Blutflecken und vor dem Abendessen.';

  @override
  String get titleFskDescription16 =>
      'Jetzt wird geflucht, geblutet und schlecht entschieden. Wer in den dunklen Keller geht, kommt nicht wieder hoch. Er geht trotzdem.';

  @override
  String get titleFskDescription18 =>
      'Die gute Nachricht: Am Ende sind alle Probleme gelöst. Die schlechte: weil niemand mehr da ist, der welche haben könnte. Bitte nicht beim Essen schauen – es sei denn, du wolltest ohnehin Vegetarier werden.';

  @override
  String get titleFskDescriptionUnknown => 'Keine FSK-Information verfügbar.';

  @override
  String oscarWinsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Oscars',
      one: '1 Oscar',
    );
    return '$_temp0';
  }

  @override
  String get watchlistsTitle => 'Watchlists';

  @override
  String get watchlistsOpenAction => 'Watchlists öffnen';

  @override
  String watchlistsItemCount(int count) {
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
  String get watchlistsCreateAction => 'Neue Watchlist';

  @override
  String get watchlistsCreateTitle => 'Neue Watchlist anlegen';

  @override
  String get watchlistsRenameAction => 'Watchlist umbenennen';

  @override
  String get watchlistsRenameTitle => 'Watchlist umbenennen';

  @override
  String get watchlistsDeleteAction => 'Watchlist löschen';

  @override
  String get watchlistsDeleteConfirmTitle => 'Watchlist löschen?';

  @override
  String watchlistsDeleteConfirmBody(String name) {
    return 'Möchtest du „$name“ wirklich löschen? Alle enthaltenen Einträge werden entfernt.';
  }

  @override
  String get watchlistsNameLabel => 'Name der Watchlist';

  @override
  String get watchlistsNameHint => 'z. B. Filmabend';

  @override
  String get watchlistsNameRequired => 'Bitte gib einen Namen ein.';

  @override
  String get watchlistsCancel => 'Abbrechen';

  @override
  String get watchlistsSave => 'Speichern';

  @override
  String get watchlistsCreate => 'Anlegen';

  @override
  String get watchlistsDelete => 'Löschen';

  @override
  String get watchlistsEmptyNoListsTitle => 'Noch keine Watchlist angelegt';

  @override
  String get watchlistsEmptyNoListsBody =>
      'Lege eine Watchlist an, um Filme und Serien für später zu merken.';

  @override
  String get watchlistsEmptyListTitle => 'Diese Watchlist ist leer';

  @override
  String get watchlistsEmptyListBody =>
      'Füge Filme oder Serien über die Detailseite hinzu.';

  @override
  String get watchlistsLoadErrorTitle =>
      'Watchlists konnten nicht geladen werden';

  @override
  String get watchlistsItemsLoadErrorTitle =>
      'Einträge konnten nicht geladen werden';

  @override
  String get watchlistsRemoveItemAction => 'Entfernen';

  @override
  String get watchlistsRemoveItemConfirmTitle => 'Eintrag entfernen?';

  @override
  String watchlistsRemoveItemConfirmMessage(String title) {
    return 'Möchtest du „$title“ wirklich von der Watchlist entfernen?';
  }

  @override
  String watchlistsDeletedMessage(String name) {
    return '„$name“ wurde gelöscht';
  }

  @override
  String get watchlistsUndo => 'Rückgängig';

  @override
  String get watchlistsRemovedTileLabel => 'Entfernt';

  @override
  String get watchlistsNoPosterLabel => 'Kein Poster verfügbar';

  @override
  String get watchlistsMediaTypeMovie => 'Film';

  @override
  String get watchlistsMediaTypeTv => 'Serie';

  @override
  String get discoverTitle => 'Entdecken';

  @override
  String get discoverOpenTooltip => 'Filme, Serien und Personen suchen';

  @override
  String get discoverSearchHint => 'Filme, Serien oder Personen suchen';

  @override
  String get discoverClearSearch => 'Suche leeren';

  @override
  String get discoverPopularMovies => 'Beliebte Filme';

  @override
  String get discoverPopularTv => 'Beliebte Serien';

  @override
  String get discoverFeaturedLabel => 'Gerade beliebt';

  @override
  String discoverResultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Treffer',
      one: '1 Treffer',
      zero: '0 Treffer',
    );
    return '$_temp0';
  }

  @override
  String get discoverMediaTypeMovie => 'Film';

  @override
  String get discoverMediaTypeTv => 'Serie';

  @override
  String get discoverMediaTypePerson => 'Person';

  @override
  String get libraryMembershipLabel => 'In Bibliothek';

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
  String get aiSearchBarLabel => 'KI-Suche';

  @override
  String get aiSearchIntroTitle => 'Die Suche versteht dich jetzt';

  @override
  String get aiSearchIntroBody =>
      'Beschreib einfach, was du sehen willst. Tippfehler sind kein Problem.';

  @override
  String get aiSearchIntroExampleLabel => 'Probier es aus';

  @override
  String get aiSearchIntroExample => 'Weihnachtsfilm mit Tom Hanks';

  @override
  String get aiSearchIntroDismiss => 'Verstanden';

  @override
  String get aiSearchHintTitle => 'Das klingt nach einer Beschreibung';

  @override
  String get aiSearchHintBody =>
      'Die KI sucht passende Filme, Serien und Personen.';

  @override
  String get aiSearchTitleOnly => 'Nur nach Titel suchen';

  @override
  String get aiSearchLoading => 'KI sucht passende Treffer …';

  @override
  String get aiSearchResultsHeading => 'Vorschläge der KI';

  @override
  String get aiSearchInterpretationLabel => 'Verstanden als';

  @override
  String get aiSearchEmptyTitle => 'Keine Vorschläge';

  @override
  String aiSearchEmptyBody(String query) {
    return 'Auch die KI hat zu „$query“ keinen passenden Treffer gefunden.';
  }

  @override
  String get aiSearchErrorQuota =>
      'Das Tageslimit der KI-Suche ist erreicht. Die Titelsuche funktioniert weiter.';

  @override
  String get aiSearchErrorUnavailable =>
      'Die KI-Suche ist gerade nicht erreichbar.';

  @override
  String get personTitle => 'Person';

  @override
  String get personInvalidIdTitle => 'Person nicht gefunden';

  @override
  String get personInvalidIdBody => 'Die angegebene Personen-ID ist ungültig.';

  @override
  String get personLoadErrorTitle => 'Person konnte nicht geladen werden';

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
  String get personGalleryHeading => 'Fotos';

  @override
  String get personGalleryEmpty => 'Keine Fotos vorhanden.';

  @override
  String get personFilmographyTitle => 'Filmografie';

  @override
  String get personFilmographyEmpty => 'Keine Einträge in der Filmografie.';

  @override
  String get personRoleDirector => 'Regie';

  @override
  String get personDepartmentActing => 'Schauspiel';

  @override
  String personAge(int age) {
    return '$age Jahre';
  }

  @override
  String get personFilterMovies => 'Filme';

  @override
  String get personFilterTv => 'Serien';

  @override
  String get personNoPhotoLabel => 'Kein Profilbild verfügbar';

  @override
  String get pushChannelName => 'Verfügbarkeit';

  @override
  String get settingsOpenAction => 'Einstellungen öffnen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsDeviceSection => 'Dieses Gerät';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'Automatisch';

  @override
  String get settingsThemeSystemHint =>
      'Folgt dem System: Matinee oder Spätvorstellung';

  @override
  String get settingsThemeMatinee => 'Matinee';

  @override
  String get settingsThemeMatineeHint => 'Hell, Petrol und Koralle';

  @override
  String get settingsThemeLateShow => 'Spätvorstellung';

  @override
  String get settingsThemeLateShowHint => 'Dunkel, Petrol und Koralle';

  @override
  String get settingsThemeVelvet => 'Samtsaal';

  @override
  String get settingsThemeVelvetHint => 'Dunkel, Pflaumenrot und Messing';

  @override
  String get settingsThemeCredits => 'Abspann';

  @override
  String get settingsThemeCreditsHint => 'Dunkel, Schwarz und Weiß';

  @override
  String get settingsFontSize => 'Schriftgröße';

  @override
  String get settingsDefaultSort => 'Standardsortierung';

  @override
  String get settingsSortAscending => 'Aufsteigend sortieren';

  @override
  String get settingsAccountSection => 'Konto';

  @override
  String get settingsSignOut => 'Abmelden';

  @override
  String get settingsDeleteAccount => 'Konto löschen';

  @override
  String get settingsUnsyncedTitle => 'Noch nicht synchronisiert';

  @override
  String get settingsUnsyncedBody =>
      'Der Server hat nicht alle Änderungen bestätigt. Wenn du trotzdem abmeldest, gehen sie verloren und dieses Gerät kann weiterhin Benachrichtigungen erhalten.';

  @override
  String get settingsSignOutAnyway => 'Trotzdem abmelden';

  @override
  String get settingsDeleteTitle => 'Konto endgültig löschen?';

  @override
  String get settingsDeleteBody =>
      'Bibliothek, Watchlists, Bewertungen und Benachrichtigungen werden gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String get settingsPasswordLabel => 'Passwort zur Bestätigung';

  @override
  String get settingsDeleteConfirm => 'Endgültig löschen';

  @override
  String get settingsCancel => 'Abbrechen';

  @override
  String get settingsErrorTitle => 'Das hat nicht geklappt';

  @override
  String get settingsOk => 'OK';

  @override
  String get settingsWrongPassword => 'Das Passwort ist falsch.';

  @override
  String get settingsTooManyRequests => 'Zu viele Versuche. Bitte warte kurz.';

  @override
  String get settingsNetworkError =>
      'Keine Verbindung. Bitte versuche es erneut.';

  @override
  String get settingsGenericError =>
      'Das hat nicht geklappt. Bitte versuche es erneut.';

  @override
  String get settingsAlertsSection => 'Benachrichtigungen';

  @override
  String get settingsDeleteAlerts => 'Alle Benachrichtigungen löschen';

  @override
  String settingsAlertCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Titel vorgemerkt',
      one: '1 Titel vorgemerkt',
    );
    return '$_temp0';
  }

  @override
  String get settingsNoAlerts => 'Keine Benachrichtigungen aktiv';

  @override
  String get settingsAlertsUnavailable =>
      'Benachrichtigungen konnten nicht geladen werden';

  @override
  String get settingsDeleteAlertsTitle => 'Alle Benachrichtigungen löschen?';

  @override
  String get settingsDeleteAlertsBody =>
      'Du wirst für keinen vorgemerkten Titel mehr benachrichtigt, auch nicht auf deinen anderen Geräten.';

  @override
  String get settingsDeleteAlertsConfirm => 'Löschen';

  @override
  String get settingsAboutSection => 'Über';

  @override
  String get aboutTmdbLogoLabel => 'TMDB-Logo';

  @override
  String get aboutTmdbNotice =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String get aboutJustWatch => 'Streaming-Daten: JustWatch';

  @override
  String get aboutOscarData =>
      'Oscar-Daten von David V. Lu (oscar_data), verwendet unter der BSD 2-Clause License.';
}
