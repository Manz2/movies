import '../../../core/domain/media_ref.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../l10n/app_localizations.dart';
import '../../settings/domain/user_settings.dart';

String sortOptionLabel(AppLocalizations l10n, SortOption option) =>
    switch (option) {
      SortOption.added => l10n.sortOptionAdded,
      SortOption.title => l10n.sortOptionTitle,
      SortOption.runtime => l10n.sortOptionRuntime,
      SortOption.voteAverage => l10n.sortOptionVoteAverage,
      SortOption.privateRating => l10n.sortOptionPrivateRating,
      SortOption.year => l10n.sortOptionYear,
    };

String mediaTypeLabel(AppLocalizations l10n, MediaType type) => switch (type) {
  MediaType.movie => l10n.libraryMediaTypeMovie,
  MediaType.tv => l10n.libraryMediaTypeTv,
};

String tmdbGenreLabel(AppLocalizations l10n, TmdbGenre genre) =>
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
