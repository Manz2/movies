import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../domain/user_settings.dart';
import 'user_settings_providers.dart';

part 'legacy_user_prefs_migration.g.dart';

const _ownerKey = 'migration.user_settings.owner';
const _doneKey = 'migration.user_settings.done';

/// Legacy preferences were device-wide. Claim them once so a logout or failed
/// Firestore write cannot pass them to a different account.
@riverpod
Future<void> legacyUserPrefsMigration(Ref ref) async {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return;
  final repository = ref.watch(userSettingsRepositoryProvider)!;

  try {
    final prefs = await SharedPreferences.getInstance();
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;
    if (prefs.getBool(_doneKey) == true) return;
    final owner = prefs.getString(_ownerKey);
    if (owner != null && owner != uid) return;

    final watchlist = prefs.getString('current_watchlist');
    final sort = switch (prefs.getString('default_sort_by')) {
      'Hinzugefügt' => SortOption.added,
      'Alphabetisch' => SortOption.title,
      'Dauer' => SortOption.runtime,
      'Public Rating' => SortOption.voteAverage,
      'Bewertung' => SortOption.privateRating,
      'Jahr' => SortOption.year,
      _ => null,
    };
    final legacyDirection = prefs.getBool('default_accending') ?? false;
    // The old sort used the opposite base order for titles.
    final ascending = switch (sort) {
      SortOption.title => legacyDirection,
      null => null,
      _ => !legacyDirection,
    };
    final watchlistId = watchlist == '' ? null : watchlist;
    if (sort == null && watchlistId == null) return;

    if (owner == null) {
      await _saveMigrationFlag(prefs, () => prefs.setString(_ownerKey, uid));
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

    await repository.importLegacy(
      sort: sort,
      ascending: ascending,
      currentWatchlistId: watchlistId,
    );
    await _saveMigrationFlag(prefs, () => prefs.setBool(_doneKey, true));
  } on Failure {
    rethrow;
  } on Object catch (error, stack) {
    Error.throwWithStackTrace(Failure.unexpected(error, stack), stack);
  }
}

Future<void> _saveMigrationFlag(
  SharedPreferences prefs,
  Future<bool> Function() save,
) async {
  try {
    if (!await save()) {
      throw StateError('Could not save Prefs migration state.');
    }
  } on Object {
    // The Legacy API mutates its cache before the platform write completes.
    await prefs.reload();
    rethrow;
  }
}
