// PLATZHALTER für die Oberfläche der KI-Suche.
//
// Die echten Typen und Provider (docs/architecture/11-ai-search.md) baut die
// Session „App-Logik“ in `ai_search/domain` und `ai_search/application`. Diese
// Datei hält nur die Schnittstelle, gegen die `AiSearchSection` und die
// Suchleiste arbeiten, und wird beim Zusammenführen gelöscht; die Importe
// zeigen dann auf die echten Dateien. Tests überschreiben die Provider.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/discover_result.dart';
import '../../discover/application/discover_providers.dart';

/// Ersetzt `AiInterpretation.kind` aus der Domain.
enum AiInterpretationKind { occasion, person, genre, other }

/// Ersetzt `AiInterpretation` aus der Domain: wie die KI die Eingabe las.
class AiInterpretation {
  const AiInterpretation({required this.kind, required this.label});

  final AiInterpretationKind kind;
  final String label;
}

/// Ersetzt das Ergebnis von `aiSearchProvider(query)`: die Lesart der KI und
/// die über TMDB aufgelösten Titel in der Reihenfolge der KI.
class AiSearchResult {
  const AiSearchResult({required this.interpretation, required this.titles});

  final List<AiInterpretation> interpretation;
  final List<DiscoverTitle> titles;
}

/// Ersetzt `AiFailure(reason)` aus `core/error/failure.dart`.
enum AiFailureReason { quotaExceeded, unavailable }

class AiSearchFailure implements Exception {
  const AiSearchFailure(this.reason);

  final AiFailureReason reason;
}

/// Ersetzt `aiSearchProvider(query)`: ein Aufruf je Begriff.
final aiSearchProvider = FutureProvider.autoDispose
    .family<AiSearchResult, String>(
      (ref, query) => throw UnimplementedError(
        'Platzhalter: die App-Logik liefert aiSearchProvider.',
      ),
      // Wie die Suche in Entdecken: Fehler sofort zeigen, nicht neu versuchen.
      retry: (_, _) => null,
    );

/// Ersetzt den Schalter „Nur nach Titel suchen“; gilt für die aktuelle Suche
/// und fällt beim Leeren der Leiste auf `false` zurück.
final aiTitleOnlyProvider = NotifierProvider<AiTitleOnlyNotifier, bool>(
  AiTitleOnlyNotifier.new,
);

class AiTitleOnlyNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(discoverQueryProvider, (_, query) {
      if (query.isEmpty) state = false;
    });
    return false;
  }

  // Der Aufruf `state = true` ist hier der gesamte Schalter.
  // ignore: use_setters_to_change_properties
  void set({required bool value}) => state = value;
}

/// Ersetzt die Auslöser-Regel: Die KI ist zuständig, wenn der Begriff
/// mindestens 3 Zeichen hat, die Titelsuche weder Titel noch Personen fand
/// und „Nur nach Titel suchen“ nicht gewählt ist.
final aiSearchActiveProvider = Provider<bool>((ref) {
  final query = ref.watch(discoverQueryProvider);
  if (query.length < 3 || ref.watch(aiTitleOnlyProvider)) return false;
  final results = ref.watch(discoverResultsProvider);
  return results is AsyncData<List<DiscoverResult>> && results.value.isEmpty;
});
