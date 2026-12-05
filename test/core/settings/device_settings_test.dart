import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/domain/sort_option.dart';
import 'package:movies/core/settings/app_design.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_prefs.dart';

class _DevicePrefs extends Mock implements SharedPreferencesWithCache {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'copies prefixed font size once and respects later device changes',
    () async {
      SharedPreferences.setMockInitialValues({'flutter.font_size': 20.0});
      final prefs = _DevicePrefs();
      double? storedSize;
      when(() => prefs.containsKey(DeviceSettingsKeys.fontSize))
          .thenAnswer((_) => storedSize != null);
      when(() => prefs.setDouble(DeviceSettingsKeys.fontSize, any()))
          .thenAnswer((call) async {
            storedSize = call.positionalArguments[1] as double;
          });

      await migrateLegacyFontSize(prefs);
      expect(storedSize, 20.0);
      storedSize = 24.0;
      await migrateLegacyFontSize(prefs);
      expect(storedSize, 24.0);
      verify(() => prefs.setDouble(DeviceSettingsKeys.fontSize, 20.0))
          .called(1);
    },
  );

  group('migrateLegacySort', () {
    // The legacy app stored the opposite direction, except for titles.
    for (final (name, legacyDirection, sort, ascending) in [
      ('Hinzugefügt', true, SortOption.added, false),
      ('Alphabetisch', true, SortOption.title, true),
      ('Alphabetisch', false, SortOption.title, false),
      ('Dauer', false, SortOption.runtime, true),
      ('Public Rating', true, SortOption.voteAverage, false),
      ('Bewertung', false, SortOption.privateRating, true),
      ('Jahr', true, SortOption.year, false),
    ]) {
      test('maps "$name" with legacy direction $legacyDirection', () async {
        SharedPreferences.setMockInitialValues({
          'flutter.default_sort_by': name,
          'flutter.default_accending': legacyDirection,
        });
        final prefs = FakePrefs();

        await migrateLegacySort(prefs);

        expect(prefs.values, {
          DeviceSettingsKeys.defaultSort: sort.name,
          DeviceSettingsKeys.sortAscending: ascending,
        });
      });
    }

    test('keeps a sort order already stored on this device', () async {
      SharedPreferences.setMockInitialValues({
        'flutter.default_sort_by': 'Jahr',
      });
      final prefs = FakePrefs();
      prefs.values[DeviceSettingsKeys.defaultSort] = SortOption.title.name;

      await migrateLegacySort(prefs);

      expect(prefs.values, {
        DeviceSettingsKeys.defaultSort: SortOption.title.name,
      });
    });

    test('ignores missing and unknown legacy values', () async {
      for (final legacy in <Map<String, Object>>[
        {},
        {'flutter.default_sort_by': 'Standard'},
      ]) {
        SharedPreferences.setMockInitialValues(legacy);
        final prefs = FakePrefs();

        await migrateLegacySort(prefs);

        expect(prefs.values, isEmpty);
      }
    });
  });

  group('migrateThemeMode', () {
    for (final (stored, design) in [
      ('light', AppDesign.matinee),
      ('dark', AppDesign.lateShow),
      ('system', null),
      (null, null),
    ]) {
      test('maps the former theme mode "$stored"', () async {
        final prefs = FakePrefs();
        if (stored != null) {
          prefs.values[DeviceSettingsKeys.legacyThemeMode] = stored;
        }

        await migrateThemeMode(prefs);

        expect(prefs.values[DeviceSettingsKeys.design], design?.name);
      });
    }

    test('keeps a design already chosen on this device', () async {
      final prefs = FakePrefs();
      prefs.values[DeviceSettingsKeys.legacyThemeMode] = 'light';
      prefs.values[DeviceSettingsKeys.design] = AppDesign.credits.name;

      await migrateThemeMode(prefs);

      expect(prefs.values[DeviceSettingsKeys.design], AppDesign.credits.name);
    });
  });

  test('default sort is stored on the device and survives a restart', () async {
    final prefs = FakePrefs();
    ProviderContainer start() => ProviderContainer.test(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    final first = start();
    expect(first.read(deviceSettingsProvider).defaultSort, SortOption.added);
    expect(first.read(deviceSettingsProvider).sortAscending, isFalse);

    await first
        .read(deviceSettingsProvider.notifier)
        .setDefaultSort(SortOption.year, ascending: true);

    final restarted = start().read(deviceSettingsProvider);
    expect(restarted.defaultSort, SortOption.year);
    expect(restarted.sortAscending, isTrue);
  });
}
