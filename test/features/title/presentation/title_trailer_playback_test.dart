import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:movies/features/title/presentation/title_trailer_playback.dart';
import 'package:movies/l10n/app_localizations.dart';
// The fake implements the platform interface used by youtube_player.
// ignore: depend_on_referenced_packages
import 'package:youtube_player_platform_interface/youtube_player_platform_interface.dart';

class _FakeYoutubePlatform extends YoutubePlayerPlatform {
  final connection = Completer<YoutubePlayerHost>();
  late YoutubeHostParams params;

  @override
  Future<YoutubePlayerHost> createHost(YoutubeHostParams params) {
    this.params = params;
    return connection.future;
  }
}

final class _FakeYoutubeHost extends BridgeHost {
  final calls = <String>[];

  @override
  bool get supportsElementControl => true;

  @override
  Widget buildView({
    Set<Factory<OneSequenceGestureRecognizer>> gestureRecognizers = const {},
  }) => Center(
    child: TextButton(
      onPressed: () => event('state', {'s': 1}),
      child: const Text('Play'),
    ),
  );

  void event(String name, [Object? data]) {
    receiveFromPage(jsonEncode({'e': name, 'd': data}));
  }

  @override
  void sendToPage(String json) {
    final message = jsonDecode(json) as Map<String, Object?>;
    calls.add(message['m']! as String);
  }

  @override
  void disposeNative() {}

  @override
  void exitFullscreen() {}

  @override
  void setBackgroundColor(Color color) {}
}

void main() {
  testWidgets(
    'iOS starts with sound, exposes Play and clears the fallback after a late start',
    variant: const TargetPlatformVariant({TargetPlatform.iOS}),
    (tester) async {
      final platform = _FakeYoutubePlatform();
      final host = _FakeYoutubeHost();
      YoutubePlayerPlatform.instance = platform;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TitleTrailerPlayback(
              videoId: 'dgC9Q0uhX70',
              fullscreen: true,
              playing: true,
              onOpenYoutube: () {},
            ),
          ),
        ),
      );

      final loading = find.bySemanticsLabel('Trailer wird geladen …');
      final youtube = find.byTooltip('Trailer auf YouTube öffnen');
      expect(loading, findsOneWidget);
      expect(platform.params.playerVars['mute'], 0);
      platform.connection.complete(host);
      await tester.pumpAndSettle();
      expect(loading, findsNothing);
      expect(find.text('Play').hitTestable(), findsOneWidget);

      host.event('ready');
      await tester.pumpAndSettle();
      expect(host.calls, ['unMute', 'playVideo']);
      host.event('autoplayBlocked');
      await tester.pump();
      expect(find.text('Play').hitTestable(), findsOneWidget);
      expect(host.calls, ['unMute', 'playVideo']);
      await tester.pump(const Duration(seconds: 15));
      expect(youtube, findsOneWidget);

      host.event('loadError', 'Temporary WebView error');
      await tester.pump();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(youtube, findsNothing);

      host.event('state', {'s': 2});
      host.event('loadError', 'Another late WebView error');
      await tester.pumpAndSettle();
      expect(youtube, findsOneWidget);
      host.event('tick', [1, 0.2, 60, 100, 0]);
      await tester.pumpAndSettle();
      expect(youtube, findsNothing);
    },
  );
}
