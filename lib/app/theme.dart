import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/app_design.dart';
import '../shared/app_colors.dart';

/// Material-3-Themes der App, je eines pro wählbarem Design (ADR-0022).
abstract final class AppTheme {
  static ThemeData matinee() => _build(_matinee);

  static ThemeData lateShow() => _build(_lateShow);

  static ThemeData velvet() => _build(_velvet);

  static ThemeData credits() => _build(_credits);

  /// Helles Theme der Wahl; nur „Matinee“ ist hell.
  static ThemeData lightFor(AppDesign design) => switch (design) {
    AppDesign.system || AppDesign.matinee => matinee(),
    AppDesign.lateShow => lateShow(),
    AppDesign.velvet => velvet(),
    AppDesign.credits => credits(),
  };

  /// Dunkles Theme der Wahl; greift nur bei [AppDesign.system] abweichend.
  static ThemeData darkFor(AppDesign design) => switch (design) {
    AppDesign.system || AppDesign.lateShow => lateShow(),
    AppDesign.matinee => matinee(),
    AppDesign.velvet => velvet(),
    AppDesign.credits => credits(),
  };

  static ThemeMode modeFor(AppDesign design) => switch (design) {
    AppDesign.system => ThemeMode.system,
    AppDesign.matinee => ThemeMode.light,
    AppDesign.lateShow ||
    AppDesign.velvet ||
    AppDesign.credits => ThemeMode.dark,
  };

