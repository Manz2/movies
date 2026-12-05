import 'package:material_ui/material_ui.dart';

/// FSK-Logo der Freigabe [rating] (`0`, `6`, `12`, `16`, `18`): farbig, wenn
/// [active], sonst grau.
class FskLogo extends StatelessWidget {
  const FskLogo({
    required this.rating,
    this.active = true,
    this.size = 56,
    super.key,
  });

  final String rating;
  final bool active;
  final double size;

  static String asset(String rating, {required bool active}) =>
      'assets/images/FSK$rating${active ? '' : '-bw'}.png';

  @override
  Widget build(BuildContext context) => Image.asset(
    asset(rating, active: active),
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}
