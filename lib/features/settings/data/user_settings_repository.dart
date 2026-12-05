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

  Future<void> setSort(SortOption sort, {required bool ascending}) =>
      _update((_) => {'defaultSort': sort.name, 'ascending': ascending});

  Future<void> setCurrentWatchlist(String? id) =>
      _update((_) => {'currentWatchlistId': id});

  /// Fills only missing fields, including when another device writes settings
  /// while the transaction is in progress.
  Future<void> importLegacy({
    SortOption? sort,
    bool? ascending,
    String? currentWatchlistId,
  }) => _update(
    (existing) => {
      if (sort != null && !existing.containsKey('defaultSort'))
        'defaultSort': sort.name,
      if (ascending != null && !existing.containsKey('ascending'))
        'ascending': ascending,
      if (currentWatchlistId != null &&
          !existing.containsKey('currentWatchlistId'))
        'currentWatchlistId': currentWatchlistId,
    },
  );

  Future<void> _update(
    Map<String, Object?> Function(Map<String, dynamic>) changes,
  ) => firestoreCommand(
    () => _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(_raw);
      final existing = _settingsMap(snapshot.data());
      final patch = changes(existing);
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
