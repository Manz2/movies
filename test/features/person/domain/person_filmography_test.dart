import 'package:flutter_test/flutter_test.dart';
import 'package:movies/core/domain/media_ref.dart';
import 'package:movies/core/domain/person.dart';
import 'package:movies/features/person/domain/person_filmography.dart';

void main() {
  const refA = MediaRef(type: MediaType.movie, tmdbId: 1);
  const refB = MediaRef(type: MediaType.tv, tmdbId: 2);
  const refC = MediaRef(type: MediaType.movie, tmdbId: 3);

  const creditA = PersonFilmographyEntry(ref: refA, title: 'A', year: 2022);
  const creditB = PersonFilmographyEntry(ref: refB, title: 'B', year: 2020);
  const creditC = PersonFilmographyEntry(ref: refC, title: 'C', year: 2018);

  group('buildPersonFilmography', () {
    test(
      'sortiert Bibliothekstitel stabil voran ohne Eingabeliste zu mutieren',
      () {
        final source = List<PersonFilmographyEntry>.unmodifiable([
          creditA,
          creditB,
          creditC,
        ]);

        final result = buildPersonFilmography(source, {refC, refB});

        expect(result.map((item) => item.credit.ref).toList(), [
          refB,
          refC,
          refA,
        ]);
        expect(result.map((item) => item.inLibrary).toList(), [
          true,
          true,
          false,
        ]);
        expect(source.map((entry) => entry.ref).toList(), [refA, refB, refC]);
      },
    );
  });

  group('calculateAge', () {
    test('berücksichtigt Geburtstag vor, am und nach dem Stichtag', () {
      final birthday = DateTime.utc(1958, 8, 25);
      expect(calculateAge(birthday, DateTime.utc(2026, 8, 24)), 67);
      expect(calculateAge(birthday, DateTime.utc(2026, 8, 25)), 68);
      expect(calculateAge(birthday, DateTime.utc(2026, 12, 5)), 68);
      expect(calculateAge(birthday, DateTime.utc(1950, 1, 1)), isNull);
    });
  });
}
