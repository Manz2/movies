import 'package:flutter_test/flutter_test.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';

import '../../../helpers/offline_firestore.dart';

void main() {
  test('writes the current watchlist without a server transaction and preserves other fields', () async {
    final firestore = OfflineFirestore();
    final repository = UserSettingsRepository(firestore, 'a');
    final user = firestore.doc('users/a');
    final defaults = await repository.watch().first;
    expect(defaults, const UserSettings());
    await user.set({'other': 42});
    await repository.setCurrentWatchlist('list', current: defaults);
    expect((await user.get()).data(), {
      'other': 42,
      'settings': {'currentWatchlistId': 'list'},
    });

    // Documents written before ADR-0020 keep their sort fields.
    await user.set({
      'settings': {'defaultSort': 'year', 'ascending': true},
    });
    await repository.setCurrentWatchlist(
      'next',
      current: await repository.watch().first,
    );
    expect((await user.get()).data(), {
      'settings': {
        'defaultSort': 'year',
        'ascending': true,
        'currentWatchlistId': 'next',
      },
    });

    // The legacy import never overwrites an existing field.
    firestore.offline = false;
    await repository.importLegacy(currentWatchlistId: 'legacy');
    expect(
      await repository.watch().first,
      const UserSettings(currentWatchlistId: 'next'),
    );
  });
}
