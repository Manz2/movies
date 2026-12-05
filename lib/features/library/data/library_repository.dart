import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/firebase/firestore_converter.dart';
import '../../../core/firebase/firestore_operation.dart';
import '../domain/library_entry.dart';

class LibraryRepository {
  LibraryRepository(FirebaseFirestore firestore, String uid)
    : _raw = firestore.collection(FirestorePaths.library(uid)),
      _entries = typedCollection(
        firestore,
        FirestorePaths.library(uid),
        fromFirestore: _readEntry,
        toFirestore: _writeEntry,
      );

  final CollectionReference<Map<String, dynamic>> _raw;
  final CollectionReference<LibraryEntry> _entries;

  Stream<List<LibraryEntry>> watchAll() => firestoreStream(
    () => _entries.snapshots().map(
      (snapshot) => List.unmodifiable(snapshot.docs.map((doc) => doc.data())),
    ),
  );

  Stream<LibraryEntry?> watchEntry(MediaRef ref) => firestoreStream(
    () => _entries.doc(ref.key).snapshots().map((doc) => doc.data()),
  );

  /// Creates an entry or restores it after deletion (Undo).
  Future<void> put(LibraryEntry entry) =>
      firestoreCommand(() => _entries.doc(entry.ref.key).set(entry));

  Future<void> rate(MediaRef ref, double rating) => firestoreCommand(
    () => _raw.doc(ref.key).update({
      'privateRating': rating,
      'updatedAt': FieldValue.serverTimestamp(),
    }),
  );

  Future<void> updateSummary(MediaRef ref, TitleSummary summary) =>
      firestoreCommand(
        () => _raw.doc(ref.key).update({
          'summary': _writeSummary(summary),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  Future<void> delete(MediaRef ref) =>
      firestoreCommand(() => _entries.doc(ref.key).delete());
}

LibraryEntry _readEntry(String id, Map<String, dynamic> data) {
  final addedAt = (data['addedAt'] as Timestamp).toDate();
  return LibraryEntry(
    ref: MediaRef.parse(id),
    privateRating: (data['privateRating'] as num).toDouble(),
    addedAt: addedAt,
    // Pending server timestamps are null in local snapshots.
    updatedAt: readTimestamp(data['updatedAt']) ?? addedAt,
    summary: _readSummary(data['summary'] as Map<String, dynamic>),
  );
}

Map<String, Object?> _writeEntry(LibraryEntry entry) => {
  'type': entry.ref.type.name,
  'tmdbId': entry.ref.tmdbId,
  'privateRating': entry.privateRating,
  'addedAt': Timestamp.fromDate(entry.addedAt),
  'updatedAt': FieldValue.serverTimestamp(),
  'summary': _writeSummary(entry.summary),
};

TitleSummary _readSummary(Map<String, dynamic> data) => TitleSummary(
  title: data['title'] as String,
  posterPath: data['posterPath'] as String?,
  year: data['year'] as int?,
  runtimeMinutes: data['runtimeMinutes'] as int?,
  genreIds: List<int>.from(data['genreIds'] as List<Object?>? ?? const []),
  fsk: data['fsk'] as String?,
  voteAverage: (data['voteAverage'] as num?)?.toDouble() ?? 0,
  imdbId: data['imdbId'] as String?,
  tmdbFetchedAt: readTimestamp(data['tmdbFetchedAt']),
);

Map<String, Object?> _writeSummary(TitleSummary summary) => {
  'title': summary.title,
  'posterPath': ?summary.posterPath,
  'year': ?summary.year,
  'runtimeMinutes': ?summary.runtimeMinutes,
  'genreIds': summary.genreIds,
  'fsk': ?summary.fsk,
  'voteAverage': summary.voteAverage,
  'imdbId': ?summary.imdbId,
  if (summary.tmdbFetchedAt case final value?)
    'tmdbFetchedAt': Timestamp.fromDate(value),
};
