import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../../core/error/app_logger.dart';
import '../../../l10n/app_localizations.dart';

part 'title_trailer_playback.g.dart';

enum TrailerPlaybackStatus { loading, started, autoplayBlocked, failed }

typedef TrailerPlayerBuilder = Widget Function(
  String videoId,
  bool playing,
  ValueChanged<TrailerPlaybackStatus> onStatusChanged,
);

@riverpod
TrailerPlayerBuilder trailerPlayer(Ref ref) {
  final logger = ref.watch(appLoggerProvider);
  return (videoId, playing, onStatusChanged) => _YoutubeTrailer(
    videoId: videoId,
    playing: playing,
    onStatusChanged: onStatusChanged,
    logger: logger,
  );
}

/// Lässt den Player erst bei der ersten Wiedergabe laden und behält danach
/// seine Position beim Drehen und beim Öffnen einer anderen Route.
class TitleTrailerPlayback extends ConsumerStatefulWidget {
  const TitleTrailerPlayback({
    required this.videoId,
    required this.fullscreen,
    required this.playing,
    required this.onOpenYoutube,
    super.key,
  });

  final String videoId;
  final bool fullscreen;
  final bool playing;
  final VoidCallback onOpenYoutube;

  @override
  ConsumerState<TitleTrailerPlayback> createState() =>
      _TitleTrailerPlaybackState();
}

class _TitleTrailerPlaybackState extends ConsumerState<TitleTrailerPlayback> {
  static const _fullscreenChannel = MethodChannel('movies/trailer_fullscreen');

  late bool _started = widget.playing;
  late final _logger = ref.read(appLoggerProvider);
  var _status = TrailerPlaybackStatus.loading;
  var _attempt = 0;
  Timer? _startupTimer;

  @override
  void initState() {
    super.initState();
    _updateTimeout();
    if (widget.playing) unawaited(_setImmersive(true));
  }

  @override
  void didUpdateWidget(TitleTrailerPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _started = _started || widget.playing;
    if (widget.playing != oldWidget.playing) {
      _updateTimeout();
      unawaited(_setImmersive(widget.playing));
    }
  }

  @override
  void dispose() {
    _startupTimer?.cancel();
    if (widget.playing) unawaited(_setImmersive(false));
    super.dispose();
  }

