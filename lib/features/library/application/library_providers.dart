import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/library_repository.dart';
import '../domain/library_entry.dart';

part 'library_providers.g.dart';

@riverpod
LibraryRepository? libraryRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return LibraryRepository(ref.watch(firestoreProvider), uid);
}

@riverpod
AsyncValue<List<LibraryEntry>> library(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData([]);
  return ref.watch(_libraryForUidProvider(uid));
}

@riverpod
Stream<List<LibraryEntry>> _libraryForUid(Ref ref, String uid) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(libraryRepositoryProvider)!.watchAll();
}

@riverpod
AsyncValue<LibraryEntry?> libraryEntry(Ref ref, MediaRef media) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData(null);
  return ref.watch(_libraryEntryForUidProvider(uid, media));
}

@riverpod
Stream<LibraryEntry?> _libraryEntryForUid(Ref ref, String uid, MediaRef media) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(libraryRepositoryProvider)!.watchEntry(media);
}

/// Invalidiert den aktiven Bibliotheks-Stream (z. B. für Retry nach Ladefehler).
void invalidateLibraryStream(Ref ref) {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  ref.invalidate(_libraryForUidProvider(uid));
}
