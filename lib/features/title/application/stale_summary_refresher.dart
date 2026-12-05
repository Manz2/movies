import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/error/app_logger.dart';
import '../../../core/error/failure.dart';
import '../../../core/time/clock_provider.dart';
import '../../auth/application/auth_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/library_repository.dart';
import '../../library/domain/library_entry.dart';
import '../domain/summary_reconciliation.dart';
import 'title_providers.dart';

part 'stale_summary_refresher.g.dart';

/// Gleichzeitige TMDB-Anfragen eines Laufs.
const staleRefreshConcurrency = 4;

/// Frischt einmal pro App-Start und Konto veraltete TMDB-Auszüge im Hintergrund
/// auf (TMDB-Nutzungsbedingungen: höchstens 6 Monate).
///
/// Wartet auf die erste nicht leere Bibliothek, wählt höchstens
/// [staleRefreshLimit] Einträge und lädt sie über [titleDetailsProvider].
/// Spätere Änderungen der Bibliothek starten keinen neuen Lauf.
///
/// Geschrieben wird per `updateSummary`: Bewertung und `addedAt` bleiben
/// unberührt, und ein inzwischen gelöschter Eintrag entsteht nicht neu.
@riverpod
Future<void> staleSummaryRefresher(Ref ref) async {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return;
  final repository = ref.watch(libraryRepositoryProvider);
  if (repository == null) return;
  final logger = ref.read(appLoggerProvider);

  final firstEntries = Completer<List<LibraryEntry>>();
  // Bleibt bis zum Ende des Laufs offen, damit gelöschte Einträge auffallen.
  final library = ref.listen(libraryProvider, (_, next) {
    final entries = next.value;
    if (entries != null && entries.isNotEmpty && !firstEntries.isCompleted) {
      firstEntries.complete(entries);
    }
  }, fireImmediately: true);

  final entries = await firstEntries.future;
  if (!ref.mounted) return;
  final queue = selectStaleEntries(entries, ref.read(clockProvider).now());
  var next = 0;
  var offline = false;

  Future<void> worker() async {
    while (ref.mounted && !offline && next < queue.length) {
      final media = queue[next++].ref;
      try {
        final details = ref.listen(
          titleDetailsProvider(media).future,
          (_, _) {},
        );
        try {
          final fresh = (await details.read()).summary;
          if (!ref.mounted) return;
          final stored = library
              .read()
              .value
              ?.where((entry) => entry.ref == media)
              .firstOrNull;
          if (stored == null) continue;
          final updated = reconcileLibraryEntrySummary(
            stored: stored,
            freshSummary: fresh,
            now: ref.read(clockProvider).now(),
          );
          if (updated == null) continue;
          // Offline bleibt das Future bis zur Serverantwort offen (ADR-0016).
          unawaited(_write(repository, updated, logger));
        } finally {
          details.close();
        }
      } on Object catch (error) {
        final cause = error is ProviderException ? error.exception : error;
        // Ohne Netz scheitern auch die übrigen; der nächste Start holt nach.
        if (cause is NetworkFailure) offline = true;
        logger.warning('TMDB-Auszug konnte nicht aufgefrischt werden', cause);
      }
    }
  }

  await Future.wait([
    for (var i = 0; i < min(staleRefreshConcurrency, queue.length); i++)
      worker(),
  ]);
  if (ref.mounted) library.close();
}

Future<void> _write(
  LibraryRepository repository,
  LibraryEntry entry,
  AppLogger logger,
) async {
  try {
    await repository.updateSummary(entry.ref, entry.summary);
  } on Object catch (error, stackTrace) {
    logger.warning(
      'Aufgefrischter TMDB-Auszug wurde nicht gespeichert',
      error,
      stackTrace,
    );
  }
}
