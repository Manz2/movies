// DTOs der TMDB-Detail-Antworten (`append_to_response`). Sie verlassen
// `core/network` nie; nach außen gehen nur Domain-Modelle (Mapper).
import 'package:json_annotation/json_annotation.dart';

part 'tmdb_dtos.g.dart';

@JsonSerializable(createToJson: false)
class TmdbMovieDetailsDto {
  const TmdbMovieDetailsDto({
    required this.id,
    this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.runtime,
    this.genres = const [],
    this.voteAverage,
    this.imdbId,
    this.credits,
    this.releaseDates,
    this.videos,
    this.recommendations,
    this.watchProviders,
    this.externalIds,
    this.images,
  });

  factory TmdbMovieDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMovieDetailsDtoFromJson(json);

  final int id;
  final String? title;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final int? runtime;
  final List<TmdbGenreDto> genres;
  final double? voteAverage;
  final String? imdbId;
  final TmdbCreditsDto? credits;
  final TmdbReleaseDatesDto? releaseDates;
  final TmdbVideosDto? videos;
  final TmdbRecommendationsDto? recommendations;
  @JsonKey(name: 'watch/providers')
  final TmdbWatchProvidersDto? watchProviders;
  final TmdbExternalIdsDto? externalIds;
  final TmdbImagesDto? images;
}

@JsonSerializable(createToJson: false)
class TmdbTvDetailsDto {
  const TmdbTvDetailsDto({
    required this.id,
    this.name,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.firstAirDate,
    this.episodeRunTime = const [],
    this.numberOfSeasons,
    this.genres = const [],
    this.voteAverage,
    this.aggregateCredits,
    this.contentRatings,
    this.videos,
    this.recommendations,
    this.watchProviders,
    this.externalIds,
    this.images,
  });

  factory TmdbTvDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbTvDetailsDtoFromJson(json);

  final int id;
  final String? name;
  final String? overview;
  final String? posterPath;
  final String? backdropPath;
  final String? firstAirDate;
  final List<int> episodeRunTime;
  final int? numberOfSeasons;
  final List<TmdbGenreDto> genres;
  final double? voteAverage;
  final TmdbAggregateCreditsDto? aggregateCredits;
  final TmdbContentRatingsDto? contentRatings;
  final TmdbVideosDto? videos;
  final TmdbRecommendationsDto? recommendations;
  @JsonKey(name: 'watch/providers')
  final TmdbWatchProvidersDto? watchProviders;
  final TmdbExternalIdsDto? externalIds;
  final TmdbImagesDto? images;
}

/// Aus `images` werden nur die Szenenbilder gebraucht.
@JsonSerializable(createToJson: false)
class TmdbImagesDto {
  const TmdbImagesDto({this.backdrops = const []});

  factory TmdbImagesDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbImagesDtoFromJson(json);

  final List<TmdbImageDto> backdrops;
}

@JsonSerializable(createToJson: false)
class TmdbImageDto {
  const TmdbImageDto({this.filePath, this.language});

  factory TmdbImageDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbImageDtoFromJson(json);

  final String? filePath;

  /// `null` bei Bildern ohne Schrift.
  @JsonKey(name: 'iso_639_1')
  final String? language;
}

@JsonSerializable(createToJson: false)
class TmdbGenreDto {
  const TmdbGenreDto({required this.id});

  factory TmdbGenreDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbGenreDtoFromJson(json);

  final int id;
}

@JsonSerializable(createToJson: false)
class TmdbCreditsDto {
  const TmdbCreditsDto({this.cast = const [], this.crew = const []});

  factory TmdbCreditsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCreditsDtoFromJson(json);

  final List<TmdbCastDto> cast;
  final List<TmdbCrewDto> crew;
}

@JsonSerializable(createToJson: false)
class TmdbCastDto {
  const TmdbCastDto({
    required this.id,
    required this.name,
    this.character,
    this.profilePath,
    this.order,
  });

