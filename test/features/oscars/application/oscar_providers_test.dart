import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/features/oscars/application/oscar_providers.dart';
import 'package:movies/features/oscars/domain/oscar_wins.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OscarWins domain', () {
    test(
      'returns 0 for null, empty, or unknown imdbId and exact count for known',
      () {
        final wins = OscarWins.parseJson('{"tt0096895":1,"tt0120338":11}');

        expect(wins.length, 2);
        expect(wins.winsFor('tt0096895'), 1);
        expect(wins.winsFor('tt0120338'), 11);
        expect(wins.winsFor('tt9999999'), 0);
        expect(wins.winsFor(''), 0);
        expect(wins.winsFor(null), 0);
      },
    );

    test('throws FormatException on non-object JSON', () {
      expect(() => OscarWins.parseJson('[1,2,3]'), throwsFormatException);
    });
  });

  group('oscarWinsProvider', () {
    test(
      'loads real assets/data/oscar_wins.json lazily and performs O(1) lookup',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final wins = await container.read(oscarWinsProvider.future);
        expect(wins.length, greaterThan(1000));
        expect(wins.winsFor('tt0096895'), 1);
        expect(wins.winsFor('tt0120338'), 11);
        expect(wins.winsFor('tt0000000'), 0);
        expect(wins.winsFor(null), 0);
      },
    );

    test('keeps loaded map alive and parses JSON only once', () async {
      var loadCalls = 0;
      final container = ProviderContainer(
        overrides: [
          oscarWinsJsonProvider.overrideWith((ref) async {
            loadCalls++;
            return '{"tt0096895":1,"tt0167260":11}';
          }),
        ],
      );
      addTearDown(container.dispose);

      final first = await container.read(oscarWinsProvider.future);
      final second = await container.read(oscarWinsProvider.future);

      expect(identical(first, second), isTrue);
      expect(loadCalls, 1);
      expect(container.read(oscarWinsForImdbProvider('tt0167260')).value, 11);
      expect(container.read(oscarWinsForImdbProvider('tt0000001')).value, 0);
      expect(container.read(oscarWinsForImdbProvider(null)).value, 0);
    });
  });
}
