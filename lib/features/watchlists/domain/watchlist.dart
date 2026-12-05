import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';

part 'watchlist.freezed.dart';

@freezed
abstract class Watchlist with _$Watchlist {
  const factory Watchlist({
    required String id,
    required String name,
    required DateTime createdAt,
  }) = _Watchlist;
}

@freezed
abstract class WatchlistItem with _$WatchlistItem {
  const factory WatchlistItem({
    required MediaRef ref,
    required String title,
    String? posterPath,
    required DateTime addedAt,
  }) = _WatchlistItem;
}
