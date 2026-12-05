import 'package:material_ui/material_ui.dart';

/// Farben eines Designs, für die das `ColorScheme` keine Rolle hat.
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.libraryGlow});

  /// Schein um Poster, die in der eigenen Bibliothek sind.
  final Color libraryGlow;

  @override
  AppColors copyWith({Color? libraryGlow}) =>
      AppColors(libraryGlow: libraryGlow ?? this.libraryGlow);

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(libraryGlow: Color.lerp(libraryGlow, other.libraryGlow, t)!);
}
