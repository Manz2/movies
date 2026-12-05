import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_settings.freezed.dart';

enum SortOption { added, title, runtime, voteAverage, privateRating, year }

@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default(SortOption.added) SortOption defaultSort,
    @Default(false) bool ascending,
    String? currentWatchlistId,
  }) = _UserSettings;
}
