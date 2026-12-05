import 'package:intl/intl.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';

/// Bildet einen [Failure] oder unerwarteten Fehler auf einen lokalisierten Text
/// ab.
String titleErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      TmdbFailure() => l10n.errorTmdb,
      NotFoundFailure() => l10n.errorNotFound,
      PermissionFailure() => l10n.errorPermission,
      AuthFailure() => l10n.errorAuth,
      _ => l10n.errorUnexpected,
    };

String titleMediaTypeLabel(AppLocalizations l10n, MediaType type) =>
    switch (type) {
      MediaType.movie => l10n.libraryMediaTypeMovie,
      MediaType.tv => l10n.libraryMediaTypeTv,
    };

String titleGenreLabel(AppLocalizations l10n, TmdbGenre genre) =>
    switch (genre) {
      TmdbGenre.action => l10n.genreAction,
      TmdbGenre.comedy => l10n.genreComedy,
      TmdbGenre.drama => l10n.genreDrama,
      TmdbGenre.thriller => l10n.genreThriller,
      TmdbGenre.adventure => l10n.genreAdventure,
      TmdbGenre.animation => l10n.genreAnimation,
      TmdbGenre.crime => l10n.genreCrime,
      TmdbGenre.documentary => l10n.genreDocumentary,
      TmdbGenre.family => l10n.genreFamily,
      TmdbGenre.fantasy => l10n.genreFantasy,
      TmdbGenre.history => l10n.genreHistory,
      TmdbGenre.horror => l10n.genreHorror,
      TmdbGenre.music => l10n.genreMusic,
      TmdbGenre.mystery => l10n.genreMystery,
      TmdbGenre.romance => l10n.genreRomance,
      TmdbGenre.scienceFiction => l10n.genreScienceFiction,
      TmdbGenre.tvMovie => l10n.genreTvMovie,
      TmdbGenre.war => l10n.genreWar,
      TmdbGenre.western => l10n.genreWestern,
      TmdbGenre.actionAndAdventure => l10n.genreActionAndAdventure,
      TmdbGenre.kids => l10n.genreKids,
      TmdbGenre.news => l10n.genreNews,
      TmdbGenre.reality => l10n.genreReality,
      TmdbGenre.sciFiAndFantasy => l10n.genreSciFiAndFantasy,
      TmdbGenre.soap => l10n.genreSoap,
      TmdbGenre.talk => l10n.genreTalk,
      TmdbGenre.warAndPolitics => l10n.genreWarAndPolitics,
    };

String titleFskDescription(AppLocalizations l10n, String fsk) => switch (fsk) {
  '0' => l10n.titleFskDescription0,
  '6' => l10n.titleFskDescription6,
  '12' => l10n.titleFskDescription12,
  '16' => l10n.titleFskDescription16,
  '18' => l10n.titleFskDescription18,
  _ => l10n.titleFskDescriptionUnknown,
};

/// Laufzeit als „30min“, „2h“ oder „2h 20min“.
String formatTitleRuntime(AppLocalizations l10n, int totalMinutes) {
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return l10n.titleRuntimeMinutes(minutes);
  if (minutes == 0) return l10n.titleRuntimeHours(hours);
  return l10n.titleRuntimeHoursMinutes(hours, minutes);
}

String formatDecimalRating(AppLocalizations l10n, double value) =>
    NumberFormat('0.#', l10n.localeName).format(value);
