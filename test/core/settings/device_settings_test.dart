import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movies/core/settings/device_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
}
