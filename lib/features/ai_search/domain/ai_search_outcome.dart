import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/discover_result.dart';
import 'ai_search_result.dart';

part 'ai_search_outcome.freezed.dart';

/// Ein von TMDB bestätigter KI-Vorschlag.
@freezed
abstract class AiSearchHit with _$AiSearchHit {
  const factory AiSearchHit({
    required DiscoverTitle title,

    /// Kurzer Grund der KI, leer wenn keiner geliefert wurde.
    @Default('') String reason,
  }) = _AiSearchHit;
}

/// Ergebnis der KI-Suche nach der Auflösung über TMDB, in Reihenfolge der KI.
@freezed
abstract class AiSearchOutcome with _$AiSearchOutcome {
  const factory AiSearchOutcome({
    @Default(<AiInterpretation>[]) List<AiInterpretation> interpretation,
    @Default(<AiSearchHit>[]) List<AiSearchHit> hits,

    /// Von der KI genannte Personen, von TMDB bestätigt.
    @Default(<DiscoverPerson>[]) List<DiscoverPerson> people,
  }) = _AiSearchOutcome;
}
