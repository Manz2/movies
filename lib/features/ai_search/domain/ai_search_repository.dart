import 'ai_search_result.dart';

/// Fragt die KI-Suche ab. Wirft nur `Failure`.
abstract interface class AiSearchRepository {
  Future<AiSearchResult> search(String query);
}
