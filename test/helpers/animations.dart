import 'package:flutter_test/flutter_test.dart';

/// Schaltet für den laufenden Test die Bewegung ab. Bilder laden in Tests nie,
/// ihr Lade-Schwarm liefe sonst endlos und `pumpAndSettle` endete nicht.
void disableAnimations() {
  final dispatcher =
      TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher;
  dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
    disableAnimations: true,
  );
  addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
}
