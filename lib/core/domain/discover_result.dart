import 'package:freezed_annotation/freezed_annotation.dart';

import 'media_ref.dart';
import 'title.dart';

part 'discover_result.freezed.dart';

/// Ergebnis einer kombinierten TMDB-Suche (`/search/multi`) oder einer
/// Popular-Liste (`/movie/popular`, `/tv/popular`).
@freezed
sealed class DiscoverResult with _$DiscoverResult {
  const factory DiscoverResult.title({
    required MediaRef ref,
    required TitleSummary summary,
  }) = DiscoverTitle;

  const factory DiscoverResult.person({
    required int personId,
    required String name,
    String? profilePath,
    String? knownForDepartment,
  }) = DiscoverPerson;
}