  factory TmdbCastDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCastDtoFromJson(json);

  final int id;
  final String name;
  final String? character;
  final String? profilePath;
  final int? order;
}

@JsonSerializable(createToJson: false)
class TmdbCrewDto {
  const TmdbCrewDto({
    required this.id,
    required this.name,
    this.job,
    this.profilePath,
  });

  factory TmdbCrewDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCrewDtoFromJson(json);

  final int id;
  final String name;
  final String? job;
  final String? profilePath;
}

@JsonSerializable(createToJson: false)
class TmdbAggregateCreditsDto {
  const TmdbAggregateCreditsDto({this.cast = const [], this.crew = const []});

  factory TmdbAggregateCreditsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbAggregateCreditsDtoFromJson(json);

  final List<TmdbAggregateCastDto> cast;
  final List<TmdbAggregateCrewDto> crew;
}

@JsonSerializable(createToJson: false)
class TmdbAggregateCastDto {
  const TmdbAggregateCastDto({
    required this.id,
    required this.name,
    this.profilePath,
    this.roles = const [],
    this.order,
  });

  factory TmdbAggregateCastDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbAggregateCastDtoFromJson(json);

  final int id;
  final String name;
  final String? profilePath;
  final List<TmdbRoleDto> roles;
  final int? order;
}

@JsonSerializable(createToJson: false)
class TmdbRoleDto {
  const TmdbRoleDto({this.character, this.episodeCount = 0});

  factory TmdbRoleDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbRoleDtoFromJson(json);

  final String? character;
  final int episodeCount;
}

@JsonSerializable(createToJson: false)
class TmdbAggregateCrewDto {
  const TmdbAggregateCrewDto({
    required this.id,
    required this.name,
    this.profilePath,
    this.jobs = const [],
  });

  factory TmdbAggregateCrewDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbAggregateCrewDtoFromJson(json);

  final int id;
  final String name;
  final String? profilePath;
  final List<TmdbJobDto> jobs;
}

@JsonSerializable(createToJson: false)
class TmdbJobDto {
  const TmdbJobDto({this.job, this.episodeCount = 0});

  factory TmdbJobDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbJobDtoFromJson(json);

  final String? job;
  final int episodeCount;
}

@JsonSerializable(createToJson: false)
class TmdbReleaseDatesDto {
  const TmdbReleaseDatesDto({this.results = const []});

  factory TmdbReleaseDatesDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbReleaseDatesDtoFromJson(json);

  final List<TmdbCountryReleasesDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbCountryReleasesDto {
  const TmdbCountryReleasesDto({
    required this.country,
    this.releaseDates = const [],
  });

  factory TmdbCountryReleasesDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCountryReleasesDtoFromJson(json);

  @JsonKey(name: 'iso_3166_1')
  final String country;
  final List<TmdbReleaseDateDto> releaseDates;
}

@JsonSerializable(createToJson: false)
class TmdbReleaseDateDto {
  const TmdbReleaseDateDto({this.certification, this.type, this.releaseDate});

  factory TmdbReleaseDateDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbReleaseDateDtoFromJson(json);

  final String? certification;

  /// ISO-Zeitstempel, z. B. `2027-01-14T00:00:00.000Z`.
  final String? releaseDate;

  /// 1 Premiere, 2 limitiert, 3 Kino, 4 digital, 5 physisch, 6 TV.
  final int? type;
}

@JsonSerializable(createToJson: false)
class TmdbContentRatingsDto {
  const TmdbContentRatingsDto({this.results = const []});

  factory TmdbContentRatingsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbContentRatingsDtoFromJson(json);

  final List<TmdbContentRatingDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbContentRatingDto {
  const TmdbContentRatingDto({required this.country, this.rating});

  factory TmdbContentRatingDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbContentRatingDtoFromJson(json);

  @JsonKey(name: 'iso_3166_1')
  final String country;
  final String? rating;
}

@JsonSerializable(createToJson: false)
class TmdbVideosDto {
  const TmdbVideosDto({this.results = const []});

