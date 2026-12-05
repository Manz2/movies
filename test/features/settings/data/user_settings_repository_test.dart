import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movies/features/settings/data/user_settings_repository.dart';
import 'package:movies/features/settings/domain/user_settings.dart';

void main() {
  test(
    'reads defaults and writes settings while preserving unrelated fields',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = UserSettingsRepository(firestore, 'a');
      final user = firestore.doc('users/a');
      expect(await repository.watch().first, const UserSettings());
      await user.set({'other': 42});
      await repository.setCurrentWatchlist('list');
      expect((await user.get()).data(), {
        'other': 42,
        'settings': {
          'defaultSort': 'added',
          'ascending': false,
          'currentWatchlistId': 'list',
        },
      });
      // The fake emits document updates only to references of the write's
      // type, and its transactions return before asynchronous writes finish.
      final sorted = user.snapshots().firstWhere((snapshot) {
        final settings = snapshot.data()?['settings'] as Map<String, dynamic>?;
        return settings?['defaultSort'] == 'voteAverage';
      });
      await repository.setSort(SortOption.voteAverage, ascending: true);
      await sorted;
      expect(
        await repository.watch().first,
        const UserSettings(
          defaultSort: SortOption.voteAverage,
          ascending: true,
          currentWatchlistId: 'list',
        ),
      );
      final cleared = user.snapshots().firstWhere((snapshot) {
        final settings = snapshot.data()?['settings'] as Map<String, dynamic>?;
        return settings?['currentWatchlistId'] == null;
      });
      await repository.setCurrentWatchlist(null);
      await cleared;
      await repository.importLegacy(
        sort: SortOption.title,
        ascending: false,
        currentWatchlistId: 'legacy',
      );
      expect(
        await repository.watch().first,
        const UserSettings(
          defaultSort: SortOption.voteAverage,
          ascending: true,
        ),
      );
    },
  );
}
