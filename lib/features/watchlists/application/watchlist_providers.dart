import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/firebase/firebase_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../data/watchlist_repository.dart';
import '../domain/watchlist.dart';

part 'watchlist_providers.g.dart';

@riverpod
WatchlistRepository? watchlistRepository(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return null;
  return WatchlistRepository(ref.watch(firestoreProvider), uid);
}

@riverpod
AsyncValue<List<Watchlist>> watchlists(Ref ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData([]);
  return ref.watch(_watchlistsForUidProvider(uid));
}

@riverpod
Stream<List<Watchlist>> _watchlistsForUid(Ref ref, String uid) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(watchlistRepositoryProvider)!.watchAll();
}

@riverpod
AsyncValue<List<WatchlistItem>> watchlistItems(Ref ref, String watchlistId) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return const AsyncData([]);
  return ref.watch(_watchlistItemsForUidProvider(uid, watchlistId));
}

@riverpod
Stream<List<WatchlistItem>> _watchlistItemsForUid(
  Ref ref,
  String uid,
  String watchlistId,
) {
  if (uid != ref.watch(currentUidProvider)) return const Stream.empty();
  return ref.watch(watchlistRepositoryProvider)!.watchItems(watchlistId);
}

/// Invalidiert den Watchlists-Stream des aktiven Kontos (z. B. für Retry).
void invalidateWatchlistsStream(Ref ref) {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  ref.invalidate(_watchlistsForUidProvider(uid));
}

/// Invalidiert den Item-Stream einer Watchlist (z. B. für Retry).
void invalidateWatchlistItemsStream(Ref ref, String watchlistId) {
  final uid = ref.read(currentUidProvider);
  if (uid == null) return;
  ref.invalidate(_watchlistItemsForUidProvider(uid, watchlistId));
}
