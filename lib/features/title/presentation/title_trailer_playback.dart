import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:youtube_player/youtube_player.dart';

import '../../../core/error/app_logger.dart';
import '../../../l10n/app_localizations.dart';
import 'trailer_loading_animation.dart';

part 'title_trailer_playback.g.dart';

enum TrailerPlaybackStatus {
  loading,
  ready,
  started,
  autoplayBlocked,
  failed,
  ended,
}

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
      if (widget.playing && _status == TrailerPlaybackStatus.ended) {
        _resetPlayer();
      }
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
    final waitingForStart =
        _status == TrailerPlaybackStatus.loading ||
        _status == TrailerPlaybackStatus.ready;
    if (!widget.playing || !waitingForStart) {
      _startupTimer?.cancel();
      _startupTimer = null;
      return;
    }
    _startupTimer ??= Timer(const Duration(seconds: 15), () {
      _logger.warning('Zeitlimit beim Start des YouTube-Trailers erreicht');
      _setStatus(TrailerPlaybackStatus.failed);
    });
  }

  void _setStatus(TrailerPlaybackStatus status) {
    if (_status == status) return;
    setState(() => _status = status);
    _updateTimeout();
  }

  void _retry() {
    setState(_resetPlayer);
    _updateTimeout();
  }

  void _resetPlayer() {
    _attempt++;
    _status = TrailerPlaybackStatus.loading;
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
        child: Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: _status == TrailerPlaybackStatus.ended,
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
            if (widget.playing && _status == TrailerPlaybackStatus.loading)
              const IgnorePointer(child: TrailerLoadingAnimation()),
            if (widget.playing &&
                (_status == TrailerPlaybackStatus.autoplayBlocked ||
                    _status == TrailerPlaybackStatus.failed))
              SafeArea(
                minimum: const EdgeInsets.all(8),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          if (_status == TrailerPlaybackStatus.autoplayBlocked)
                            Text(l10n.titleTrailerTapToPlay)
                          else ...[
                            Text(l10n.titleTrailerPlaybackError),
                            OutlinedButton(
                              onPressed: _retry,
                              child: Text(l10n.retry),
                            ),
                          ],
                          TextButton(
                            onPressed: widget.onOpenYoutube,
                            child: Text(l10n.titleTrailerOpenYoutube),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.playing && _status == TrailerPlaybackStatus.ended)
              Center(
                child: FilledButton.icon(
                  onPressed: _retry,
                  icon: const Icon(Icons.replay),
                  label: Text(l10n.titleTrailerReplay),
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
  static const _playerAspectRatio = 16 / 9;
  static const _cinemaAspectRatio = 2.39;

  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.videoId,
    params: const YoutubePlayerParams(
      showControls: false,
      showFullscreenButton: false,
      strictRelatedVideos: true,
    ),
    elementVisibility: kIsWeb ? null : _isPlayerElementVisible,
  );
  late final StreamSubscription<YoutubePlayerValue> _subscription;
  var _hasHost = false;
  var _ready = false;
  var _triedMutedAutoplay = false;
  var _reportedStatus = TrailerPlaybackStatus.loading;

  static bool _isPlayerElementVisible(PlayerElement element) =>
      switch (element) {
        PlayerElement.title ||
        PlayerElement.channel ||
        PlayerElement.watchLaterButton ||
        PlayerElement.shareButton ||
        PlayerElement.copyLinkButton ||
        PlayerElement.moreVideos ||
        PlayerElement.relatedVideo => false,
        _ => true,
      };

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
      _reportStatus(TrailerPlaybackStatus.failed);
    }
  }

  void _onPlayerValue(YoutubePlayerValue value) {
    if (!mounted) return;
    if (value.isReady && !_ready) {
      _ready = true;
      if (widget.playing) _controller.playVideo();
    }

    if (widget.playing && value.isAutoplayBlocked && !_triedMutedAutoplay) {
      _triedMutedAutoplay = true;
      _controller.mute();
      _controller.playVideo();
    }

    final status = switch (value) {
      YoutubePlayerValue(loadError: _?) => TrailerPlaybackStatus.failed,
      YoutubePlayerValue(hasError: true) => TrailerPlaybackStatus.failed,
      YoutubePlayerValue(playerState: PlayerState.playing) =>
        TrailerPlaybackStatus.started,
      YoutubePlayerValue(playerState: PlayerState.ended) =>
        TrailerPlaybackStatus.ended,
      YoutubePlayerValue(isAutoplayBlocked: true) =>
        TrailerPlaybackStatus.autoplayBlocked,
      YoutubePlayerValue(isReady: true)
          when _reportedStatus == TrailerPlaybackStatus.loading =>
        TrailerPlaybackStatus.ready,
      _ => _reportedStatus,
    };
    if (status == TrailerPlaybackStatus.failed && status != _reportedStatus) {
      widget.logger.warning(
        'YouTube-Trailer konnte nicht abgespielt werden',
        value.loadError ?? value.error,
      );
    }
    _reportStatus(status);
  }

  void _reportStatus(TrailerPlaybackStatus status) {
    if (status == _reportedStatus) return;
    _reportedStatus = status;
    widget.onStatusChanged(status);
  }

  @override
  void didUpdateWidget(_YoutubeTrailer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_ready || widget.playing == oldWidget.playing) return;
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
    final l10n = AppLocalizations.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = constraints.biggest;
              var playerSize = viewport;
              if (widget.playing &&
                  _reportedStatus == TrailerPlaybackStatus.started) {
                // Fit a scope picture embedded in a 16:9 player to the screen.
                final width = math.max(
                  viewport.width,
                  viewport.height * _cinemaAspectRatio,
                );
                playerSize = Size(width, width / _playerAspectRatio);
              }
              return OverflowBox(
                minWidth: playerSize.width,
                maxWidth: playerSize.width,
                minHeight: playerSize.height,
                maxHeight: playerSize.height,
                child: YoutubePlayer(
                  controller: _controller,
                  aspectRatio: _playerAspectRatio,
                  backgroundColor: Theme.of(context).colorScheme.scrim,
                ),
              );
            },
          ),
        ),
        YoutubeValueBuilder(
          controller: _controller,
          builder: (context, value) {
            if (!widget.playing || !_triedMutedAutoplay || !value.isMuted) {
              return const SizedBox.shrink();
            }
            return SafeArea(
              minimum: const EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.bottomRight,
                child: IconButton.filledTonal(
                  tooltip: l10n.titleTrailerUnmute,
                  onPressed: _controller.unMute,
                  icon: const Icon(Icons.volume_off),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
