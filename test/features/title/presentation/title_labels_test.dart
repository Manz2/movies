import 'package:flutter_test/flutter_test.dart';
import 'package:movies/features/title/presentation/title_labels.dart';
import 'package:movies/l10n/app_localizations_de.dart';

void main() {
  final l10n = AppLocalizationsDe();

  test('formats runtime in hours and minutes', () {
    expect(formatTitleRuntime(l10n, 30), '30min');
    expect(formatTitleRuntime(l10n, 60), '1h');
    expect(formatTitleRuntime(l10n, 120), '2h');
    expect(formatTitleRuntime(l10n, 140), '2h 20min');
    expect(formatTitleRuntime(l10n, 126), '2h 6min');
  });
}
