import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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
  }) = _LibraryActionsState;
}

/// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
///
/// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
/// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
/// erfasst. Beim Abmelden oder UID-Wechsel wird jedes offene Undo verworfen.
@riverpod
class LibraryActions extends _$LibraryActions {
  var _nextEventId = 0;

  @override
  LibraryActionsState build() {
    ref.watch(currentUidProvider);
    return const LibraryActionsState();
  }

  /// Startet den Bibliotheks-Stream nach einem Ladefehler neu.
  void retry() => invalidateLibraryStream(ref);

  /// Löscht [entry] über die Firestore-Offline-Queue und stellt sofort ein
  /// UID-gebundenes Undo bereit – auch bei noch offenem Schreib-Future.
  void deleteEntry(LibraryEntry entry) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(libraryRepositoryProvider);
    if (uid == null || repository == null) return;

    final undo = PendingLibraryUndo(
      uid: uid,
      entry: entry,
      id: ++_nextEventId,
    );
    state = state.copyWith(pendingUndo: undo);
    unawaited(_trackWrite(uid, () => repository.delete(entry.ref)));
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

    state = state.copyWith(pendingUndo: null);
    unawaited(_trackWrite(activeUid, () => repository.put(undo.entry)));
  }

  void clearUndo(int undoId) {
    if (state.pendingUndo?.id != undoId) return;
    state = state.copyWith(pendingUndo: null);
  }

  /// Speichert die gewählte Sortierung offline-fähig in `users/{uid}.settings`.
  void saveDefaultSort(SortOption sort, {required bool ascending}) {
    final uid = ref.read(currentUidProvider);
    final repository = ref.read(userSettingsRepositoryProvider);
    if (uid == null || repository == null) return;
    final current =
        ref.read(userSettingsProvider).value ?? const UserSettings();
    unawaited(
      _trackWrite(
        uid,
        () => repository.setSort(sort, ascending: ascending, current: current),
      ),
    );
  }

  Future<void> _trackWrite(
    String uid,
    Future<void> Function() operation,
  ) async {
    final logger = ref.read(appLoggerProvider);
    try {
      await operation();
    } on Failure catch (failure) {
      _reportFailure(uid, failure, logger);
    } on Object catch (error, stack) {
      _reportFailure(uid, Failure.unexpected(error, stack), logger);
    }
  }

  void _reportFailure(String uid, Failure failure, AppLogger logger) {
    switch (failure) {
      case UnexpectedFailure(:final error, :final stackTrace):
        logger.error('Bibliothek-Schreibvorgang fehlgeschlagen', error, stackTrace);
      case _:
        logger.warning('Bibliothek-Schreibvorgang fehlgeschlagen: $failure');
    }
    if (!ref.mounted || ref.read(currentUidProvider) != uid) return;
    state = state.copyWith(
      lastError: LibraryCommandError(failure: failure, id: ++_nextEventId),
    );
  }
}
