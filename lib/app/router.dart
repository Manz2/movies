import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/firebase/firebase_providers.dart';
import 'placeholder_screens.dart';

part 'router.g.dart';

/// Pfade der App. Routen tragen nur IDs/Parameter, keine Objekte.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const home = '/';
}

/// Ziel eines Redirects für den Auth-Zustand oder `null` (bleiben).
///
/// - Auth-Zustand noch unbekannt → Splash
/// - abgemeldet → Login
/// - angemeldet auf Splash/Login → Home
@visibleForTesting
String? authRedirect(AsyncValue<User?> auth, String location) {
  if (auth.isLoading && !auth.hasValue) {
    return location == Routes.splash ? null : Routes.splash;
  }
  final signedIn = auth.value != null;
  final onAuthPage = location == Routes.splash || location == Routes.login;
  if (!signedIn) return location == Routes.login ? null : Routes.login;
  if (onAuthPage) return Routes.home;
  return null;
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Brücke Riverpod → go_router: Redirect bei jeder Auth-Änderung neu
  // auswerten, ohne den Router neu zu bauen.
  final authChanges = ValueNotifier<AsyncValue<User?>>(
    ref.read(authStateProvider),
  );
  ref
    ..listen(authStateProvider, (_, next) => authChanges.value = next)
    ..onDispose(authChanges.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: authChanges,
    redirect: (_, state) =>
        authRedirect(authChanges.value, state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.login,
        builder: (_, _) => const PlaceholderLoginScreen(),
      ),
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const PlaceholderHomeScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
