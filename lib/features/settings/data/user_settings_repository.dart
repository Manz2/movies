import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/user_settings.dart';

class UserSettingsRepository {
  UserSettingsRepository(this._firestore, String uid)
    : _user = typedDocument(
        _firestore,
        FirestorePaths.user(uid),
        fromFirestore: _readSettings,
        toFirestore: _writeSettings,
      ),
      _raw = _firestore.doc(FirestorePaths.user(uid));

  final FirebaseFirestore _firestore;
  final DocumentReference<UserSettings> _user;
  final DocumentReference<Map<String, dynamic>> _raw;

  Stream<UserSettings> watch() => firestoreStream(
    () => _user.snapshots().map((doc) => doc.data() ?? const UserSettings()),
  );

  /// Pass the latest locally visible settings for this user.
  Future<void> setSort(
    SortOption sort, {
    required bool ascending,
    required UserSettings current,
  }) => _save(current.copyWith(defaultSort: sort, ascending: ascending));

  /// Pass the latest locally visible settings for this user.
  Future<void> setCurrentWatchlist(
    String? id, {
    required UserSettings current,
  }) => _save(current.copyWith(currentWatchlistId: id));

  Future<void> _save(UserSettings settings) =>
      firestoreCommand(() => _user.set(settings, SetOptions(merge: true)));

  /// Fills only missing fields, including when another device writes settings
  /// while the transaction is in progress.
  Future<void> importLegacy({
    SortOption? sort,
    bool? ascending,
    String? currentWatchlistId,
  }) => firestoreCommand(
    () => _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(_raw);
      final existing = _settingsMap(snapshot.data());
      final patch = {
        if (sort != null && !existing.containsKey('defaultSort'))
          'defaultSort': sort.name,
        if (ascending != null && !existing.containsKey('ascending'))
          'ascending': ascending,
        if (currentWatchlistId != null &&
            !existing.containsKey('currentWatchlistId'))
          'currentWatchlistId': currentWatchlistId,
      };
      if (patch.isEmpty) return;
      final data = {
        'settings': {
          ...existing,
          if (!existing.containsKey('defaultSort'))
            'defaultSort': const UserSettings().defaultSort.name,
          if (!existing.containsKey('ascending'))
            'ascending': const UserSettings().ascending,
          ...patch,
        },
      };
      if (snapshot.exists) {
        transaction.update(_raw, data);
      } else {
        transaction.set(_raw, data);
      }
    }),
  );
}

Map<String, dynamic> _settingsMap(Map<String, dynamic>? data) =>
    data?['settings'] as Map<String, dynamic>? ?? const {};

UserSettings _readSettings(String _, Map<String, dynamic> data) {
  final settings = _settingsMap(data);
  return UserSettings(
    defaultSort: SortOption.values.firstWhere(
      (sort) => sort.name == settings['defaultSort'],
      orElse: () => SortOption.added,
    ),
    ascending: settings['ascending'] as bool? ?? false,
    currentWatchlistId: settings['currentWatchlistId'] as String?,
  );
}

Map<String, Object?> _writeSettings(UserSettings settings) => {
  'settings': {
    'defaultSort': settings.defaultSort.name,
    'ascending': settings.ascending,
    'currentWatchlistId': settings.currentWatchlistId,
  },
};
