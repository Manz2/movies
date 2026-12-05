import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/app/theme.dart';
import 'package:movies/core/settings/app_design.dart';
import 'package:movies/shared/app_colors.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  test('system bars leave the Android navigation bar transparent', () {
    for (final brightness in Brightness.values) {
      final style = AppTheme.overlayStyleFor(brightness);
      final icons = brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark;
      expect(style.systemNavigationBarColor, Colors.transparent);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarIconBrightness, icons);
      expect(style.statusBarIconBrightness, icons);
    }
  });

  test('only Matinee is light, only "system" follows the platform', () {
    for (final design in AppDesign.values) {
      expect(AppTheme.modeFor(design), switch (design) {
        AppDesign.system => ThemeMode.system,
        AppDesign.matinee => ThemeMode.light,
        _ => ThemeMode.dark,
      });
      final light = design == AppDesign.system || design == AppDesign.matinee;
      expect(
        AppTheme.lightFor(design).brightness,
        light ? Brightness.light : Brightness.dark,
      );
      expect(
        AppTheme.darkFor(design).brightness,
        design == AppDesign.matinee ? Brightness.light : Brightness.dark,
      );
    }
  });

  for (final (name, theme) in [
    ('Matinee', AppTheme.matinee()),
    ('Spätvorstellung', AppTheme.lateShow()),
    ('Samtsaal', AppTheme.velvet()),
    ('Abspann', AppTheme.credits()),
  ]) {
    test('$name keeps text readable and defines the library glow', () {
      final c = theme.colorScheme;
      for (final (foreground, background) in [
        (c.onSurface, c.surface),
        (c.onSurfaceVariant, c.surface),
        (c.onSurfaceVariant, c.surfaceContainerHigh),
        (c.primary, c.surface),
        (c.onPrimary, c.primary),
        (c.onSecondaryContainer, c.secondaryContainer),
      ]) {
        expect(_contrast(foreground, background), greaterThanOrEqualTo(4.5));
      }
      expect(theme.extension<AppColors>(), isNotNull);
    });
  }
}
