import '../../../core/domain/title.dart';
import '../../library/domain/library_entry.dart';

/// Alter, ab dem ein gespeicherter TMDB-Auszug als veraltet gilt (TMDB-ToS:
/// maximal 6 Monate; Sicherheitsabstand 150 Tage).
const summaryStaleAfter = Duration(days: 150);

/// Prüft, ob [summary] keinen Abrufzeitpunkt hat oder älter als [staleAfter]
/// ist. Auswahlkriterium auch für den `StaleSummaryRefresher`.
bool isSummaryStale(
  TitleSummary summary,
  DateTime now, {
  Duration staleAfter = summaryStaleAfter,
}) {
  final fetchedAt = summary.tmdbFetchedAt;
  if (fetchedAt == null) return true;
  return !now.difference(fetchedAt).isNegative &&
      now.difference(fetchedAt) >= staleAfter;
}

/// Vergleicht zwei [TitleSummary]-Auszüge inhaltlich ohne `tmdbFetchedAt`.
bool hasSummaryContentChanged(TitleSummary stored, TitleSummary fresh) =>
    stored.copyWith(tmdbFetchedAt: null) != fresh.copyWith(tmdbFetchedAt: null);

/// Prüft, ob der gespeicherte Auszug durch [fresh] ersetzt werden muss:
/// entweder weicht der Inhalt ab oder `tmdbFetchedAt` fehlt bzw. ist veraltet.
bool shouldUpdateLibrarySummary(
  TitleSummary stored,
  TitleSummary fresh,
  DateTime now, {
  Duration staleAfter = summaryStaleAfter,
}) =>
    isSummaryStale(stored, now, staleAfter: staleAfter) ||
    hasSummaryContentChanged(stored, fresh);

/// Erzeugt einen aktualisierten [LibraryEntry] unter Beibehaltung von
/// `privateRating` und `addedAt`, wenn der gespeicherte Auszug veraltet ist
/// oder von [freshSummary] abweicht. Liefert `null`, wenn kein Update nötig ist.
///
/// Genutzt von der Detailseite und dem `StaleSummaryRefresher`.
LibraryEntry? reconcileLibraryEntrySummary({
  required LibraryEntry stored,
  required TitleSummary freshSummary,
  required DateTime now,
  Duration staleAfter = summaryStaleAfter,
}) {
  if (!shouldUpdateLibrarySummary(
    stored.summary,
    freshSummary,
    now,
    staleAfter: staleAfter,
  )) {
    return null;
  }
  final normalizedSummary = freshSummary.tmdbFetchedAt != null
      ? freshSummary
      : freshSummary.copyWith(tmdbFetchedAt: now);
  return stored.copyWith(summary: normalizedSummary, updatedAt: now);
}

/// Höchstzahl der Einträge, die ein Lauf des `StaleSummaryRefresher` auffrischt.
const staleRefreshLimit = 20;

/// Wählt bis zu [limit] veraltete Einträge aus: zuerst ohne `tmdbFetchedAt`,
/// danach die ältesten Abrufe.
List<LibraryEntry> selectStaleEntries(
  Iterable<LibraryEntry> entries,
  DateTime now, {
  int limit = staleRefreshLimit,
}) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  final stale =
      entries.where((entry) => isSummaryStale(entry.summary, now)).toList()
        ..sort(
          (a, b) => (a.summary.tmdbFetchedAt ?? epoch).compareTo(
            b.summary.tmdbFetchedAt ?? epoch,
          ),
        );
  return stale.take(limit).toList();
}
