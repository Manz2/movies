import 'package:flutter_test/flutter_test.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';

import '../../../helpers/offline_firestore.dart';

void main() {
  test('writes complete settings without a server transaction and preserves other fields', () async {
    final firestore = OfflineFirestore();
    final repository = UserSettingsRepository(firestore, 'a');
    final user = firestore.doc('users/a');
    final defaults = await repository.watch().first;
    expect(defaults, const UserSettings());
    await user.set({'other': 42});
    await repository.setCurrentWatchlist('list', current: defaults);
    expect((await user.get()).data(), {
      'other': 42,
      'settings': {
        'defaultSort': 'added',
        'ascending': false,
        'currentWatchlistId': 'list',
      },
    });
    await repository.setSort(
      SortOption.voteAverage,
      ascending: true,
      current: await repository.watch().first,
    );
    expect(
      await repository.watch().first,
      const UserSettings(
        defaultSort: SortOption.voteAverage,
        ascending: true,
        currentWatchlistId: 'list',
      ),
    );
    await repository.setCurrentWatchlist(
      null,
      current: await repository.watch().first,
    );
    expect((await user.get()).data(), {
      'other': 42,
      'settings': {
        'defaultSort': 'voteAverage',
        'ascending': true,
        'currentWatchlistId': null,
      },
    });
    firestore.offline = false;
    await repository.importLegacy(
      sort: SortOption.title,
      ascending: false,
      currentWatchlistId: 'legacy',
    );
    expect(
      await repository.watch().first,
      const UserSettings(defaultSort: SortOption.voteAverage, ascending: true),
    );
  });
}
