import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'title_external_launcher.g.dart';

/// Funktion zum Öffnen externer Links (YouTube-Trailer, JustWatch/TMDB).
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

@Riverpod(keepAlive: true)
ExternalUrlLauncher externalUrlLauncher(Ref ref) =>
    (uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
