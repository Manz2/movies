import 'package:clock/clock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock_provider.g.dart';

/// Aktuelle Zeit; in Tests per Override steuerbar.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => const Clock();
