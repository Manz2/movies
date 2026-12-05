import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/alerts/application/push_providers.dart';
import '../features/auth/application/email_verification.dart';
import 'router.dart';

part 'push_navigation.g.dart';

/// Öffnet nach einem Tap auf eine Benachrichtigung die Detailseite, sobald die
/// Anmeldung feststeht. Wird von der App einmal beobachtet.
@Riverpod(keepAlive: true)
void pushNavigation(Ref ref) {
  bool ready() => switch (ref.read(authDestinationProvider)) {
    AuthDestination.home || AuthDestination.verifyPrompted => true,
    _ => false,
  };

  void schedule() {
    if (ref.read(pendingPushTargetProvider) == null || !ready()) return;
    // Erst nach dem Frame: dann hat der Router den Auth-Redirect ausgeführt.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!ref.mounted || !ready()) return;
        final target = ref.read(pendingPushTargetProvider.notifier).consume();
        if (target == null) return;
        final router = ref.read(routerProvider);
        final current = router.routerDelegate.currentConfiguration;
        final location = current.isEmpty ? '' : current.last.matchedLocation;
        // Beim Kaltstart liegt die Startseite unter der Detailseite.
        if (location.isEmpty ||
            location == Routes.splash ||
            location == Routes.verifyEmail) {
          router.go(Routes.home);
        }
        unawaited(router.push<void>(Routes.title(target)));
      })
      ..ensureVisualUpdate();
  }

  ref
    ..listen(pendingPushTargetProvider, (_, _) => schedule())
    ..listen(
      authDestinationProvider,
      (_, _) => schedule(),
      fireImmediately: true,
    );
}
