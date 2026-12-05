import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';

void main() {
  group('MediaRef', () {
    test('key ist <type>_<tmdbId>', () {
      expect(
        const MediaRef(type: MediaType.movie, tmdbId: 268).key,
        'movie_268',
      );
      expect(const MediaRef(type: MediaType.tv, tmdbId: 1399).key, 'tv_1399');
    });

    test('parse ist die Umkehrung von key', () {
      for (final ref in const [
        MediaRef(type: MediaType.movie, tmdbId: 268),
        MediaRef(type: MediaType.tv, tmdbId: 1399),
      ]) {
        expect(MediaRef.parse(ref.key), ref);
      }
    });

    test('Wertgleichheit', () {
      expect(
        const MediaRef(type: MediaType.movie, tmdbId: 1),
        const MediaRef(type: MediaType.movie, tmdbId: 1),
      );
      expect(
        const MediaRef(type: MediaType.movie, tmdbId: 1),
        isNot(const MediaRef(type: MediaType.tv, tmdbId: 1)),
      );
    });

    test('ungültige Schlüssel', () {
      for (final key in [
        '',
        'movie',
        'movie_',
        '_268',
        'person_13',
        'movie_abc',
        'movie_0',
        'movie_-1',
        'Movie_268',
      ]) {
        expect(MediaRef.tryParse(key), isNull, reason: key);
        expect(() => MediaRef.parse(key), throwsFormatException, reason: key);
      }
    });

    test('tryFromParts für Routen-Parameter', () {
      expect(
        MediaRef.tryFromParts('tv', '1399'),
        const MediaRef(type: MediaType.tv, tmdbId: 1399),
      );
      expect(MediaRef.tryFromParts('film', '1'), isNull);
    });
  });

  test('MediaType.tryParse', () {
    expect(MediaType.tryParse('movie'), MediaType.movie);
    expect(MediaType.tryParse('tv'), MediaType.tv);
    expect(MediaType.tryParse('person'), isNull);
  });
}
