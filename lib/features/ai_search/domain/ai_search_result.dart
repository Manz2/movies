import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';

part 'ai_search_result.freezed.dart';

/// Vorschlag der KI: nur Titel, Jahr, Typ und ein kurzer Grund, nie IDs.
@freezed
abstract class AiSuggestion with _$AiSuggestion {
  const factory AiSuggestion({
    required String title,
    int? year,
    required MediaType type,
    @Default('') String reason,
  }) = _AiSuggestion;
}

/// Person, die der Suchtext nennt oder meint, mit korrigiertem Namen.
@freezed
abstract class AiPersonSuggestion with _$AiPersonSuggestion {
  const factory AiPersonSuggestion({required String name}) =
      _AiPersonSuggestion;
}

/// Art eines von der KI erkannten Suchmerkmals.
enum AiInterpretationKind { occasion, person, genre, other }

/// Was die KI im Suchtext erkannt hat (z. B. Anlass „Weihnachten“).
@freezed
abstract class AiInterpretation with _$AiInterpretation {
  const factory AiInterpretation({
    required AiInterpretationKind kind,
    required String label,
  }) = _AiInterpretation;
}

/// Antwort der KI-Suche, noch ohne TMDB-Auflösung.
@freezed
abstract class AiSearchResult with _$AiSearchResult {
  const factory AiSearchResult({
    @Default(<AiInterpretation>[]) List<AiInterpretation> interpretation,
    @Default(<AiSuggestion>[]) List<AiSuggestion> suggestions,
    @Default(<AiPersonSuggestion>[]) List<AiPersonSuggestion> people,
  }) = _AiSearchResult;
}
