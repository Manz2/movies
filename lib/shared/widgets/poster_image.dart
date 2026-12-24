import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/image_size.dart';

/// Zeigt ein TMDB-Poster in der passenden [ImageSize] mit [memCacheWidth] und
/// einem Platzhalter bei fehlendem Pfad oder Ladefehler.
class PosterImage extends StatelessWidget {
  const PosterImage({
    required this.posterPath,
    required this.size,
    required this.placeholderLabel,
    this.placeholderIcon = Icons.movie_outlined,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.loadingPlaceholder,
    this.fallback,
    this.loadingGrace,
    this.imageForeground,
    super.key,
  });

  final String? posterPath;
  final ImageSize size;
  final String placeholderLabel;
  final IconData placeholderIcon;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final Alignment alignment;

  /// Ersetzt den Platzhalter während des Ladens, samt eigener Semantik.
  final Widget? loadingPlaceholder;

  /// Ersetzt den Platzhalter bei fehlendem Pfad oder Ladefehler, samt eigener
  /// Semantik.
  final Widget? fallback;

  /// Schlägt das Laden fehl (z. B. im Flugmodus), zeigt das Widget für diese
  /// Zeit weiter den Lade-Platzhalter und versucht es erneut. Erst danach
  /// erscheint [fallback]. Ohne Wert gilt [fallback] sofort.
  final Duration? loadingGrace;

  /// Liegt nur über dem geladenen Bild, nicht über den Platzhaltern.
  final Decoration? imageForeground;

  @override
  Widget build(BuildContext context) {
    final url = size.url(posterPath);
    final memCacheWidth = _memCacheWidth(context);
    final iconPlaceholder = _PosterPlaceholder(
      label: placeholderLabel,
      icon: placeholderIcon,
      width: width,
      height: height,
    );
    Widget sized(Widget? custom) => custom == null
        ? iconPlaceholder
        : SizedBox(width: width, height: height, child: custom);
    final foreground = imageForeground;
    Widget cached(Key? key, Widget Function() onError) => CachedNetworkImage(
      key: key,
      imageUrl: url!,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      memCacheWidth: memCacheWidth,
      errorListener: (_) {},
      imageBuilder: foreground == null
          ? null
          : (_, provider) => DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: foreground,
              child: Image(
                // Der Builder erhält das Bild in voller Größe.
                image: ResizeImage.resizeIfNeeded(
                  memCacheWidth,
                  null,
                  provider,
                ),
                width: width,
                height: height,
                fit: fit,
                alignment: alignment,
              ),
            ),
      placeholder: (_, _) => sized(loadingPlaceholder),
      errorWidget: (_, _, _) => onError(),
    );
    final grace = loadingGrace;
    final child = url == null
        ? sized(fallback)
        : grace == null
        ? cached(null, () => sized(fallback))
        : GracefulImage(
            grace: grace,
            builder: (key, expired, onFailed) => cached(key, () {
              if (expired) return sized(fallback);
              onFailed();
              return sized(loadingPlaceholder);
            }),
          );

    return ClipRRect(borderRadius: borderRadius, child: child);
  }

  int _memCacheWidth(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final configuredWidth = width;
    final logicalWidth = configuredWidth != null && configuredWidth.isFinite
        ? configuredWidth
        : _fallbackLogicalWidth(size);
    final pixels = (logicalWidth * dpr).round();
    final maxWidth = _maxWidthForSize(size);
    if (pixels <= 0) return maxWidth;
    return pixels > maxWidth ? maxWidth : pixels;
  }

  static double _fallbackLogicalWidth(ImageSize size) => switch (size) {
    ImageSize.w92 => 92,
    ImageSize.w185 => 185,
    ImageSize.w300 => 150,
    ImageSize.w342 => 180,
    ImageSize.w500 => 250,
    ImageSize.w780 => 390,
    ImageSize.w1280 => 640,
    ImageSize.original => 500,
  };

  static int _maxWidthForSize(ImageSize size) => switch (size) {
    ImageSize.w92 => 92,
    ImageSize.w185 => 185,
    ImageSize.w300 => 300,
    ImageSize.w342 => 342,
    ImageSize.w500 => 500,
    ImageSize.w780 => 780,
    ImageSize.w1280 => 1280,
    ImageSize.original => 1000,
  };
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder({
    required this.label,
    required this.icon,
    this.width,
    this.height,
  });

  final String label;
  final IconData icon;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: ColoredBox(
        color: colorScheme.surfaceContainerHighest,
        child: SizedBox(
          width: width,
          height: height,
          child: Center(child: Icon(icon, color: colorScheme.onSurfaceVariant)),
        ),
      ),
    );
  }
}

/// Wiederholt das Laden eines Bildes, solange die Gnadenfrist [grace] läuft.
///
/// [builder] bekommt einen Schlüssel, der pro Versuch wechselt, ob die Frist
/// abgelaufen ist und einen Rückruf für „Laden gescheitert“.
class GracefulImage extends StatefulWidget {
  const GracefulImage({required this.grace, required this.builder, super.key});

  final Duration grace;
  final Widget Function(Key key, bool expired, VoidCallback onFailed) builder;

  @override
  State<GracefulImage> createState() => GracefulImageState();
}

class GracefulImageState extends State<GracefulImage> {
  static const _retryInterval = Duration(seconds: 3);

  late final Timer _expiry;
  Timer? _retry;
  var _attempt = 0;
  var _expired = false;

  @override
  void initState() {
    super.initState();
    _expiry = Timer(widget.grace, () {
      _retry?.cancel();
      if (mounted) setState(() => _expired = true);
    });
  }

  @override
  void dispose() {
    _expiry.cancel();
    _retry?.cancel();
    super.dispose();
  }

  void _onFailed() {
    _retry ??= Timer(_retryInterval, () {
      _retry = null;
      if (mounted && !_expired) setState(() => _attempt++);
    });
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(ValueKey(_attempt), _expired, _onFailed);
}