  /// Stil der Systemleisten passend zur Helligkeit des Designs. Die Vorlagen
  /// von Flutter färben die Android-Navigationsleiste schwarz.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return base.copyWith(
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: dark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }

  static const _matinee = _Palette(
    brightness: Brightness.light,
    surface: Color(0xFFF4F8F7),
    containerLow: Color(0xFFEBF3F2),
    container: Color(0xFFE6F0EF),
    containerHigh: Color(0xFFE0ECEB),
    containerHighest: Color(0xFFD6E6E5),
    onSurface: Color(0xFF102022),
    onSurfaceVariant: Color(0xFF40585A),
    outline: Color(0xFF6B8486),
    outlineVariant: Color(0xFFB9CDCC),
    primary: Color(0xFF0B666B),
    onPrimary: Color(0xFFFFFFFF),
    selection: Color(0xFFFFDBD1),
    onSelection: Color(0xFF3B0A00),
    libraryGlow: Color(0xFF4D7C0F),
    ai: Color(0xFF6B4FD8),
    aiAccent: Color(0xFF0E7C93),
    onAi: Color(0xFFFFFFFF),
  );

  static const _lateShow = _Palette(
    brightness: Brightness.dark,
    surface: Color(0xFF0C1A1D),
    containerLow: Color(0xFF112226),
    container: Color(0xFF15292E),
    containerHigh: Color(0xFF193035),
    containerHighest: Color(0xFF223D43),
    onSurface: Color(0xFFE6F2F1),
    onSurfaceVariant: Color(0xFFA3BCBD),
    outline: Color(0xFF6F8C90),
    outlineVariant: Color(0xFF365157),
    primary: Color(0xFFFF8F70),
    onPrimary: Color(0xFF3D0E02),
    selection: Color(0xFF1F4A50),
    onSelection: Color(0xFFC4EEF0),
    libraryGlow: Color(0xFFC3EE5B),
    ai: Color(0xFFB9A7FF),
    aiAccent: Color(0xFF7FD6E8),
    onAi: Color(0xFF1C1340),
  );

  static const _velvet = _Palette(
    brightness: Brightness.dark,
    surface: Color(0xFF1B0F15),
    containerLow: Color(0xFF23151C),
    container: Color(0xFF2A1A22),
    containerHigh: Color(0xFF322029),
    containerHighest: Color(0xFF3F2A34),
    onSurface: Color(0xFFF7ECF0),
    onSurfaceVariant: Color(0xFFC9B0BA),
    outline: Color(0xFF93767F),
    outlineVariant: Color(0xFF57404B),
    primary: Color(0xFFEDB34C),
    onPrimary: Color(0xFF2E1D00),
    selection: Color(0xFF5A2A3D),
    onSelection: Color(0xFFFFD9E4),
    libraryGlow: Color(0xFF6EE796),
    ai: Color(0xFFB9A7FF),
    aiAccent: Color(0xFF7FD6E8),
    onAi: Color(0xFF1C1340),
  );

  static const _credits = _Palette(
    brightness: Brightness.dark,
    surface: Color(0xFF000000),
    containerLow: Color(0xFF101012),
    container: Color(0xFF161619),
    containerHigh: Color(0xFF1C1C1F),
    containerHighest: Color(0xFF29292D),
    onSurface: Color(0xFFF4F4F5),
    onSurfaceVariant: Color(0xFFA9A9B0),
    outline: Color(0xFF75757C),
    outlineVariant: Color(0xFF3A3A3F),
    primary: Color(0xFFF4F4F5),
    onPrimary: Color(0xFF101012),
    selection: Color(0xFF333338),
    onSelection: Color(0xFFFFFFFF),
    libraryGlow: Color(0xFF6EE796),
    ai: Color(0xFFB9A7FF),
    aiAccent: Color(0xFF7FD6E8),
    onAi: Color(0xFF1C1340),
    // Ohne Farbstich auch in den Rollen, die nicht gesetzt werden.
    variant: DynamicSchemeVariant.monochrome,
  );

  static ThemeData _build(_Palette palette) {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: palette.primary,
          brightness: palette.brightness,
          dynamicSchemeVariant: palette.variant,
        ).copyWith(
          surface: palette.surface,
          surfaceDim: palette.surface,
          surfaceBright: palette.containerHighest,
          surfaceContainerLowest: palette.surface,
          surfaceContainerLow: palette.containerLow,
          surfaceContainer: palette.container,
          surfaceContainerHigh: palette.containerHigh,
          surfaceContainerHighest: palette.containerHighest,
          onSurface: palette.onSurface,
          onSurfaceVariant: palette.onSurfaceVariant,
          outline: palette.outline,
          outlineVariant: palette.outlineVariant,
          surfaceTint: palette.primary,
          primary: palette.primary,
          onPrimary: palette.onPrimary,
          // Auch der FAB (`primaryContainer`) trägt die Akzentfarbe.
          primaryContainer: palette.primary,
          onPrimaryContainer: palette.onPrimary,
          secondaryContainer: palette.selection,
          onSecondaryContainer: palette.onSelection,
        );
    return ThemeData(
      colorScheme: colorScheme,
      splashFactory: NoSplash.splashFactory,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      extensions: [
        AppColors(
          libraryGlow: palette.libraryGlow,
          ai: palette.ai,
          aiAccent: palette.aiAccent,
          onAi: palette.onAi,
        ),
      ],
    );
  }
}

class _Palette {
  const _Palette({
    required this.brightness,
    required this.surface,
    required this.containerLow,
    required this.container,
    required this.containerHigh,
    required this.containerHighest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.primary,
    required this.onPrimary,
    required this.selection,
    required this.onSelection,
    required this.libraryGlow,
    required this.ai,
    required this.aiAccent,
    required this.onAi,
    this.variant = DynamicSchemeVariant.tonalSpot,
  });

  final Brightness brightness;
  final Color surface;
  final Color containerLow;
  final Color container;
  final Color containerHigh;
  final Color containerHighest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color primary;
  final Color onPrimary;

  /// Ausgewählte Segmente und Kacheln (`secondaryContainer`).
  final Color selection;
  final Color onSelection;
  final Color libraryGlow;

  /// Lila der KI-Suche samt zweiter Randfarbe und Schrift darauf.
  final Color ai;
  final Color aiAccent;
  final Color onAi;
  final DynamicSchemeVariant variant;
}
