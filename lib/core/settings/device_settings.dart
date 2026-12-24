import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sort_option.dart';
import 'app_design.dart';

part 'device_settings.freezed.dart';
part 'device_settings.g.dart';

/// Gerätebezogene Einstellungen (nicht nutzerbezogen, nicht in Firestore).
@freezed
abstract class DeviceSettings with _$DeviceSettings {
  const factory DeviceSettings({
    @Default(AppDesign.system) AppDesign design,
    @Default(DeviceSettings.defaultFontSize) double fontSize,
    @Default(SortOption.added) SortOption defaultSort,
    @Default(false) bool sortAscending,

    /// Ob die Erklärung zu Benachrichtigungen auf diesem Gerät schon erschien.
    @Default(false) bool alertExplanationSeen,

    /// Zuletzt gewählte Watchlist auf diesem Gerät (nicht am Konto). Die IDs
    /// sind je Konto vergeben; passt keine, gilt die erste Liste.
    String? selectedWatchlistId,
  }) = _DeviceSettings;

  static const double defaultFontSize = 16;
}

/// Schlüssel in den SharedPreferences.
abstract final class DeviceSettingsKeys {
  static const design = 'device.design';

  /// Hell/Dunkel/System vor ADR-0022; wird nur noch zur Übernahme gelesen.
  static const legacyThemeMode = 'device.theme_mode';
  static const fontSize = 'device.font_size';
  static const defaultSort = 'device.default_sort';
  static const sortAscending = 'device.sort_ascending';
  static const authRegisteredUids = 'device.auth_registered_uids';
  static const authPromptedUids = 'device.auth_prompted_uids';
  static const alertExplanationSeen = 'device.alert_explanation_seen';
  static const selectedWatchlistId = 'device.selected_watchlist_id';

  static const all = {
    design,
    legacyThemeMode,
    fontSize,
    defaultSort,
    sortAscending,
    authRegisteredUids,
    authPromptedUids,
    alertExplanationSeen,
    selectedWatchlistId,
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
  await migrateThemeMode(prefs);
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

/// Übernimmt die frühere Hell/Dunkel-Wahl, solange auf diesem Gerät noch kein
/// Design gespeichert ist (ADR-0022). „System“ entspricht dem Standard.
Future<void> migrateThemeMode(SharedPreferencesWithCache prefs) async {
  if (prefs.containsKey(DeviceSettingsKeys.design)) return;
  final design = switch (prefs.getString(DeviceSettingsKeys.legacyThemeMode)) {
    'light' => AppDesign.matinee,
    'dark' => AppDesign.lateShow,
    _ => null,
  };
  if (design == null) return;
  await prefs.setString(DeviceSettingsKeys.design, design.name);
}

@Riverpod(keepAlive: true)
class DeviceSettingsNotifier extends _$DeviceSettingsNotifier {
  @override
  DeviceSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return DeviceSettings(
      design: _enumByName(
        AppDesign.values,
        prefs.getString(DeviceSettingsKeys.design),
        AppDesign.system,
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
      alertExplanationSeen:
          prefs.getBool(DeviceSettingsKeys.alertExplanationSeen) ?? false,
      selectedWatchlistId: prefs.getString(
        DeviceSettingsKeys.selectedWatchlistId,
      ),
    );
  }

  SharedPreferencesWithCache get _prefs => ref.read(sharedPreferencesProvider);

  Future<void> setDesign(AppDesign design) async {
    state = state.copyWith(design: design);
    await _prefs.setString(DeviceSettingsKeys.design, design.name);
  }

  Future<void> setFontSize(double size) async {
    state = state.copyWith(fontSize: size);
    await _prefs.setDouble(DeviceSettingsKeys.fontSize, size);
  }

  /// Merkt sich, dass die Erklärung zu Benachrichtigungen erschienen ist.
  Future<void> markAlertExplanationSeen() async {
    state = state.copyWith(alertExplanationSeen: true);
    await _prefs.setBool(DeviceSettingsKeys.alertExplanationSeen, true);
  }

  /// Merkt sich die gewählte Watchlist auf diesem Gerät; `null` vergisst sie.
  Future<void> setSelectedWatchlist(String? id) async {
    if (state.selectedWatchlistId == id) return;
    state = state.copyWith(selectedWatchlistId: id);
    if (id == null) {
      await _prefs.remove(DeviceSettingsKeys.selectedWatchlistId);
    } else {
      await _prefs.setString(DeviceSettingsKeys.selectedWatchlistId, id);
    }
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