  factory TmdbVideosDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbVideosDtoFromJson(json);

  final List<TmdbVideoDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbVideoDto {
  const TmdbVideoDto({required this.key, this.site, this.type, this.language});

  factory TmdbVideoDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbVideoDtoFromJson(json);

  final String key;
  final String? site;
  final String? type;
  @JsonKey(name: 'iso_639_1')
  final String? language;
}

@JsonSerializable(createToJson: false)
class TmdbRecommendationsDto {
  const TmdbRecommendationsDto({this.results = const []});

  factory TmdbRecommendationsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbRecommendationsDtoFromJson(json);

  final List<TmdbListItemDto> results;
}

/// Eintrag aus Listen (Empfehlungen, später Suche/Popular).
@JsonSerializable(createToJson: false)
class TmdbListItemDto {
  const TmdbListItemDto({
    required this.id,
    this.adult = false,
    this.mediaType,
    this.title,
    this.name,
    this.posterPath,
    this.releaseDate,
    this.firstAirDate,
    this.genreIds = const [],
    this.voteAverage,
  });

  factory TmdbListItemDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbListItemDtoFromJson(json);

  final int id;

  /// TMDB-Kennzeichen für Pornografie; solche Titel werden nirgends gelistet.
  final bool adult;
  final String? mediaType;
  final String? title;
  final String? name;
  final String? posterPath;
  final String? releaseDate;
  final String? firstAirDate;
  final List<int> genreIds;
  final double? voteAverage;
}

@JsonSerializable(createToJson: false)
class TmdbWatchProvidersDto {
  const TmdbWatchProvidersDto({this.results = const {}});

  factory TmdbWatchProvidersDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbWatchProvidersDtoFromJson(json);

  /// Länder-Code → Anbieter.
  final Map<String, TmdbCountryProvidersDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbCountryProvidersDto {
  const TmdbCountryProvidersDto({
    this.link,
    this.flatrate = const [],
    this.rent = const [],
    this.buy = const [],
  });

  factory TmdbCountryProvidersDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCountryProvidersDtoFromJson(json);

  final String? link;
  final List<TmdbProviderDto> flatrate;
  final List<TmdbProviderDto> rent;
  final List<TmdbProviderDto> buy;
}

@JsonSerializable(createToJson: false)
class TmdbProviderDto {
  const TmdbProviderDto({
    required this.providerId,
    required this.providerName,
    this.logoPath,
    this.displayPriority,
  });

  factory TmdbProviderDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbProviderDtoFromJson(json);

  final int providerId;
  final String providerName;
  final String? logoPath;
  final int? displayPriority;
}

@JsonSerializable(createToJson: false)
class TmdbExternalIdsDto {
  const TmdbExternalIdsDto({this.imdbId});

  factory TmdbExternalIdsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbExternalIdsDtoFromJson(json);

  final String? imdbId;
}

@JsonSerializable(createToJson: false)
class TmdbMultiSearchResponseDto {
  const TmdbMultiSearchResponseDto({this.results = const []});

  factory TmdbMultiSearchResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMultiSearchResponseDtoFromJson(json);

  final List<TmdbMultiSearchItemDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbMultiSearchItemDto {
  const TmdbMultiSearchItemDto({
    required this.id,
    this.adult = false,
    this.mediaType,
    this.title,
    this.name,
    this.posterPath,
    this.profilePath,
    this.releaseDate,
    this.firstAirDate,
    this.genreIds = const [],
    this.voteAverage,
    this.knownForDepartment,
  });

  factory TmdbMultiSearchItemDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbMultiSearchItemDtoFromJson(json);

  final int id;

  /// TMDB-Kennzeichen für Pornografie; solche Titel werden nirgends gelistet.
  final bool adult;
  final String? mediaType;
  final String? title;
  final String? name;
  final String? posterPath;
  final String? profilePath;
  final String? releaseDate;
  final String? firstAirDate;
  final List<int> genreIds;
  final double? voteAverage;
  final String? knownForDepartment;
}

@JsonSerializable(createToJson: false)
class TmdbPopularResponseDto {
  const TmdbPopularResponseDto({this.results = const []});

