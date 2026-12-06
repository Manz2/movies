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

enum TrailerPlaybackStatus { loading, attached, ready, started, failed, ended }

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
  var _startupTimedOut = false;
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
    if (!widget.playing || !_waitingForStart || _startupTimedOut) {
      _startupTimer?.cancel();
      _startupTimer = null;
      return;
    }
    _startupTimer ??= Timer(const Duration(seconds: 15), () {
      _startupTimer = null;
      _logger.warning('Zeitlimit beim Start des YouTube-Trailers erreicht');
      setState(() => _startupTimedOut = true);
    });
  }

  bool get _waitingForStart =>
      _status == TrailerPlaybackStatus.loading ||
      _status == TrailerPlaybackStatus.attached ||
      _status == TrailerPlaybackStatus.ready;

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
    _startupTimedOut = false;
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
            if (widget.playing &&
                _status == TrailerPlaybackStatus.loading &&
                !_startupTimedOut)
              const IgnorePointer(child: TrailerLoadingAnimation()),
            if (widget.playing &&
                (_status == TrailerPlaybackStatus.failed ||
                    (_waitingForStart && _startupTimedOut)))
              SafeArea(
                minimum: const EdgeInsets.all(8),
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Semantics(
                    label: l10n.titleTrailerPlaybackError,
                    liveRegion: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.filledTonal(
                          tooltip: l10n.retry,
                          onPressed: _retry,
                          icon: const Icon(Icons.refresh),
                        ),
                        IconButton.filledTonal(
                          tooltip: l10n.titleTrailerOpenYoutube,
                          onPressed: widget.onOpenYoutube,
                          icon: const Icon(Icons.open_in_new),
                        ),
                      ],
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

  late final _isIOS = defaultTargetPlatform == TargetPlatform.iOS;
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
  late final StreamSubscription<YoutubeVideoState> _positionSubscription;
  var _hasHost = false;
  var _ready = false;
  var _requestedPlayback = false;
  YoutubeLoadError? _lastLoadError;
  var _lastPlaybackError = YoutubeError.none;
  Duration _lastPosition = Duration.zero;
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
    _positionSubscription = _controller.videoStateStream.listen((state) {
      final advanced = state.position > _lastPosition;
      _lastPosition = state.position;
      if (mounted &&
          widget.playing &&
          advanced &&
          _reportedStatus != TrailerPlaybackStatus.ended) {
        _reportStatus(TrailerPlaybackStatus.started);
      }
    });
    unawaited(_prepareHost());
  }

  Future<void> _prepareHost() async {
    try {
      // youtube_player 4.0.3 does not catch the pending host Future when
      // YoutubePlayer is disposed before host creation completes.
      // ignore: invalid_use_of_internal_member
      await _controller.host;
      if (!mounted) return;
      setState(() => _hasHost = true);
      // The Play button can appear before iOS delivers the ready event.
      if (_isIOS && _reportedStatus == TrailerPlaybackStatus.loading) {
        _reportStatus(TrailerPlaybackStatus.attached);
      }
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
      if (widget.playing) unawaited(_play());
    }

    // The controller keeps loadError even after the player recovers.
    final newLoadError =
        value.loadError != null && value.loadError != _lastLoadError;
    final newPlaybackError =
        value.hasError && value.error != _lastPlaybackError;
    _lastLoadError = value.loadError;
    _lastPlaybackError = value.error;
    final status = switch (value) {
      YoutubePlayerValue(playerState: PlayerState.playing) =>
        TrailerPlaybackStatus.started,
      YoutubePlayerValue(playerState: PlayerState.ended) =>
        TrailerPlaybackStatus.ended,
      _ when newLoadError || newPlaybackError => TrailerPlaybackStatus.failed,
      YoutubePlayerValue(isReady: true)
          when _reportedStatus == TrailerPlaybackStatus.loading ||
              _reportedStatus == TrailerPlaybackStatus.attached =>
        TrailerPlaybackStatus.ready,
      _ => _reportedStatus,
    };
    if (status == TrailerPlaybackStatus.failed && status != _reportedStatus) {
      widget.logger.warning(
        'YouTube-Trailer konnte nicht abgespielt werden',
        newLoadError ? value.loadError : value.error,
      );
    }
    _reportStatus(status);
  }

  Future<void> _play() async {
    if (_isIOS && !_requestedPlayback) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !widget.playing || _requestedPlayback) return;
    }
    _requestedPlayback = true;
    _controller.unMute();
    _controller.playVideo();
  }

  void _reportStatus(TrailerPlaybackStatus status) {
    if (status == _reportedStatus) return;
    _reportedStatus = status;
    widget.onStatusChanged(status);
  }

  @override
  void didUpdateWidget(_YoutubeTrailer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing == oldWidget.playing) return;
    if (!widget.playing) {
      _controller.pauseVideo();
    } else if (_ready) {
      unawaited(_play());
    }
  }

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    unawaited(_positionSubscription.cancel());
    _controller.pauseVideo();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasHost) return const SizedBox.shrink();
    return ClipRect(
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
    );
  }
}
