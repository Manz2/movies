import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/auth/application/email_verification.dart';
import '../features/auth/presentation/auth_form_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/discover/presentation/discover_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/person/presentation/person_screen.dart';
import 'placeholder_screens.dart';

part 'router.g.dart';

/// Pfade der App. Routen tragen nur IDs/Parameter, keine Objekte.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const passwordReset = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const home = '/';
  static const discover = '/discover';
  static const personPath = '/person/:id';

  static String person(int id) => '/person/$id';
}

/// Ziel eines Redirects für den Auth-Zustand oder `null` (bleiben).
@visibleForTesting
String? authRedirect(AuthDestination destination, String location) {
  final onSignedOutPage = switch (location) {
    Routes.login || Routes.register || Routes.passwordReset => true,
    _ => false,
  };
  final target = switch (destination) {
    AuthDestination.loading => Routes.splash,
    AuthDestination.signedOut => onSignedOutPage ? null : Routes.login,
    AuthDestination.registering =>
      location == Routes.register ? null : Routes.splash,
    AuthDestination.verifyRequired ||
    AuthDestination.verifyOptional => Routes.verifyEmail,
    AuthDestination.verifyPrompted =>
      onSignedOutPage || location == Routes.splash ? Routes.home : null,
    AuthDestination.home =>
      onSignedOutPage ||
              location == Routes.splash ||
              location == Routes.verifyEmail
          ? Routes.home
          : null,
  };
  return target == location ? null : target;
}

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  // Brücke Riverpod → go_router: Redirect bei jeder Auth-Änderung neu
  // auswerten, ohne den Router neu zu bauen.
  final authChanges = ValueNotifier(ref.read(authDestinationProvider));
  ref
    ..listen(authDestinationProvider, (_, next) => authChanges.value = next)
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
        builder: (context, _) => LoginScreen(
          onRegister: () => unawaited(context.push<void>(Routes.register)),
          onResetPassword: () =>
              unawaited(context.push<void>(Routes.passwordReset)),
        ),
      ),
      GoRoute(
        path: Routes.register,
        builder: (_, _) => const RegistrationScreen(),
      ),
      GoRoute(
        path: Routes.passwordReset,
        builder: (_, _) => const PasswordResetScreen(),
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (context, _) =>
            VerifyEmailScreen(onContinue: () => context.go(Routes.home)),
      ),
      GoRoute(
        path: Routes.home,
        builder: (context, _) => LibraryScreen(
          onOpenDiscover: () => unawaited(context.push<void>(Routes.discover)),
        ),
      ),
      GoRoute(
        path: Routes.discover,
        builder: (_, _) => const DiscoverScreen(),
      ),
      GoRoute(
        path: Routes.personPath,
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const InvalidPersonScreen();
          }
          return PersonScreen(personId: id);
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
