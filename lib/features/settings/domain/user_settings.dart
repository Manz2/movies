import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_settings.freezed.dart';

/// Kontoweite Einstellungen. Die Standardsortierung gilt dagegen pro Gerät
/// (`DeviceSettings`, ADR-0020).
@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({String? currentWatchlistId}) = _UserSettings;
}
