// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tmdb_dtos.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TmdbMovieDetailsDto _$TmdbMovieDetailsDtoFromJson(Map<String, dynamic> json) =>
    TmdbMovieDetailsDto(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String?,
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      releaseDate: json['release_date'] as String?,
      runtime: (json['runtime'] as num?)?.toInt(),
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((e) => TmdbGenreDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      imdbId: json['imdb_id'] as String?,
      credits: json['credits'] == null
          ? null
          : TmdbCreditsDto.fromJson(json['credits'] as Map<String, dynamic>),
      releaseDates: json['release_dates'] == null
          ? null
          : TmdbReleaseDatesDto.fromJson(
              json['release_dates'] as Map<String, dynamic>,
            ),
      videos: json['videos'] == null
          ? null
          : TmdbVideosDto.fromJson(json['videos'] as Map<String, dynamic>),
      recommendations: json['recommendations'] == null
          ? null
          : TmdbRecommendationsDto.fromJson(
              json['recommendations'] as Map<String, dynamic>,
            ),
      watchProviders: json['watch/providers'] == null
          ? null
          : TmdbWatchProvidersDto.fromJson(
              json['watch/providers'] as Map<String, dynamic>,
            ),
      externalIds: json['external_ids'] == null
          ? null
          : TmdbExternalIdsDto.fromJson(
              json['external_ids'] as Map<String, dynamic>,
            ),
      images: json['images'] == null
          ? null
          : TmdbImagesDto.fromJson(json['images'] as Map<String, dynamic>),
    );

TmdbTvDetailsDto _$TmdbTvDetailsDtoFromJson(Map<String, dynamic> json) =>
    TmdbTvDetailsDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String?,
      overview: json['overview'] as String?,
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      episodeRunTime:
          (json['episode_run_time'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      numberOfSeasons: (json['number_of_seasons'] as num?)?.toInt(),
      genres:
          (json['genres'] as List<dynamic>?)
              ?.map((e) => TmdbGenreDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
      aggregateCredits: json['aggregate_credits'] == null
          ? null
          : TmdbAggregateCreditsDto.fromJson(
              json['aggregate_credits'] as Map<String, dynamic>,
            ),
      contentRatings: json['content_ratings'] == null
          ? null
          : TmdbContentRatingsDto.fromJson(
              json['content_ratings'] as Map<String, dynamic>,
            ),
      videos: json['videos'] == null
          ? null
          : TmdbVideosDto.fromJson(json['videos'] as Map<String, dynamic>),
      recommendations: json['recommendations'] == null
          ? null
          : TmdbRecommendationsDto.fromJson(
              json['recommendations'] as Map<String, dynamic>,
            ),
      watchProviders: json['watch/providers'] == null
          ? null
          : TmdbWatchProvidersDto.fromJson(
              json['watch/providers'] as Map<String, dynamic>,
            ),
      externalIds: json['external_ids'] == null
          ? null
          : TmdbExternalIdsDto.fromJson(
              json['external_ids'] as Map<String, dynamic>,
            ),
      images: json['images'] == null
          ? null
          : TmdbImagesDto.fromJson(json['images'] as Map<String, dynamic>),
    );

TmdbImagesDto _$TmdbImagesDtoFromJson(Map<String, dynamic> json) =>
    TmdbImagesDto(
      backdrops:
          (json['backdrops'] as List<dynamic>?)
              ?.map((e) => TmdbImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

TmdbImageDto _$TmdbImageDtoFromJson(Map<String, dynamic> json) => TmdbImageDto(
  filePath: json['file_path'] as String?,
  language: json['iso_639_1'] as String?,
);

TmdbGenreDto _$TmdbGenreDtoFromJson(Map<String, dynamic> json) =>
    TmdbGenreDto(id: (json['id'] as num).toInt());

TmdbCreditsDto _$TmdbCreditsDtoFromJson(Map<String, dynamic> json) =>
    TmdbCreditsDto(
      cast:
          (json['cast'] as List<dynamic>?)
              ?.map((e) => TmdbCastDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      crew:
          (json['crew'] as List<dynamic>?)
              ?.map((e) => TmdbCrewDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

TmdbCastDto _$TmdbCastDtoFromJson(Map<String, dynamic> json) => TmdbCastDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  character: json['character'] as String?,
  profilePath: json['profile_path'] as String?,
  order: (json['order'] as num?)?.toInt(),
);

TmdbCrewDto _$TmdbCrewDtoFromJson(Map<String, dynamic> json) => TmdbCrewDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  job: json['job'] as String?,
  profilePath: json['profile_path'] as String?,
);

TmdbAggregateCreditsDto _$TmdbAggregateCreditsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbAggregateCreditsDto(
  cast:
      (json['cast'] as List<dynamic>?)
          ?.map((e) => TmdbAggregateCastDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  crew:
      (json['crew'] as List<dynamic>?)
          ?.map((e) => TmdbAggregateCrewDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbAggregateCastDto _$TmdbAggregateCastDtoFromJson(
  Map<String, dynamic> json,
) => TmdbAggregateCastDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  profilePath: json['profile_path'] as String?,
  roles:
      (json['roles'] as List<dynamic>?)
          ?.map((e) => TmdbRoleDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  order: (json['order'] as num?)?.toInt(),
);

TmdbRoleDto _$TmdbRoleDtoFromJson(Map<String, dynamic> json) => TmdbRoleDto(
  character: json['character'] as String?,
  episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
);

TmdbAggregateCrewDto _$TmdbAggregateCrewDtoFromJson(
  Map<String, dynamic> json,
) => TmdbAggregateCrewDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  profilePath: json['profile_path'] as String?,
  jobs:
      (json['jobs'] as List<dynamic>?)
          ?.map((e) => TmdbJobDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbJobDto _$TmdbJobDtoFromJson(Map<String, dynamic> json) => TmdbJobDto(
  job: json['job'] as String?,
  episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
);

TmdbReleaseDatesDto _$TmdbReleaseDatesDtoFromJson(Map<String, dynamic> json) =>
    TmdbReleaseDatesDto(
      results:
          (json['results'] as List<dynamic>?)
              ?.map(
                (e) =>
                    TmdbCountryReleasesDto.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
    );

TmdbCountryReleasesDto _$TmdbCountryReleasesDtoFromJson(
  Map<String, dynamic> json,
) => TmdbCountryReleasesDto(
  country: json['iso_3166_1'] as String,
  releaseDates:
      (json['release_dates'] as List<dynamic>?)
          ?.map((e) => TmdbReleaseDateDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbReleaseDateDto _$TmdbReleaseDateDtoFromJson(Map<String, dynamic> json) =>
    TmdbReleaseDateDto(
      certification: json['certification'] as String?,
      type: (json['type'] as num?)?.toInt(),
      releaseDate: json['release_date'] as String?,
    );

TmdbContentRatingsDto _$TmdbContentRatingsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbContentRatingsDto(
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => TmdbContentRatingDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbContentRatingDto _$TmdbContentRatingDtoFromJson(
  Map<String, dynamic> json,
) => TmdbContentRatingDto(
  country: json['iso_3166_1'] as String,
  rating: json['rating'] as String?,
);

TmdbVideosDto _$TmdbVideosDtoFromJson(Map<String, dynamic> json) =>
    TmdbVideosDto(
      results:
          (json['results'] as List<dynamic>?)
              ?.map((e) => TmdbVideoDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

TmdbVideoDto _$TmdbVideoDtoFromJson(Map<String, dynamic> json) => TmdbVideoDto(
  key: json['key'] as String,
  site: json['site'] as String?,
  type: json['type'] as String?,
  language: json['iso_639_1'] as String?,
);

TmdbRecommendationsDto _$TmdbRecommendationsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbRecommendationsDto(
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => TmdbListItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbListItemDto _$TmdbListItemDtoFromJson(Map<String, dynamic> json) =>
    TmdbListItemDto(
      id: (json['id'] as num).toInt(),
      adult: json['adult'] as bool? ?? false,
      mediaType: json['media_type'] as String?,
      title: json['title'] as String?,
      name: json['name'] as String?,
      posterPath: json['poster_path'] as String?,
      releaseDate: json['release_date'] as String?,
      firstAirDate: json['first_air_date'] as String?,
      genreIds:
          (json['genre_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      voteAverage: (json['vote_average'] as num?)?.toDouble(),
    );

TmdbWatchProvidersDto _$TmdbWatchProvidersDtoFromJson(
  Map<String, dynamic> json,
) => TmdbWatchProvidersDto(
  results:
      (json['results'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          TmdbCountryProvidersDto.fromJson(e as Map<String, dynamic>),
        ),
      ) ??
      const {},
);

TmdbCountryProvidersDto _$TmdbCountryProvidersDtoFromJson(
  Map<String, dynamic> json,
) => TmdbCountryProvidersDto(
  link: json['link'] as String?,
  flatrate:
      (json['flatrate'] as List<dynamic>?)
          ?.map((e) => TmdbProviderDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  rent:
      (json['rent'] as List<dynamic>?)
          ?.map((e) => TmdbProviderDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  buy:
      (json['buy'] as List<dynamic>?)
          ?.map((e) => TmdbProviderDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbProviderDto _$TmdbProviderDtoFromJson(Map<String, dynamic> json) =>
    TmdbProviderDto(
      providerId: (json['provider_id'] as num).toInt(),
      providerName: json['provider_name'] as String,
      logoPath: json['logo_path'] as String?,
      displayPriority: (json['display_priority'] as num?)?.toInt(),
    );

TmdbExternalIdsDto _$TmdbExternalIdsDtoFromJson(Map<String, dynamic> json) =>
    TmdbExternalIdsDto(imdbId: json['imdb_id'] as String?);

TmdbMultiSearchResponseDto _$TmdbMultiSearchResponseDtoFromJson(
  Map<String, dynamic> json,
) => TmdbMultiSearchResponseDto(
  results:
      (json['results'] as List<dynamic>?)
          ?.map(
            (e) => TmdbMultiSearchItemDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

TmdbMultiSearchItemDto _$TmdbMultiSearchItemDtoFromJson(
  Map<String, dynamic> json,
) => TmdbMultiSearchItemDto(
  id: (json['id'] as num).toInt(),
  adult: json['adult'] as bool? ?? false,
  mediaType: json['media_type'] as String?,
  title: json['title'] as String?,
  name: json['name'] as String?,
  posterPath: json['poster_path'] as String?,
  profilePath: json['profile_path'] as String?,
  releaseDate: json['release_date'] as String?,
  firstAirDate: json['first_air_date'] as String?,
  genreIds:
      (json['genre_ids'] as List<dynamic>?)
          ?.map((e) => (e as num).toInt())
          .toList() ??
      const [],
  voteAverage: (json['vote_average'] as num?)?.toDouble(),
  knownForDepartment: json['known_for_department'] as String?,
);

TmdbPopularResponseDto _$TmdbPopularResponseDtoFromJson(
  Map<String, dynamic> json,
) => TmdbPopularResponseDto(
  results:
      (json['results'] as List<dynamic>?)
          ?.map((e) => TmdbListItemDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

TmdbPersonDetailsDto _$TmdbPersonDetailsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbPersonDetailsDto(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String?,
  profilePath: json['profile_path'] as String?,
  biography: json['biography'] as String?,
  birthday: json['birthday'] as String?,
  deathday: json['deathday'] as String?,
  knownForDepartment: json['known_for_department'] as String?,
  combinedCredits: json['combined_credits'] == null
      ? null
      : TmdbCombinedCreditsDto.fromJson(
          json['combined_credits'] as Map<String, dynamic>,
        ),
  images: json['images'] == null
      ? null
      : TmdbPersonImagesDto.fromJson(json['images'] as Map<String, dynamic>),
  externalIds: json['external_ids'] == null
      ? null
      : TmdbPersonExternalIdsDto.fromJson(
          json['external_ids'] as Map<String, dynamic>,
        ),
);

TmdbPersonExternalIdsDto _$TmdbPersonExternalIdsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbPersonExternalIdsDto(imdbId: json['imdb_id'] as String?);

TmdbPersonImagesDto _$TmdbPersonImagesDtoFromJson(Map<String, dynamic> json) =>
    TmdbPersonImagesDto(
      profiles:
          (json['profiles'] as List<dynamic>?)
              ?.map((e) => TmdbImageDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

TmdbCombinedCreditsDto _$TmdbCombinedCreditsDtoFromJson(
  Map<String, dynamic> json,
) => TmdbCombinedCreditsDto(
  cast:
      (json['cast'] as List<dynamic>?)
          ?.map(
            (e) => TmdbPersonCastCreditDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
  crew:
      (json['crew'] as List<dynamic>?)
          ?.map(
            (e) => TmdbPersonCrewCreditDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const [],
);

TmdbPersonCastCreditDto _$TmdbPersonCastCreditDtoFromJson(
  Map<String, dynamic> json,
) => TmdbPersonCastCreditDto(
  id: (json['id'] as num).toInt(),
  adult: json['adult'] as bool? ?? false,
  mediaType: json['media_type'] as String?,
  title: json['title'] as String?,
  name: json['name'] as String?,
  posterPath: json['poster_path'] as String?,
  backdropPath: json['backdrop_path'] as String?,
  releaseDate: json['release_date'] as String?,
  firstAirDate: json['first_air_date'] as String?,
  voteAverage: (json['vote_average'] as num?)?.toDouble(),
  voteCount: (json['vote_count'] as num?)?.toInt(),
  character: json['character'] as String?,
);

TmdbPersonCrewCreditDto _$TmdbPersonCrewCreditDtoFromJson(
  Map<String, dynamic> json,
) => TmdbPersonCrewCreditDto(
  id: (json['id'] as num).toInt(),
  adult: json['adult'] as bool? ?? false,
  mediaType: json['media_type'] as String?,
  title: json['title'] as String?,
  name: json['name'] as String?,
  posterPath: json['poster_path'] as String?,
  backdropPath: json['backdrop_path'] as String?,
  releaseDate: json['release_date'] as String?,
  firstAirDate: json['first_air_date'] as String?,
  voteAverage: (json['vote_average'] as num?)?.toDouble(),
  voteCount: (json['vote_count'] as num?)?.toInt(),
  job: json['job'] as String?,
);
