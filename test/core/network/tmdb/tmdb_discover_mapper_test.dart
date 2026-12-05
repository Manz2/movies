import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/discover_result.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/network/tmdb/tmdb_discover_mapper.dart';
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('mapMultiSearchResults', () {
    test(
      'bildet Filme, Serien und Personen ab und filtert ungültige Einträge',
      () {
        final results = mapMultiSearchResults(
          TmdbMultiSearchResponseDto.fromJson(
            loadJsonFixture('tmdb/search_multi.json'),
          ),
        );

        expect(results, hasLength(3));

        expect(
          results[0],
          isA<DiscoverTitle>()
              .having(
                (item) => item.ref,
                'ref',
                const MediaRef(type: MediaType.movie, tmdbId: 268),
              )
              .having((item) => item.summary.title, 'title', 'Batman')
              .having((item) => item.summary.year, 'year', 1989)
              .having((item) => item.summary.voteAverage, 'voteAverage', 7.2),
        );

        expect(
          results[1],
          isA<DiscoverTitle>()
              .having(
                (item) => item.ref,
                'ref',
                const MediaRef(type: MediaType.tv, tmdbId: 1399),
              )
              .having((item) => item.summary.title, 'title', 'Game of Thrones')
              .having((item) => item.summary.year, 'year', 2011),
        );

        expect(
          results[2],
          isA<DiscoverPerson>()
              .having((item) => item.personId, 'personId', 510)
              .having((item) => item.name, 'name', 'Tim Burton')
              .having(
                (item) => item.profilePath,
                'profilePath',
                '/gU4mmINWUF294Wzi8mqRvi6peMe.jpg',
              )
              .having(
                (item) => item.knownForDepartment,
                'knownForDepartment',
                'Directing',
              ),
        );
      },
    );
  });

  group('mapPopularTitles', () {
    test('bildet beliebte Filme ab', () {
      final results = mapPopularTitles(
        TmdbPopularResponseDto.fromJson(
          loadJsonFixture('tmdb/movie_popular.json'),
        ),
        MediaType.movie,
      );

      expect(results, hasLength(2));
      expect(
        results.first,
        isA<DiscoverTitle>()
            .having(
              (item) => item.ref,
              'ref',
              const MediaRef(type: MediaType.movie, tmdbId: 268),
            )
            .having((item) => item.summary.title, 'title', 'Batman'),
      );
    });

    test('bildet beliebte Serien ab', () {
      final results = mapPopularTitles(
        TmdbPopularResponseDto.fromJson(
          loadJsonFixture('tmdb/tv_popular.json'),
        ),
        MediaType.tv,
      );

      expect(results, hasLength(1));
      expect(
        results.single,
        isA<DiscoverTitle>()
            .having(
              (item) => item.ref,
              'ref',
              const MediaRef(type: MediaType.tv, tmdbId: 1399),
            )
            .having((item) => item.summary.title, 'title', 'Game of Thrones')
            .having((item) => item.summary.year, 'year', 2011),
      );
    });
  });

  group('Pornografie (adult)', () {
    const json = {
      'results': [
        {'id': 1, 'media_type': 'movie', 'title': 'A', 'adult': true},
        {'id': 2, 'media_type': 'tv', 'name': 'B', 'adult': true},
        {'id': 3, 'media_type': 'movie', 'title': 'C', 'adult': false},
      ],
    };

    test('fehlt in der Suche', () {
      final results = mapMultiSearchResults(
        TmdbMultiSearchResponseDto.fromJson(json),
      );

      expect(results.cast<DiscoverTitle>().map((item) => item.ref.tmdbId), [3]);
    });

    test('fehlt in Popular-Listen', () {
      final results = mapPopularTitles(
        TmdbPopularResponseDto.fromJson(json),
        MediaType.movie,
      );

      expect(results.cast<DiscoverTitle>().map((item) => item.ref.tmdbId), [3]);
    });
  });
}
