import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/title.dart';
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';
import 'package:movies/core/network/tmdb/tmdb_title_mapper.dart';

import '../../../helpers/fixtures.dart';

void main() {
  final fetchedAt = DateTime.utc(2026, 12, 5, 10);

  group('mapMovieDetails (movie_268_details)', () {
    late TitleDetails details;

    setUpAll(() {
      details = mapMovieDetails(
        TmdbMovieDetailsDto.fromJson(
          loadJsonFixture('tmdb/movie_268_details.json'),
        ),
        fetchedAt: fetchedAt,
      );
    });

    test('Auszug', () {
      expect(details.ref, const MediaRef(type: MediaType.movie, tmdbId: 268));
      final summary = details.summary;
      expect(summary.title, 'Batman');
      expect(summary.year, 1989);
      expect(summary.runtimeMinutes, 126);
      expect(summary.imdbId, 'tt0096895');
      // Frühester deutscher Kinotermin (Typ 3), nicht der Digital-Termin.
      expect(details.germanTheatricalRelease, DateTime(1989, 10, 26));
      expect(details.numberOfSeasons, isNull);
      expect(summary.posterPath, startsWith('/'));
      expect(summary.genreIds, isNotEmpty);
      expect(summary.voteAverage, greaterThan(0));
      expect(summary.tmdbFetchedAt, fetchedAt);
    });

    test('Galerie: ohne Schrift, deutsch, englisch, Rest, ohne Duplikate', () {
      expect(details.galleryPaths, [
        '/backdrop_plain_1.jpg',
        '/backdrop_plain_2.jpg',
        '/backdrop_de.jpg',
        '/backdrop_en.jpg',
        '/backdrop_fr.jpg',
      ]);
    });

    test('Galerie ist auf maxGalleryImages begrenzt', () {
      final json = loadJsonFixture('tmdb/movie_268_details.json');
      json['images'] = {
        'backdrops': [
          for (var i = 0; i < maxGalleryImages + 5; i++)
            {'file_path': '/$i.jpg'},
        ],
      };
      final limited = mapMovieDetails(
        TmdbMovieDetailsDto.fromJson(json),
        fetchedAt: fetchedAt,
      );
      expect(limited.galleryPaths, hasLength(maxGalleryImages));
    });

    test('FSK aus deutschem Kinostart', () {
      expect(details.summary.fsk, '12');
    });

    test('Regie aus credits.crew', () {
      expect(details.director?.name, 'Tim Burton');
      expect(details.director?.personId, 510);
    });

    test('Cast nach order sortiert', () {
      expect(details.cast.first.name, 'Michael Keaton');
      expect(details.cast.first.character, 'Batman / Bruce Wayne');
    });

    test('Cast wird nicht gekürzt', () {
      final json = loadJsonFixture('tmdb/movie_268_details.json');
      (json['credits'] as Map<String, dynamic>)['cast'] = [
        for (var i = 0; i < 45; i++) {'id': i + 1, 'name': 'P$i', 'order': i},
      ];
      final full = mapMovieDetails(
        TmdbMovieDetailsDto.fromJson(json),
        fetchedAt: fetchedAt,
      );

      expect(full.cast, hasLength(45));
    });

    test('Trailer: nur YouTube-Trailer, deutsch zuerst, ohne Duplikate', () {
      final keys = details.youtubeTrailerKeys;
      expect(keys, isNotEmpty);
      expect(keys.toSet().length, keys.length);
      final firstGerman =
          loadJsonFixture('tmdb/movie_268_details.json')['videos']
              as Map<String, dynamic>;
      final germanTrailer = (firstGerman['results'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .firstWhere(
            (video) => video['type'] == 'Trailer' && video['iso_639_1'] == 'de',
          );
      expect(keys.first, germanTrailer['key']);
    });

    test('Provider (DE) nach display_priority', () {
      final providers = details.providers;
      expect(providers.link, contains('locale=DE'));
      expect(providers.flatrate, isNotEmpty);
      expect(providers.buy, isNotEmpty);
      expect(providers.rent, isNotEmpty);
    });

    test('Empfehlungen mit MediaRef', () {
      expect(details.recommendations, hasLength(4));
      final first = details.recommendations.first;
      expect(first.ref, const MediaRef(type: MediaType.movie, tmdbId: 155));
      expect(first.summary.title, 'The Dark Knight');
      expect(first.summary.year, 2008);
    });
  });

  group('mapTvDetails (tv_1399_details)', () {
    late TitleDetails details;

    setUpAll(() {
      details = mapTvDetails(
        TmdbTvDetailsDto.fromJson(loadJsonFixture('tmdb/tv_1399_details.json')),
        fetchedAt: fetchedAt,
      );
    });

    test('Auszug', () {
      expect(details.ref, const MediaRef(type: MediaType.tv, tmdbId: 1399));
      expect(details.summary.title, 'Game of Thrones');
      expect(details.summary.year, 2011);
      expect(details.summary.imdbId, 'tt0944947');
      expect(details.numberOfSeasons, 8);
      // episode_run_time ist bei GoT leer.
      expect(details.summary.runtimeMinutes, isNull);
    });

    test(
      'missing season count stays absent even if episode runtime is known',
      () {
        final json = loadJsonFixture('tmdb/tv_1399_details.json')
          ..remove('number_of_seasons')
          ..['episode_run_time'] = [54];
        final details = mapTvDetails(
          TmdbTvDetailsDto.fromJson(json),
          fetchedAt: fetchedAt,
        );

        expect(details.numberOfSeasons, isNull);
        expect(details.summary.runtimeMinutes, 54);
      },
    );

    test('FSK aus content_ratings (DE)', () {
      expect(details.summary.fsk, '16');
    });

    test('Regie: meiste Folgen als Director in aggregate_credits', () {
      expect(details.director?.name, 'David Nutter');
    });

    test('Cast mit Hauptrolle', () {
      expect(details.cast.first.name, 'Peter Dinklage');
      expect(details.cast.first.character, startsWith('Tyrion'));
    });

    test('Trailer deutsch zuerst', () {
      expect(details.youtubeTrailerKeys, isNotEmpty);
    });

    test('Empfehlungen sind Serien', () {
      expect(
        details.recommendations.map((title) => title.ref.type),
        everyElement(MediaType.tv),
      );
    });

    test('Provider (DE)', () {
      expect(details.providers.flatrate, isNotEmpty);
    });
  });

  group('fehlende Felder (movie_minimal_details)', () {
    late TitleDetails details;

    setUpAll(() {
      details = mapMovieDetails(
        TmdbMovieDetailsDto.fromJson(
          loadJsonFixture('tmdb/movie_minimal_details.json'),
        ),
        fetchedAt: fetchedAt,
      );
    });

    test('leere Werte werden zu null bzw. leer', () {
      final summary = details.summary;
      expect(summary.title, 'Ohne Daten');
      expect(summary.year, isNull);
      expect(summary.runtimeMinutes, isNull);
      expect(summary.fsk, isNull);
      expect(summary.imdbId, isNull);
      expect(summary.posterPath, isNull);
      expect(details.backdropPath, isNull);
      expect(details.overview, isEmpty);
      expect(details.director, isNull);
      expect(details.cast, isEmpty);
      expect(details.providers.isEmpty, isTrue);
      expect(details.providers.link, isNull);
    });

    test('ohne Trailer werden YouTube-Teaser genommen', () {
      expect(details.youtubeTrailerKeys, ['teaser-en']);
    });

    test('Personen in Empfehlungen werden übersprungen', () {
      expect(details.recommendations, isEmpty);
    });
  });

  test('Pornografie (adult) fehlt in den Empfehlungen', () {
    final details = mapMovieDetails(
      TmdbMovieDetailsDto.fromJson(const {
        'id': 1,
        'recommendations': {
          'results': [
            {'id': 2, 'title': 'A', 'adult': true},
            {'id': 3, 'title': 'B', 'adult': false},
          ],
        },
      }),
      fetchedAt: DateTime.utc(2026),
    );

    expect(details.recommendations.map((title) => title.ref.tmdbId), [3]);
  });
}
