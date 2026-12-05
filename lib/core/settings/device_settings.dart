import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'device_settings.freezed.dart';
part 'device_settings.g.dart';

/// Darstellung der Bibliothek.
enum LibraryViewMode { list, cover }

/// Gerätebezogene Einstellungen (nicht nutzerbezogen, nicht in Firestore).
@freezed
abstract class DeviceSettings with _$DeviceSettings {
  const factory DeviceSettings({
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(DeviceSettings.defaultFontSize) double fontSize,
    @Default(LibraryViewMode.list) LibraryViewMode libraryViewMode,
  }) = _DeviceSettings;

  static const double defaultFontSize = 16;
}

/// Schlüssel in den SharedPreferences.
abstract final class DeviceSettingsKeys {
  static const themeMode = 'device.theme_mode';
  static const fontSize = 'device.font_size';
  static const libraryViewMode = 'device.library_view_mode';
  static const authRegisteredUids = 'device.auth_registered_uids';
  static const authPromptedUids = 'device.auth_prompted_uids';

  static const all = {
    themeMode,
    fontSize,
    libraryViewMode,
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
      libraryViewMode: _enumByName(
        LibraryViewMode.values,
        prefs.getString(DeviceSettingsKeys.libraryViewMode),
        LibraryViewMode.list,
      ),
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

  Future<void> setLibraryViewMode(LibraryViewMode mode) async {
    state = state.copyWith(libraryViewMode: mode);
    await _prefs.setString(DeviceSettingsKeys.libraryViewMode, mode.name);
  }
}

T _enumByName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return fallback;
}
