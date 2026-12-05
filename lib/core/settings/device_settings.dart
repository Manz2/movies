import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sort_option.dart';

part 'device_settings.freezed.dart';
part 'device_settings.g.dart';

/// Gerätebezogene Einstellungen (nicht nutzerbezogen, nicht in Firestore).
@freezed
abstract class DeviceSettings with _$DeviceSettings {
  const factory DeviceSettings({
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(DeviceSettings.defaultFontSize) double fontSize,
    @Default(SortOption.added) SortOption defaultSort,
    @Default(false) bool sortAscending,
  }) = _DeviceSettings;

  static const double defaultFontSize = 16;
}

/// Schlüssel in den SharedPreferences.
abstract final class DeviceSettingsKeys {
  static const themeMode = 'device.theme_mode';
  static const fontSize = 'device.font_size';
  static const defaultSort = 'device.default_sort';
  static const sortAscending = 'device.sort_ascending';
  static const authRegisteredUids = 'device.auth_registered_uids';
  static const authPromptedUids = 'device.auth_prompted_uids';

  static const all = {
    themeMode,
    fontSize,
    defaultSort,
    sortAscending,
    authRegisteredUids,
    authPromptedUids,
  };
}

/// Wird in `bootstrap()` erzeugt und per Override bereitgestellt, weil das
/// Laden asynchron ist und die Einstellungen ab dem ersten Frame gelten.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) =>
    throw UnimplementedError('sharedPreferencesProvider in bootstrap() setzen');

Future<SharedPreferencesWithCache> createSharedPreferences() async {
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: DeviceSettingsKeys.all,
    ),
  );
  await migrateLegacyFontSize(prefs);
  await migrateLegacySort(prefs);
  return prefs;
}

Future<void> migrateLegacyFontSize(SharedPreferencesWithCache prefs) async {
  if (prefs.containsKey(DeviceSettingsKeys.fontSize)) return;
  final legacy = await SharedPreferences.getInstance();
  final fontSize = legacy.getDouble('font_size');
  if (fontSize != null) {
    await prefs.setDouble(DeviceSettingsKeys.fontSize, fontSize);
  }
}

/// Übernimmt die Standardsortierung der Alt-App, solange auf diesem Gerät noch
/// keine gespeichert ist (ADR-0020).
Future<void> migrateLegacySort(SharedPreferencesWithCache prefs) async {
  if (prefs.containsKey(DeviceSettingsKeys.defaultSort)) return;
  final legacy = await SharedPreferences.getInstance();
  final sort = switch (legacy.getString('default_sort_by')) {
    'Hinzugefügt' => SortOption.added,
    'Alphabetisch' => SortOption.title,
    'Dauer' => SortOption.runtime,
    'Public Rating' => SortOption.voteAverage,
    'Bewertung' => SortOption.privateRating,
    'Jahr' => SortOption.year,
    _ => null,
  };
  if (sort == null) return;
  final legacyDirection = legacy.getBool('default_accending') ?? false;
  // The old sort used the opposite base order for titles.
  final ascending = sort == SortOption.title
      ? legacyDirection
      : !legacyDirection;
  await prefs.setBool(DeviceSettingsKeys.sortAscending, ascending);
  // Zuletzt, damit ein Abbruch die Übernahme beim nächsten Start wiederholt.
  await prefs.setString(DeviceSettingsKeys.defaultSort, sort.name);
}

@Riverpod(keepAlive: true)
class DeviceSettingsNotifier extends _$DeviceSettingsNotifier {
  @override
  DeviceSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DeviceSettings(
      themeMode: _enumByName(
        ThemeMode.values,
        prefs.getString(DeviceSettingsKeys.themeMode),
        ThemeMode.system,
      ),
      fontSize:
          prefs.getDouble(DeviceSettingsKeys.fontSize) ??
          DeviceSettings.defaultFontSize,
      defaultSort: _enumByName(
        SortOption.values,
        prefs.getString(DeviceSettingsKeys.defaultSort),
        SortOption.added,
      ),
      sortAscending: prefs.getBool(DeviceSettingsKeys.sortAscending) ?? false,
    );
  }

  SharedPreferencesWithCache get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(DeviceSettingsKeys.themeMode, mode.name);
  }

  Future<void> setFontSize(double size) async {
    state = state.copyWith(fontSize: size);
    await _prefs.setDouble(DeviceSettingsKeys.fontSize, size);
  }

  Future<void> setDefaultSort(
    SortOption sort, {
    required bool ascending,
  }) async {
    state = state.copyWith(defaultSort: sort, sortAscending: ascending);
    await _prefs.setBool(DeviceSettingsKeys.sortAscending, ascending);
    await _prefs.setString(DeviceSettingsKeys.defaultSort, sort.name);
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
