import 'package:material_ui/material_ui.dart';

/// Farben eines Designs, für die das `ColorScheme` keine Rolle hat.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.libraryGlow,
    required this.ai,
    required this.aiAccent,
    required this.onAi,
  });

  /// Ohne Design-Theme (z. B. in Tests mit einem schlichten `ThemeData`):
  /// Lila der Dunkel- bzw. Hellvariante.
  factory AppColors.fallback(Brightness brightness) =>
      brightness == Brightness.dark
      ? const AppColors(
          libraryGlow: Color(0xFF6EE796),
          ai: Color(0xFFB9A7FF),
          aiAccent: Color(0xFF7FD6E8),
          onAi: Color(0xFF1C1340),
        )
      : const AppColors(
          libraryGlow: Color(0xFF16A34A),
          ai: Color(0xFF6B4FD8),
          aiAccent: Color(0xFF0E7C93),
          onAi: Color(0xFFFFFFFF),
        );

  /// Die Farben des Designs, sonst die Ersatzwerte nach Helligkeit.
  static AppColors of(ThemeData theme) =>
      theme.extension<AppColors>() ?? AppColors.fallback(theme.brightness);

  /// Schein um Poster, die in der eigenen Bibliothek sind.
  final Color libraryGlow;

  /// Lila: gehört ausschließlich der KI-Suche (Rand, Zeichen, Chips).
  final Color ai;

  /// Zweite Farbe des KI-Rands, mit [ai] als Verlauf.
  final Color aiAccent;

  /// Schrift und Zeichen auf einer Fläche in [ai].
  final Color onAi;

  @override
  AppColors copyWith({
    Color? libraryGlow,
    Color? ai,
    Color? aiAccent,
    Color? onAi,
  }) => AppColors(
    libraryGlow: libraryGlow ?? this.libraryGlow,
    ai: ai ?? this.ai,
    aiAccent: aiAccent ?? this.aiAccent,
    onAi: onAi ?? this.onAi,
  );

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          libraryGlow: Color.lerp(libraryGlow, other.libraryGlow, t)!,
          ai: Color.lerp(ai, other.ai, t)!,
          aiAccent: Color.lerp(aiAccent, other.aiAccent, t)!,
          onAi: Color.lerp(onAi, other.onAi, t)!,
        );
}
