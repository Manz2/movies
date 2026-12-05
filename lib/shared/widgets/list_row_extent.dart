import 'package:flutter/widgets.dart';

/// Feste Zeilenhöhe, die mit großer Schrift mitwächst (nie kleiner als [base]).
double listRowExtent(BuildContext context, double base) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  return scale > 1 ? base * scale : base;
}