  Future<void> _setImmersive(bool enabled) async {
    if (kIsWeb) return;
    final logger = _logger;
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          await _fullscreenChannel.invokeMethod<void>('setImmersive', enabled);
        case TargetPlatform.iOS:
          await SystemChrome.setEnabledSystemUIMode(
            enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
          );
        default:
          break;
      }
    } on PlatformException catch (error, stackTrace) {
      logger.warning(
        'Trailer-Vollbild konnte nicht umgeschaltet werden',
        error,
        stackTrace,
      );
    } on MissingPluginException catch (error, stackTrace) {
      logger.warning(
        'Trailer-Vollbild ist auf dieser Plattform nicht verfügbar',
        error,
        stackTrace,
      );
    }
  }

  void _updateTimeout() {
    _startupTimer?.cancel();
    if (widget.playing && _status == TrailerPlaybackStatus.loading) {
      _startupTimer = Timer(const Duration(seconds: 15), () {
        ref
            .read(appLoggerProvider)
            .warning('Zeitlimit beim Start des YouTube-Trailers erreicht');
        _setStatus(TrailerPlaybackStatus.failed);
      });
    }
  }

  void _setStatus(TrailerPlaybackStatus status) {
    if (_status == status) return;
    setState(() => _status = status);
    _updateTimeout();
  }

  void _retry() {
    setState(() {
      _attempt++;
      _status = TrailerPlaybackStatus.loading;
    });
    _updateTimeout();
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return const SizedBox.shrink();

    final buildPlayer = ref.watch(trailerPlayerProvider);
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final attempt = _attempt;

    return Offstage(
      offstage: !widget.fullscreen,
      child: ColoredBox(
        color: colors.scrim,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: KeyedSubtree(
                key: ValueKey(attempt),
                child: TickerMode(
                  enabled: widget.playing,
                  child: buildPlayer(widget.videoId, widget.playing, (status) {
                    if (attempt == _attempt) _setStatus(status);
                  }),
                ),
              ),
            ),
            if (widget.playing && _status != TrailerPlaybackStatus.started)
              Material(
                color: colors.surface,
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.all(8),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    children: [
                      if (_status == TrailerPlaybackStatus.loading)
                        const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      Text(switch (_status) {
                        TrailerPlaybackStatus.loading =>
                          l10n.titleTrailerLoading,
                        TrailerPlaybackStatus.autoplayBlocked =>
                          l10n.titleTrailerTapToPlay,
                        _ => l10n.titleTrailerPlaybackError,
                      }),
                      if (_status == TrailerPlaybackStatus.failed)
                        OutlinedButton(
                          onPressed: _retry,
                          child: Text(l10n.retry),
                        ),
                      TextButton(
                        onPressed: widget.onOpenYoutube,
                        child: Text(l10n.titleTrailerOpenYoutube),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _YoutubeTrailer extends StatefulWidget {
  const _YoutubeTrailer({
    required this.videoId,
    required this.playing,
    required this.logger,
    required this.onStatusChanged,
  });

  final String videoId;
  final bool playing;
  final AppLogger logger;
  final ValueChanged<TrailerPlaybackStatus> onStatusChanged;

  @override
  State<_YoutubeTrailer> createState() => _YoutubeTrailerState();
}

class _YoutubeTrailerState extends State<_YoutubeTrailer> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.videoId,
    autoPlay: widget.playing,
    params: const YoutubePlayerParams(
      mute: false,
      showControls: false,
      showFullscreenButton: false,
    ),
  );
  late final StreamSubscription<YoutubePlayerValue> _subscription;
  var _hasHost = false;
  var _reportedStatus = TrailerPlaybackStatus.loading;

  @override
  void initState() {
    super.initState();
    _subscription = _controller.listen(_onPlayerValue);
    unawaited(_prepareHost());
  }

  Future<void> _prepareHost() async {
    try {
      // youtube_player 4.0.3 does not catch the pending host Future when
      // YoutubePlayer is disposed before host creation completes.
      // ignore: invalid_use_of_internal_member
      await _controller.host;
      if (mounted) setState(() => _hasHost = true);
    } on Object catch (error, stackTrace) {
      if (!mounted) return;
      widget.logger.warning(
        'YouTube-WebView konnte nicht starten',
        error,
        stackTrace,
      );
      widget.onStatusChanged(TrailerPlaybackStatus.failed);
    }
  }

  void _onPlayerValue(YoutubePlayerValue value) {
    final status = switch (value) {
      YoutubePlayerValue(loadError: _?) => TrailerPlaybackStatus.failed,
      YoutubePlayerValue(hasError: true) => TrailerPlaybackStatus.failed,
      YoutubePlayerValue(isAutoplayBlocked: true) =>
        TrailerPlaybackStatus.autoplayBlocked,
      YoutubePlayerValue(
        playerState: PlayerState.playing || PlayerState.ended,
      ) =>
        TrailerPlaybackStatus.started,
      _ => _reportedStatus,
    };
    if (status == _reportedStatus) return;
    _reportedStatus = status;
    if (status == TrailerPlaybackStatus.failed) {
      widget.logger.warning(
        'YouTube-Trailer konnte nicht abgespielt werden',
        value.loadError ?? value.error,
      );
    }
    widget.onStatusChanged(status);
  }

  @override
  void didUpdateWidget(_YoutubeTrailer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing == oldWidget.playing) return;
    if (widget.playing) {
      _controller.playVideo();
    } else {
      _controller.pauseVideo();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    _controller.pauseVideo();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasHost) return const SizedBox.shrink();
    return YoutubePlayer(
      controller: _controller,
      backgroundColor: Theme.of(context).colorScheme.scrim,
    );
  }
}
