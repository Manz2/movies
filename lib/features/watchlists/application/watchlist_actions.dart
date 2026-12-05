import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/time/clock_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../settings/application/user_settings_providers.dart';
import '../../settings/domain/user_settings.dart';
import '../data/watchlist_repository.dart';
import '../domain/watchlist.dart';
import 'watchlist_providers.dart';

part 'watchlist_actions.freezed.dart';
part 'watchlist_actions.g.dart';

/// Eindeutiger Schlüssel für ein lokal ausgeblendetes Watchlist-Item.
@freezed
abstract class WatchlistItemKey with _$WatchlistItemKey {
  const factory WatchlistItemKey({
    required String watchlistId,
    required MediaRef ref,
  }) = _WatchlistItemKey;
}

/// Rückgängig-Token für ein entferntes Watchlist-Item, fest an die UID gebunden.
@freezed
abstract class PendingWatchlistItemUndo with _$PendingWatchlistItemUndo {
  const factory PendingWatchlistItemUndo({
    required String uid,
    required String watchlistId,
    required WatchlistItem item,
    required int id,
  }) = _PendingWatchlistItemUndo;
}

/// UID-gebundenes Undo für eine gelöschte Liste.
@freezed
abstract class PendingWatchlistDeleteUndo with _$PendingWatchlistDeleteUndo {
  const factory PendingWatchlistDeleteUndo({
    required String uid,
    required Watchlist watchlist,
    required List<WatchlistItem> items,
    required bool wasCurrent,
    required int id,
  }) = _PendingWatchlistDeleteUndo;
}

/// Asynchroner Schreibfehler aus der Offline-Queue.
@freezed
abstract class WatchlistCommandError with _$WatchlistCommandError {
  const factory WatchlistCommandError({
    required Failure failure,
    required int id,
  }) = _WatchlistCommandError;
}

@freezed
abstract class WatchlistActionsState with _$WatchlistActionsState {
  const factory WatchlistActionsState({
    String? selectedWatchlistId,
    PendingWatchlistItemUndo? pendingUndo,
    PendingWatchlistDeleteUndo? pendingDeleteUndo,
    WatchlistCommandError? lastError,
    @Default(<String>{}) Set<String> pendingDeletedWatchlistIds,
    @Default(<WatchlistItemKey>{}) Set<WatchlistItemKey> pendingRemovedItems,
  }) = _WatchlistActionsState;
}

/// Sichtbare, deterministisch sortierte Watchlists des aktiven Kontos.
///
/// Blendet lokal gelöschte Listen bis zum nächsten Firestore-Snapshot aus.
@riverpod
AsyncValue<List<Watchlist>> visibleWatchlists(Ref ref) {
  final raw = ref.watch(watchlistsProvider);
  final pendingDeleted = ref.watch(
    watchlistActionsProvider.select((s) => s.pendingDeletedWatchlistIds),
  );
  return raw.whenData((lists) {
    final visible = [
      for (final list in lists)
        if (!pendingDeleted.contains(list.id)) list,
    ]..sort(_compareWatchlists);
    return List<Watchlist>.unmodifiable(visible);
  });
}

/// Leitet die aktive Watchlist ab.
///
/// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
/// `/watchlists/:id`) → `currentWatchlistId` aus [userSettingsProvider] →
/// erste vorhandene Watchlist.
@riverpod
AsyncValue<Watchlist?> activeWatchlist(Ref ref, {String? requestedId}) {
  final listsAsync = ref.watch(visibleWatchlistsProvider);
  final selectedId = ref.watch(
    watchlistActionsProvider.select((s) => s.selectedWatchlistId),
  );
  final savedId = ref.watch(
    userSettingsProvider.select((s) => s.value?.currentWatchlistId),
  );

  return listsAsync.whenData((lists) {
    if (lists.isEmpty) return null;
    for (final candidate in [selectedId, requestedId, savedId]) {
      if (candidate == null || candidate.isEmpty) continue;
      for (final list in lists) {
        if (list.id == candidate) return list;
      }
    }
    return lists.first;
  });
}

/// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
///
/// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.
@riverpod
AsyncValue<List<WatchlistItem>> visibleWatchlistItems(
  Ref ref,
  String watchlistId,
) {
  final raw = ref.watch(watchlistItemsProvider(watchlistId));
  final pendingRemoved = ref.watch(
    watchlistActionsProvider.select((s) => s.pendingRemovedItems),
  );
  return raw.whenData(
    (items) => _visibleItems(watchlistId, items, pendingRemoved),
  );
}

List<WatchlistItem> _visibleItems(
  String watchlistId,
  List<WatchlistItem> items,
  Set<WatchlistItemKey> pendingRemoved,
) => List.unmodifiable(
  <WatchlistItem>[
    for (final item in items)
      if (!pendingRemoved.contains(
        WatchlistItemKey(watchlistId: watchlistId, ref: item.ref),
      ))
        item,
  ]..sort(_compareItems),
);

/// Schreibaktionen für Watchlists (Auswahl, Anlegen, Umbenennen, Löschen,
/// Item-Entfernen mit UID-gebundenem Undo, Retry).
///
/// Alle Firestore-Schreibvorgänge blockieren weder UI noch Dialoge (ADR-0016).
/// Asynchrone Fehler werden als [Failure] gemeldet und nur angezeigt, solange
/// dieselbe UID aktiv ist.
@riverpod
class WatchlistActions extends _$WatchlistActions {
  var _nextEventId = 0;
  final List<String> _pendingCreatedNames = <String>[];
  Completer<bool>? _deleteCleanup;

  @override
  WatchlistActionsState build() {
    ref.watch(currentUidProvider);
    _pendingCreatedNames.clear();
    ref.onDispose(() => _finishDeleteUndo(cleanUp: true));

    ref.listen(watchlistsProvider, (previous, next) {
      final lists = next.value;
      if (lists == null) return;

      final presentIds = {for (final list in lists) list.id};
      if (state.pendingDeletedWatchlistIds.isNotEmpty) {
        final stillPresent = state.pendingDeletedWatchlistIds.intersection(
          presentIds,
        );
        if (stillPresent.length != state.pendingDeletedWatchlistIds.length) {
          state = state.copyWith(pendingDeletedWatchlistIds: stillPresent);
        }
      }

      if (_pendingCreatedNames.isNotEmpty) {
        final previousIds = {
          for (final list in previous?.value ?? const <Watchlist>[]) list.id,
        };
        for (final list in lists) {
          if (!previousIds.contains(list.id)) {
            final index = _pendingCreatedNames.indexOf(list.name);
            if (index != -1) {
              _pendingCreatedNames.removeAt(index);
              selectWatchlist(list.id);
              break;
            }
          }
        }
      }
    });

    return const WatchlistActionsState();
  }

  /// Startet den Watchlists-Stream nach einem Ladefehler neu.
  void retryWatchlists() => invalidateWatchlistsStream(ref);

  /// Startet den Item-Stream einer Watchlist nach einem Ladefehler neu.
  void retryItems(String watchlistId) =>
      invalidateWatchlistItemsStream(ref, watchlistId);

  /// Setzt die lokal gewählte Watchlist zurück (z. B. bei neuem Deep-Link).
  void clearLocalSelection() {
    if (state.selectedWatchlistId == null) return;
    state = state.copyWith(selectedWatchlistId: null);
  }

