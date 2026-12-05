import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/network/tmdb/tmdb_dtos.dart';
import 'package:movies/core/network/tmdb/tmdb_person_mapper.dart';

import '../../../helpers/fixtures.dart';

void main() {
  group('mapPersonDetails (person_510_details)', () {
    test('führt Darsteller- und Regie-Duplikate zusammen und filtert Rest', () {
      final details = mapPersonDetails(
        TmdbPersonDetailsDto.fromJson(
          loadJsonFixture('tmdb/person_510_details.json'),
        ),
      );

      expect(details.personId, 510);
      expect(details.name, 'Tim Burton');
      expect(details.profilePath, '/gU4mmINWUF294Wzi8mqRvi6peMe.jpg');
      expect(details.biography, contains('Filmregisseur'));
      expect(details.birthday, DateTime.utc(1958, 8, 25));
      expect(details.deathday, isNull);

      // Wednesday (2022), Edward (1990), Batman (1989) — Producer & unknown gefiltert.
      expect(details.filmography, hasLength(3));
      expect(details.filmography.map((entry) => entry.ref).toList(), [
        const MediaRef(type: MediaType.tv, tmdbId: 1399),
        const MediaRef(type: MediaType.movie, tmdbId: 162),
        const MediaRef(type: MediaType.movie, tmdbId: 268),
      ]);

      final batman = details.filmography[2];
      expect(batman.title, 'Batman');
      expect(batman.year, 1989);
      expect(batman.posterPath, '/cij4dd21v2Rk2YtUQbV5kW69WB2.jpg');
      expect(batman.isDirector, isTrue);
      expect(batman.characters, ['Cameo', 'Reporter']);

      final edward = details.filmography[1];
      expect(edward.isDirector, isTrue);
      expect(edward.characters, isEmpty);

      final wednesday = details.filmography[0];
      expect(wednesday.isDirector, isFalse);
      expect(wednesday.characters, ['Gastrolle']);
    });
  });

  group('mapPersonDetails (person_minimal_details)', () {
    test('behandelt fehlende und ungültige Felder sauber', () {
      final details = mapPersonDetails(
        TmdbPersonDetailsDto.fromJson(
          loadJsonFixture('tmdb/person_minimal_details.json'),
        ),
      );

      expect(details.personId, 999);
      expect(details.name, 'Unbekannt');
      expect(details.profilePath, isNull);
      expect(details.biography, isEmpty);
      expect(details.birthday, isNull);
      expect(details.deathday, isNull);
      expect(details.knownForDepartment, isNull);
      expect(details.filmography, isEmpty);
    });
  });

  test('Pornografie (adult) fehlt in der Filmografie', () {
    final details = mapPersonDetails(
      TmdbPersonDetailsDto.fromJson(const {
        'id': 1,
        'name': 'X',
        'combined_credits': {
          'cast': [
            {'id': 1, 'media_type': 'movie', 'title': 'A', 'adult': true},
            {'id': 2, 'media_type': 'tv', 'name': 'B', 'adult': true},
            {'id': 3, 'media_type': 'movie', 'title': 'C', 'adult': false},
          ],
          'crew': [
            {
              'id': 4,
              'media_type': 'movie',
              'title': 'D',
              'job': 'Director',
              'adult': true,
            },
          ],
        },
      }),
    );

    expect(details.filmography.map((entry) => entry.ref.tmdbId), [3]);
  });
}
