import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import 'user_settings_providers.dart';

part 'legacy_user_prefs_migration.g.dart';

const _ownerKey = 'migration.user_settings.owner';
const _doneKey = 'migration.user_settings.done';

/// Legacy preferences were device-wide. Claim the current watchlist once so a
/// logout or failed Firestore write cannot pass it to a different account. The
/// legacy sort order becomes a device setting (`migrateLegacySort`, ADR-0020).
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

    final watchlistId = prefs.getString('current_watchlist');
    if (watchlistId == null || watchlistId.isEmpty) return;

    if (owner == null) {
      await _saveMigrationFlag(prefs, () => prefs.setString(_ownerKey, uid));
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

    await repository.importLegacy(currentWatchlistId: watchlistId);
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
