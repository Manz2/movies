import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../auth/application/auth_providers.dart';
import '../../settings/application/user_settings_providers.dart';
import '../../settings/domain/user_settings.dart';
import '../domain/library_entry.dart';
import 'library_providers.dart';

part 'library_actions.freezed.dart';
part 'library_actions.g.dart';

/// Rückgängig-Token, fest an die auslösende UID gebunden.
@freezed
abstract class PendingLibraryUndo with _$PendingLibraryUndo {
  const factory PendingLibraryUndo({
    required String uid,
    required LibraryEntry entry,
    required int id,
  }) = _PendingLibraryUndo;
}

/// Asynchroner Schreibfehler aus der Offline-Queue.
@freezed
abstract class LibraryCommandError with _$LibraryCommandError {
  const factory LibraryCommandError({
    required Failure failure,
    required int id,
  }) = _LibraryCommandError;
}

@freezed
abstract class LibraryActionsState with _$LibraryActionsState {
  const factory LibraryActionsState({
    PendingLibraryUndo? pendingUndo,
    LibraryCommandError? lastError,
    @Default(<MediaRef>{}) Set<MediaRef> pendingDeletionRefs,
  }) = _LibraryActionsState;
}

/// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
///
/// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
/// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
/// erfasst. Beim Abmelden oder UID-Wechsel werden offene Undo-Tokens und
/// ausstehende lokale Löschungen verworfen.
@riverpod
class LibraryActions extends _$LibraryActions {
  var _nextEventId = 0;

  @override
  LibraryActionsState build() {
    ref.watch(currentUidProvider);
    ref.listen(libraryProvider, (_, next) {
      final entries = next.value;
      if (entries == null || state.pendingDeletionRefs.isEmpty) return;
      final present = {for (final entry in entries) entry.ref};
      final stillPresent = state.pendingDeletionRefs.intersection(present);
      if (stillPresent.length != state.pendingDeletionRefs.length) {
        state = state.copyWith(pendingDeletionRefs: stillPresent);
      }
    });
    return const LibraryActionsState();
  }

  /// Startet den Bibliotheks-Stream nach einem Ladefehler neu.
  void retry() => invalidateLibraryStream(ref);

  /// Löscht [entry] über die Firestore-Offline-Queue, blendet die Zeile bis zum
  /// lokalen Stream-Snapshot sofort aus und stellt ein UID-gebundenes Undo
  /// bereit – auch bei noch offenem Schreib-Future.
  void deleteEntry(LibraryEntry entry) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return;

    final undo = PendingLibraryUndo(
      uid: uid,
      entry: entry,
      id: ++_nextEventId,
    );
    state = state.copyWith(
      pendingUndo: undo,
      pendingDeletionRefs: {...state.pendingDeletionRefs, entry.ref},
    );
    unawaited(
      _trackWrite(
        uid,
        () => repository.delete(entry.ref),
        rollbackDeletionRef: entry.ref,
        failedUndoId: undo.id,
      ),
    );
  }

  /// Stellt [undo] unter derselben `MediaRef.key` wieder her, sofern das
  /// ursprünglich auslösende Konto noch aktiv und das Token aktuell ist.
  void undoDelete(PendingLibraryUndo undo) {
    final activeUid = ref.read(currentUidProvider);
    final activeUndo = state.pendingUndo;
    if (activeUid == null || activeUid != undo.uid) return;
    if (activeUndo == null || activeUndo.id != undo.id) return;

    final repository = ref.read(libraryRepositoryProvider);
    if (repository == null) return;

    final nextPending = {...state.pendingDeletionRefs}..remove(undo.entry.ref);
    state = state.copyWith(
      pendingUndo: null,
      pendingDeletionRefs: nextPending,
    );
    unawaited(_trackWrite(activeUid, () => repository.put(undo.entry)));
  }

  void clearUndo(int undoId) {
    if (state.pendingUndo?.id != undoId) return;
    state = state.copyWith(pendingUndo: null);
  }

  /// Speichert die gewählte Sortierung offline-fähig in `users/{uid}.settings`.
  ///
  /// Startet keinen Schreibvorgang und liefert `false`, solange für das aktive
  /// Konto kein gültiger [UserSettings]-Snapshot vorliegt, damit bestehende
  /// Felder wie `currentWatchlistId` nicht überschrieben werden.
  bool saveDefaultSort(SortOption sort, {required bool ascending}) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(userSettingsRepositoryProvider);
    if (uid == null || repository == null) return false;

    final settings = ref.read(userSettingsProvider);
    if (settings case AsyncData(:final value)) {
      unawaited(
        _trackWrite(
          uid,
          () => repository.setSort(sort, ascending: ascending, current: value),
        ),
      );
      return true;
    }
    return false;
  }

  Future<void> _trackWrite(
    String uid,
    Future<void> Function() operation, {
    MediaRef? rollbackDeletionRef,
    int? failedUndoId,
  }) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await operation();
    } on Failure catch (failure) {
      _reportFailure(
        uid,
        failure,
        logger,
        rollbackDeletionRef: rollbackDeletionRef,
        failedUndoId: failedUndoId,
      );
    } on Object catch (error, stack) {
      _reportFailure(
        uid,
        Failure.unexpected(error, stack),
        logger,
        rollbackDeletionRef: rollbackDeletionRef,
        failedUndoId: failedUndoId,
      );
    }
  }

  void _reportFailure(
    String uid,
    Failure failure,
    AppLogger logger, {
    MediaRef? rollbackDeletionRef,
    int? failedUndoId,
  }) {
    switch (failure) {
      case UnexpectedFailure(:final error, :final stackTrace):
        logger.error(
          'Bibliothek-Schreibvorgang fehlgeschlagen',
          error,
          stackTrace,
        );
      case _:
        logger.warning('Bibliothek-Schreibvorgang fehlgeschlagen: $failure');
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;

    var nextPending = state.pendingDeletionRefs;
    if (rollbackDeletionRef != null &&
        nextPending.contains(rollbackDeletionRef)) {
      nextPending = {...nextPending}..remove(rollbackDeletionRef);
    }
    final nextUndo =
        failedUndoId != null && state.pendingUndo?.id == failedUndoId
            ? null
            : state.pendingUndo;
    state = state.copyWith(
      pendingUndo: nextUndo,
      pendingDeletionRefs: nextPending,
      lastError: LibraryCommandError(failure: failure, id: ++_nextEventId),
    );
  }
}
