import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:movies/src/home/test_movie.dart';
import 'package:movies/src/tmdb_service.dart';

/// TMDB-Pfad -> Fixture unter `test/fixtures/tmdb/`.
const _fixtures = {
  '/3/movie/268': 'movie_268',
  '/3/movie/268/credits': 'movie_268_credits',
  '/3/movie/268/release_dates': 'movie_268_release_dates',
  '/3/person/13/combined_credits': 'person_13_combined_credits',
  '/3/movie/13/watch/providers': 'movie_13_providers',
  '/3/movie/13/videos': 'movie_13_videos',
};

/// Beantwortet alle Requests aus den Fixtures; keine Live-API.
Future<T> _withFixtures<T>(Future<T> Function(TmdbService service) body) {
  return http.runWithClient(
    () => body(TmdbService()),
    () => MockClient((request) async {
      final name = _fixtures[request.url.path];
      if (name == null) return http.Response('{}', 404);
      return http.Response.bytes(
        File('test/fixtures/tmdb/$name.json').readAsBytesSync(),
        200,
      );
    }),
  );
}

void main() {
  group('TmdbService', () {
    test('maps a movie without credits', () async {
      final movie = await _withFixtures(
        (s) => s.getMovie(268, 'movie', 0, '', DateTime(2026)),
      );

      expect(movie.title, 'Batman');
      expect(movie.id, '268');
      expect(movie.year, 1989);
      expect(movie.actors, isEmpty);
    });

    test('adds credits, FSK and director', () async {
      testMovie.mediaType = 'movie';

      final movie = await _withFixtures(
        (s) => s.getMovieWithCredits(testMovie),
      );

      expect(movie.fsk, '12');
      expect(movie.actors.single.name, 'Michael Keaton');
      expect(movie.director.name, 'Tim Burton');
    });

    test('removes duplicate combined credits', () async {
      final movies = await _withFixtures((s) => s.getCombinedCredits(13));

      expect(movies.single.title, 'Forrest Gump');
    });

    test('lists each provider once, flatrate first', () async {
      final providers = await _withFixtures(
        (s) => s.getProviders('13', 'movie'),
      );

      expect(providers.providers.map((p) => (p.id, p.type)), [
        ('8', 'flatrate'),
        ('2', 'rent'),
      ]);
    });

    test('returns only YouTube trailers', () async {
      final trailers = await _withFixtures(
        (s) => s.getTrailers('13', 'movie'),
      );

      expect(trailers, ['abc123']);
    });

    test('throws if TMDB does not return the movie', () async {
      await expectLater(
        _withFixtures((s) => s.getMovie(1, 'movie', 0, '', DateTime(2026))),
        throwsA(isA<HttpException>()),
      );
    });
  });
}
