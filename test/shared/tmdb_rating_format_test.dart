import 'package:flutter_test/flutter_test.dart';
import 'package:movies/shared/tmdb_rating_format.dart';

void main() {
  test('scales and rounds a TMDB rating for display', () {
    expect(formatTmdbRating(0), '0');
    expect(formatTmdbRating(7.85), '79');
    expect(formatTmdbRating(7.84), '78');
    expect(formatTmdbRating(10), '100');
  });
}
