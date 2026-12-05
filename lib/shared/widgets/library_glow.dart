import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';

/// Weicher grüner Schein um ein Poster, das in der eigenen Bibliothek ist.
///
/// Der Schein liegt außerhalb von [child]; umgebende Listen brauchen Abstand,
/// damit er nicht abgeschnitten wird.
class LibraryGlow extends StatelessWidget {
  const LibraryGlow({
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    super.key,
  });

  final Widget child;
  final BorderRadius borderRadius;

  static const _onDark = Color(0xFF6EE796);
  static const _onLight = Color(0xFF16A34A);

  /// Farbe des Designs; ohne Design-Theme heller Schein auf dunklem Grund,
  /// satter auf hellem.
  static List<BoxShadow> shadowsFor(ThemeData theme) {
    final color =
        theme.extension<AppColors>()?.libraryGlow ??
        (theme.brightness == Brightness.dark ? _onDark : _onLight);
    return [
      BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 5),
      BoxShadow(
        color: color.withValues(alpha: 0.32),
        blurRadius: 15,
        spreadRadius: 2,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: borderRadius,
      boxShadow: shadowsFor(Theme.of(context)),
    ),
    child: child,
  );
}