  /// Wählt [watchlistId] sofort lokal aus und speichert sie offline-fähig in
  /// `users/{uid}.settings`, sofern ein [UserSettings]-Snapshot geladen ist.
  void selectWatchlist(String watchlistId) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    state = state.copyWith(selectedWatchlistId: watchlistId);
    _persistCurrentWatchlist(uid, watchlistId);
  }

  /// Legt eine neue Watchlist mit getrimmtem [name] an und wählt sie aus.
  ///
  /// Gibt `false` zurück, wenn der Name nach Trimmen leer ist oder kein Konto
  /// aktiv ist. Wartet nicht auf die Server-Bestätigung (ADR-0016).
  bool createWatchlist(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return false;

    final createdAt = ref.read(clockProvider).now();
    _pendingCreatedNames.add(trimmed);
    unawaited(_createWatchlist(uid, repository, trimmed, createdAt));
    return true;
  }

  /// Benennt die Watchlist [watchlistId] mit getrimmtem [name] um.
  bool renameWatchlist(String watchlistId, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return false;

    unawaited(_trackWrite(uid, () => repository.rename(watchlistId, trimmed)));
    return true;
  }

  /// Löscht [watchlist] und rückt `currentWatchlistId` auf die nächste
  /// verbleibende Liste nach (oder `null`, falls keine mehr existiert).
  void deleteWatchlist(Watchlist watchlist, {String? activeWatchlistId}) {
    _deleteWatchlist(watchlist, activeWatchlistId: activeWatchlistId);
  }

  /// Löscht die Liste und bietet sofort ein Undo an, auch offline.
  void deleteWatchlistWithUndo(Watchlist watchlist) {
    _deleteWatchlist(
      watchlist,
      activeWatchlistId: watchlist.id,
      undoable: true,
    );
  }

  void _deleteWatchlist(
    Watchlist watchlist, {
    String? activeWatchlistId,
    bool undoable = false,
  }) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return;
    if (state.pendingDeletedWatchlistIds.contains(watchlist.id)) return;

    final rawLists = ref.read(watchlistsProvider).value ?? const <Watchlist>[];
    final nextDeleted = {...state.pendingDeletedWatchlistIds, watchlist.id};
    final remaining = [
      for (final list in rawLists)
        if (!nextDeleted.contains(list.id)) list,
    ]..sort(_compareWatchlists);
    final nextId = remaining.isEmpty ? null : remaining.first.id;
    final savedId = ref.read(userSettingsProvider).value?.currentWatchlistId;
    final wasActive =
        state.selectedWatchlistId == watchlist.id ||
        activeWatchlistId == watchlist.id ||
        savedId == watchlist.id;

    final nextUndo = undoable || state.pendingUndo?.watchlistId == watchlist.id
        ? null
        : state.pendingUndo;
    final undo = undoable
        ? PendingWatchlistDeleteUndo(
            uid: uid,
            watchlist: watchlist,
            items: _visibleItems(
              watchlist.id,
              ref.read(watchlistItemsProvider(watchlist.id)).value ?? const [],
              state.pendingRemovedItems,
            ),
            wasCurrent: wasActive,
            id: ++_nextEventId,
          )
        : null;
    final cleanup = undo == null ? null : Completer<bool>();
    if (cleanup != null) {
      _finishDeleteUndo(cleanUp: true);
      _deleteCleanup = cleanup;
    }

    state = state.copyWith(
      selectedWatchlistId: wasActive ? nextId : state.selectedWatchlistId,
      pendingUndo: nextUndo,
      pendingDeleteUndo: undo ?? state.pendingDeleteUndo,
      pendingDeletedWatchlistIds: nextDeleted,
    );

    if (wasActive) {
      _persistCurrentWatchlist(uid, nextId, force: undoable);
    }

    unawaited(
      _trackWrite(
        uid,
        () => undo == null || cleanup == null
            ? repository.delete(watchlist.id)
            : repository.deleteWithUndo(
                watchlist.id,
                undo.items,
                cleanUp: cleanup.future,
              ),
        rollbackDeletedWatchlistId: watchlist.id,
        failedUndoId: undo?.id,
      ),
    );
  }

  /// Stellt dieselbe Liste und ihre Einträge über die Offline-Queue wieder her.
  void undoDeleteWatchlist(PendingWatchlistDeleteUndo undo) {
    if (ref.read(currentUidProvider) != undo.uid ||
        state.pendingDeleteUndo?.id != undo.id) {
      return;
    }
    final repository = ref.read(watchlistRepositoryProvider);
    if (repository == null) return;

    final container = ref.container;
    _finishDeleteUndo(cleanUp: false);
    final id = undo.watchlist.id;
    state = state.copyWith(
      pendingDeleteUndo: null,
      pendingDeletedWatchlistIds: {...state.pendingDeletedWatchlistIds}
        ..remove(id),
      selectedWatchlistId: undo.wasCurrent ? id : state.selectedWatchlistId,
    );
    unawaited(
      _trackWrite(
        undo.uid,
        () => repository.restore(
          undo.watchlist,
          undo.items,
          canStart: () => container.read(currentUidProvider) == undo.uid,
        ),
      ),
    );
    if (undo.wasCurrent) _persistCurrentWatchlist(undo.uid, id, force: true);
  }

  /// Entfernt [item] aus [watchlistId] über die Offline-Queue, blendet die
  /// Zeile sofort aus und stellt ein UID-gebundenes Undo bereit.
  void removeItem(String watchlistId, WatchlistItem item) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(watchlistRepositoryProvider);
    if (uid == null || repository == null) return;

    final key = WatchlistItemKey(watchlistId: watchlistId, ref: item.ref);
    final undo = PendingWatchlistItemUndo(
      uid: uid,
      watchlistId: watchlistId,
      item: item,
      id: ++_nextEventId,
    );
    _finishDeleteUndo(cleanUp: true);
    state = state.copyWith(
      pendingUndo: undo,
      pendingDeleteUndo: null,
      pendingRemovedItems: {...state.pendingRemovedItems, key},
    );
    unawaited(
      _trackWrite(
        uid,
        () => repository.removeItem(watchlistId, item.ref),
        rollbackRemovedItem: key,
        failedUndoId: undo.id,
      ),
    );
  }

  /// Stellt [undo] per `putItem` wieder her, sofern Konto und Token noch
  /// aktuell sind.
  void undoRemoveItem(PendingWatchlistItemUndo undo) {
    final activeUid = ref.read(currentUidProvider);
    final activeUndo = state.pendingUndo;
    if (activeUid == null || activeUid != undo.uid) return;
    if (activeUndo == null || activeUndo.id != undo.id) return;

    final repository = ref.read(watchlistRepositoryProvider);
    if (repository == null) return;

    final key = WatchlistItemKey(
      watchlistId: undo.watchlistId,
      ref: undo.item.ref,
    );
    final nextRemoved = {...state.pendingRemovedItems}..remove(key);
    state = state.copyWith(pendingUndo: null, pendingRemovedItems: nextRemoved);
    unawaited(
      _trackWrite(
        activeUid,
        () => repository.putItem(undo.watchlistId, undo.item),
      ),
    );
  }

  void clearUndo(int undoId) {
    if (state.pendingUndo?.id == undoId) {
      state = state.copyWith(pendingUndo: null);
    } else if (state.pendingDeleteUndo?.id == undoId) {
      _finishDeleteUndo(cleanUp: true);
      state = state.copyWith(pendingDeleteUndo: null);
    }
  }

  void _finishDeleteUndo({required bool cleanUp}) {
    _deleteCleanup?.complete(cleanUp);
    _deleteCleanup = null;
  }

  void _persistCurrentWatchlist(
    String uid,
    String? watchlistId, {
    bool force = false,
  }) {
    final settingsRepo = ref.read(userSettingsRepositoryProvider);
    if (settingsRepo == null) return;
    final settings = ref.read(userSettingsProvider);
    if (!force &&
        (settings is! AsyncData ||
            settings.value?.currentWatchlistId == watchlistId)) {
      return;
    }
    final current = settings.value ?? const UserSettings();
    unawaited(
      _trackWrite(
        uid,
        () => settingsRepo.setCurrentWatchlist(watchlistId, current: current),
      ),
    );
  }

  Future<void> _createWatchlist(
    String uid,
    WatchlistRepository repository,
    String name,
    DateTime createdAt,
  ) async {
    final logger = ref.read(appLoggerProvider);
    try {
      final created = await repository.create(name, createdAt);
      _pendingCreatedNames.remove(name);
      if (!ref.mounted || ref.read(currentUidProvider) != uid) return;
      selectWatchlist(created.id);
    } on Failure catch (failure) {
      _pendingCreatedNames.remove(name);
      _reportFailure(uid, failure, logger);
    } on Object catch (error, stack) {
      _pendingCreatedNames.remove(name);
      _reportFailure(uid, Failure.unexpected(error, stack), logger);
    }
  }

  Future<void> _trackWrite(
    String uid,
    Future<void> Function() operation, {
    String? rollbackDeletedWatchlistId,
    WatchlistItemKey? rollbackRemovedItem,
    int? failedUndoId,
  }) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await operation();
      if (rollbackRemovedItem != null &&
          ref.mounted &&
          ref.read(currentUidProvider) == uid &&
          state.pendingRemovedItems.contains(rollbackRemovedItem)) {
        final items = ref
            .read(watchlistItemsProvider(rollbackRemovedItem.watchlistId))
            .value;
        final stillInStream =
            items?.any((item) => item.ref == rollbackRemovedItem.ref) ?? false;
        if (!stillInStream) {
          final nextRemoved = {...state.pendingRemovedItems}
            ..remove(rollbackRemovedItem);
          state = state.copyWith(pendingRemovedItems: nextRemoved);
        }
      }
    } on Failure catch (failure) {
      _reportFailure(
        uid,
        failure,
        logger,
        rollbackDeletedWatchlistId: rollbackDeletedWatchlistId,
        rollbackRemovedItem: rollbackRemovedItem,
        failedUndoId: failedUndoId,
      );
    } on Object catch (error, stack) {
      _reportFailure(
        uid,
        Failure.unexpected(error, stack),
        logger,
        rollbackDeletedWatchlistId: rollbackDeletedWatchlistId,
        rollbackRemovedItem: rollbackRemovedItem,
        failedUndoId: failedUndoId,
      );
    }
  }

  void _reportFailure(
    String uid,
    Failure failure,
    AppLogger logger, {
    String? rollbackDeletedWatchlistId,
    WatchlistItemKey? rollbackRemovedItem,
    int? failedUndoId,
  }) {
    switch (failure) {
      case UnexpectedFailure(:final error, :final stackTrace):
        logger.error(
          'Watchlist-Schreibvorgang fehlgeschlagen',
          error,
          stackTrace,
        );
      case _:
        logger.warning('Watchlist-Schreibvorgang fehlgeschlagen: $failure');
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

    var nextDeleted = state.pendingDeletedWatchlistIds;
    if (rollbackDeletedWatchlistId != null &&
        nextDeleted.contains(rollbackDeletedWatchlistId)) {
      nextDeleted = {...nextDeleted}..remove(rollbackDeletedWatchlistId);
    }

    var nextRemoved = state.pendingRemovedItems;
    if (rollbackRemovedItem != null &&
        nextRemoved.contains(rollbackRemovedItem)) {
      nextRemoved = {...nextRemoved}..remove(rollbackRemovedItem);
    }

    final nextUndo =
        failedUndoId != null && state.pendingUndo?.id == failedUndoId
        ? null
        : state.pendingUndo;
    final deleteUndo = state.pendingDeleteUndo;
    final deleteUndoFailed =
        deleteUndo != null && deleteUndo.id == failedUndoId;
    if (deleteUndoFailed) _finishDeleteUndo(cleanUp: false);

    state = state.copyWith(
      pendingUndo: nextUndo,
      pendingDeleteUndo: deleteUndoFailed ? null : deleteUndo,
      pendingDeletedWatchlistIds: nextDeleted,
      pendingRemovedItems: nextRemoved,
      lastError: WatchlistCommandError(failure: failure, id: ++_nextEventId),
    );
  }
}

int _compareWatchlists(Watchlist a, Watchlist b) {
  final byDate = a.createdAt.compareTo(b.createdAt);
  if (byDate != 0) return byDate;
  return a.id.compareTo(b.id);
}

int _compareItems(WatchlistItem a, WatchlistItem b) {
  final byDate = b.addedAt.compareTo(a.addedAt);
  if (byDate != 0) return byDate;
  return a.ref.key.compareTo(b.ref.key);
}
