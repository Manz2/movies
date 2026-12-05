import '../../../core/domain/title.dart';
import '../../library/domain/library_entry.dart';

/// Alter, ab dem ein gespeicherter TMDB-Auszug als veraltet gilt (TMDB-ToS:
/// maximal 6 Monate; Sicherheitsabstand 150 Tage).
const summaryStaleAfter = Duration(days: 150);

/// Prüft, ob [summary] keinen Abrufzeitpunkt hat oder älter als [staleAfter]
/// ist. Wiederverwendbar für den späteren `StaleSummaryRefresher`.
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
/// Wiederverwendbar für die Detailseite und den späteren `StaleSummaryRefresher`.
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
