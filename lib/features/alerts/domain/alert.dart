import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/media_ref.dart';

part 'alert.freezed.dart';

@freezed
abstract class Alert with _$Alert {
  const factory Alert({
    required MediaRef ref,
    required String title,
    required List<String> tokens,
    required DateTime createdAt,
  }) = _Alert;
}