  factory TmdbPopularResponseDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPopularResponseDtoFromJson(json);

  final List<TmdbListItemDto> results;
}

@JsonSerializable(createToJson: false)
class TmdbPersonDetailsDto {
  const TmdbPersonDetailsDto({
    required this.id,
    this.name,
    this.profilePath,
    this.biography,
    this.birthday,
    this.deathday,
    this.knownForDepartment,
    this.combinedCredits,
    this.images,
    this.externalIds,
  });

  factory TmdbPersonDetailsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPersonDetailsDtoFromJson(json);

  final int id;
  final String? name;
  final String? profilePath;
  final String? biography;
  final String? birthday;
  final String? deathday;
  final String? knownForDepartment;
  final TmdbCombinedCreditsDto? combinedCredits;
  final TmdbPersonImagesDto? images;
  final TmdbPersonExternalIdsDto? externalIds;
}

/// `external_ids` einer Person; nur die IMDb-ID wird gebraucht.
@JsonSerializable(createToJson: false)
class TmdbPersonExternalIdsDto {
  const TmdbPersonExternalIdsDto({this.imdbId});

  factory TmdbPersonExternalIdsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPersonExternalIdsDtoFromJson(json);

  final String? imdbId;
}

/// `images` einer Person enthält nur Porträts.
@JsonSerializable(createToJson: false)
class TmdbPersonImagesDto {
  const TmdbPersonImagesDto({this.profiles = const []});

  factory TmdbPersonImagesDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPersonImagesDtoFromJson(json);

  final List<TmdbImageDto> profiles;
}

@JsonSerializable(createToJson: false)
class TmdbCombinedCreditsDto {
  const TmdbCombinedCreditsDto({this.cast = const [], this.crew = const []});

  factory TmdbCombinedCreditsDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbCombinedCreditsDtoFromJson(json);

  final List<TmdbPersonCastCreditDto> cast;
  final List<TmdbPersonCrewCreditDto> crew;
}

@JsonSerializable(createToJson: false)
class TmdbPersonCastCreditDto {
  const TmdbPersonCastCreditDto({
    required this.id,
    this.adult = false,
    this.mediaType,
    this.title,
    this.name,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.firstAirDate,
    this.voteAverage,
    this.voteCount,
    this.character,
  });

  factory TmdbPersonCastCreditDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPersonCastCreditDtoFromJson(json);

  final int id;

  /// TMDB-Kennzeichen für Pornografie; solche Titel werden nirgends gelistet.
  final bool adult;
  final String? mediaType;
  final String? title;
  final String? name;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final String? firstAirDate;
  final double? voteAverage;
  final int? voteCount;
  final String? character;
}

@JsonSerializable(createToJson: false)
class TmdbPersonCrewCreditDto {
  const TmdbPersonCrewCreditDto({
    required this.id,
    this.adult = false,
    this.mediaType,
    this.title,
    this.name,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.firstAirDate,
    this.voteAverage,
    this.voteCount,
    this.job,
  });

  factory TmdbPersonCrewCreditDto.fromJson(Map<String, dynamic> json) =>
      _$TmdbPersonCrewCreditDtoFromJson(json);

  final int id;

  /// TMDB-Kennzeichen für Pornografie; solche Titel werden nirgends gelistet.
  final bool adult;
  final String? mediaType;
  final String? title;
  final String? name;
  final String? posterPath;
  final String? backdropPath;
  final String? releaseDate;
  final String? firstAirDate;
  final double? voteAverage;
  final int? voteCount;
  final String? job;
}
