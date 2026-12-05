import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';

part 'library_entry.freezed.dart';

@freezed
abstract class LibraryEntry with _$LibraryEntry {
  const factory LibraryEntry({
    required MediaRef ref,
    required double privateRating,
    required DateTime addedAt,
    required DateTime updatedAt,
    required TitleSummary summary,
  }) = _LibraryEntry;
}
