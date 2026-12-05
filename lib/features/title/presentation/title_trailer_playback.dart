import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:youtube_player/youtube_player.dart';

part 'title_trailer_playback.g.dart';

typedef TrailerPlayerBuilder = Widget Function(String videoId, bool playing);

@riverpod
TrailerPlayerBuilder trailerPlayer(Ref ref) =>
    (videoId, playing) => _YoutubeTrailer(videoId: videoId, playing: playing);

/// Lässt den Player erst bei der ersten Wiedergabe laden und behält danach
/// seine Position beim Drehen und beim Öffnen einer anderen Route.
class TitleTrailerPlayback extends ConsumerStatefulWidget {
  const TitleTrailerPlayback({
    required this.videoId,
    required this.fullscreen,
    required this.playing,
    super.key,
  });

  final String videoId;
  final bool fullscreen;
  final bool playing;

  @override
  ConsumerState<TitleTrailerPlayback> createState() =>
      _TitleTrailerPlaybackState();
}

class _TitleTrailerPlaybackState extends ConsumerState<TitleTrailerPlayback> {
  late bool _started = widget.playing;

  @override
  void didUpdateWidget(TitleTrailerPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _started = _started || widget.playing;
  }

  @override
  Widget build(BuildContext context) {
    if (!_started) return const SizedBox.shrink();

    final buildPlayer = ref.watch(trailerPlayerProvider);
    return Offstage(
      offstage: !widget.fullscreen,
      child: ColoredBox(
        color: Theme.of(context).colorScheme.scrim,
        child: SafeArea(
          child: Center(child: buildPlayer(widget.videoId, widget.playing)),
        ),
      ),
    );
  }
}

class _YoutubeTrailer extends StatefulWidget {
  const _YoutubeTrailer({required this.videoId, required this.playing});

  final String videoId;
  final bool playing;

  @override
  State<_YoutubeTrailer> createState() => _YoutubeTrailerState();
}

class _YoutubeTrailerState extends State<_YoutubeTrailer> {
  late final _controller = YoutubePlayerController.fromVideoId(
    videoId: widget.videoId,
    autoPlay: widget.playing,
    params: const YoutubePlayerParams(mute: true, showFullscreenButton: false),
  );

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
    _controller.pauseVideo();
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => YoutubePlayer(
    controller: _controller,
    backgroundColor: Theme.of(context).colorScheme.scrim,
  );
}
