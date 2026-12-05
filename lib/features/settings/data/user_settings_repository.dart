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
  ///
  /// Merges into the document, so the former fields `defaultSort` and
  /// `ascending` stay untouched (ADR-0020).
  Future<void> setCurrentWatchlist(
    String? id, {
    required UserSettings current,
  }) => firestoreCommand(
    () => _user.set(
      current.copyWith(currentWatchlistId: id),
      SetOptions(merge: true),
    ),
  );

  /// Fills `currentWatchlistId` only if it is missing, including when another
  /// device writes settings while the transaction is in progress.
  Future<void> importLegacy({required String currentWatchlistId}) =>
      firestoreCommand(
        () => _firestore.runTransaction((transaction) async {
          final snapshot = await transaction.get(_raw);
          final existing = _settingsMap(snapshot.data());
          if (existing.containsKey('currentWatchlistId')) return;
          final data = {
            'settings': {...existing, 'currentWatchlistId': currentWatchlistId},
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

UserSettings _readSettings(String _, Map<String, dynamic> data) => UserSettings(
  currentWatchlistId: _settingsMap(data)['currentWatchlistId'] as String?,
);

Map<String, Object?> _writeSettings(UserSettings settings) => {
  'settings': {'currentWatchlistId': settings.currentWatchlistId},
};
