import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/domain/media_ref.dart';
import '../features/auth/application/email_verification.dart';
import '../features/auth/presentation/auth_form_screen.dart';
import '../features/auth/presentation/verify_email_screen.dart';
import '../features/discover/presentation/discover_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/person/presentation/person_gallery_screen.dart';
import '../features/person/presentation/person_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/title/presentation/title_cast_screen.dart';
import '../features/title/presentation/title_details_screen.dart';
import '../features/title/presentation/title_gallery_screen.dart';
import '../features/watchlists/presentation/watchlists_screen.dart';
import 'splash_screen.dart';

part 'router.g.dart';

/// Pfade der App. Routen tragen nur IDs/Parameter, keine Objekte.
abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const passwordReset = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const home = '/';
  static const discover = '/discover';
  static const personPath = '/person/:id';
  static const personImagesPattern = '/person/:id/images';
  static const titlePattern = '/title/:type/:id';
  static const titleImagesPattern = '/title/:type/:id/images';
  static const titleCastPattern = '/title/:type/:id/cast';
  static const watchlists = '/watchlists';
  static const settings = '/settings';
  static const watchlistPath = '/watchlists/:id';

  static String person(int id) => '/person/$id';

  /// Fotos einer Person, beginnend beim Bild [start].
  static String personImages(int id, {int start = 0}) =>
      '${person(id)}/images?start=$start';

  static String title(MediaRef ref) => '/title/${ref.type.name}/${ref.tmdbId}';

  /// Vollständige Besetzung eines Titels.
  static String titleCast(MediaRef ref) => '${title(ref)}/cast';

  static String watchlist(String id) => '/watchlists/$id';

  /// Galerie eines Titels, beginnend beim Bild [start].
  static String titleImages(MediaRef ref, {int start = 0}) =>
      '${title(ref)}/images?start=$start';
}

/// Ziel eines Redirects für den Auth-Zustand oder `null` (bleiben).
@visibleForTesting
String? authRedirect(AuthDestination destination, String location) {
  final onSignedOutPage = switch (location) {
    Routes.login || Routes.passwordReset => true,
    _ => false,
  };
  final target = switch (destination) {
    AuthDestination.loading => Routes.splash,
    AuthDestination.signedOut => onSignedOutPage ? null : Routes.login,
    // Die Registrierung läuft auf der Anmeldeseite.
    AuthDestination.registering =>
      location == Routes.login ? null : Routes.splash,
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
          onResetPassword: () =>
              unawaited(context.push<void>(Routes.passwordReset)),
        ),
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
          onSelectEntry: (entry) =>
              unawaited(context.push<void>(Routes.title(entry.ref))),
          onOpenDiscover: () => unawaited(context.push<void>(Routes.discover)),
          onOpenWatchlists: () =>
              unawaited(context.push<void>(Routes.watchlists)),
          onOpenSettings: () => unawaited(context.push<void>(Routes.settings)),
        ),
      ),
      GoRoute(path: Routes.discover, builder: (_, _) => const DiscoverScreen()),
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
      GoRoute(
        path: Routes.personImagesPattern,
        builder: (_, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '');
          if (id == null || id <= 0) {
            return const InvalidPersonScreen();
          }
          final start = state.uri.queryParameters['start'] ?? '';
          return PersonGalleryScreen(
            personId: id,
            initialIndex: int.tryParse(start) ?? 0,
          );
        },
      ),
      GoRoute(
        path: Routes.titlePattern,
        builder: (_, state) {
          final type = state.pathParameters['type'] ?? '';
          final id = state.pathParameters['id'] ?? '';
          final mediaRef = MediaRef.tryFromParts(type, id);
          if (mediaRef == null) return const InvalidTitleRouteScreen();
          return TitleDetailsScreen(mediaRef: mediaRef);
        },
      ),
      GoRoute(
        path: Routes.titleImagesPattern,
        builder: (_, state) {
          final type = state.pathParameters['type'] ?? '';
          final id = state.pathParameters['id'] ?? '';
          final mediaRef = MediaRef.tryFromParts(type, id);
          if (mediaRef == null) return const InvalidTitleRouteScreen();
          final start = state.uri.queryParameters['start'] ?? '';
          return TitleGalleryScreen(
            mediaRef: mediaRef,
            initialIndex: int.tryParse(start) ?? 0,
          );
        },
      ),
      GoRoute(
        path: Routes.titleCastPattern,
        builder: (_, state) {
          final type = state.pathParameters['type'] ?? '';
          final id = state.pathParameters['id'] ?? '';
          final mediaRef = MediaRef.tryFromParts(type, id);
          if (mediaRef == null) return const InvalidTitleRouteScreen();
          return TitleCastScreen(mediaRef: mediaRef);
        },
      ),
      GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen()),
      GoRoute(
        path: Routes.watchlists,
        builder: (_, _) => const WatchlistsScreen(),
      ),
      GoRoute(
        path: Routes.watchlistPath,
        builder: (_, state) =>
            WatchlistsScreen(initialWatchlistId: state.pathParameters['id']),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
