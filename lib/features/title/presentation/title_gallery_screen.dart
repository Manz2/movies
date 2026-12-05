import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_image.dart';
import '../application/title_actions.dart';
import '../application/title_providers.dart';
import 'title_labels.dart';

/// Szenenbilder eines Titels im Vollbild (`/title/:type/:id/images`).
///
/// Liegt als eigene Route über der Detailseite. Dadurch lassen sich Bilder im
/// Querformat ansehen, ohne dass dort der Trailer startet (D11).
class TitleGalleryScreen extends ConsumerWidget {
  const TitleGalleryScreen({
    required this.mediaRef,
    this.initialIndex = 0,
    super.key,
  });

  final MediaRef mediaRef;
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(titleDetailsProvider(mediaRef));

    // Immer dunkel, damit Bilder und Bedienelemente auch im hellen Theme
    // vor Schwarz stehen.
    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Theme.of(context).colorScheme.primary,
          brightness: Brightness.dark,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
      child: switch (details) {
        AsyncData(:final value) when value.galleryPaths.isNotEmpty => _Gallery(
          paths: value.galleryPaths,
          initialIndex: initialIndex,
        ),
        AsyncData() => _GalleryMessage(message: l10n.titleGalleryEmpty),
        AsyncError(:final error) => _GalleryMessage(
          message: titleErrorMessage(l10n, error),
          onRetry: () =>
              ref.read(titleActionsProvider.notifier).retryDetails(mediaRef),
        ),
        _ => const _GalleryMessage(),
      },
    );
  }
}

/// Leerer, ladender oder fehlerhafter Zustand.
class _GalleryMessage extends StatelessWidget {
  const _GalleryMessage({this.message, this.onRetry});

  /// Ohne Text wird der Ladeindikator gezeigt.
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: message == null
              ? CircularProgressIndicator(semanticsLabel: l10n.loading)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message!, textAlign: TextAlign.center),
                    if (onRetry != null) ...[
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: onRetry,
                        child: Text(l10n.retry),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Gallery extends StatefulWidget {
  const _Gallery({required this.paths, required this.initialIndex});

  final List<String> paths;
  final int initialIndex;

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  static const _thumbWidth = 72.0;
  static const _thumbHeight = 44.0;
  static const _thumbGap = 8.0;

  late int _index = widget.initialIndex.clamp(0, widget.paths.length - 1);
  late final _pages = PageController(initialPage: _index);
  late final _thumbs = ScrollController(
    initialScrollOffset:
        (_index - 2).clamp(0, widget.paths.length) * (_thumbWidth + _thumbGap),
  );

  /// Solange gezoomt ist, verschiebt Wischen das Bild statt zu blättern.
  var _zoomed = false;

  @override
  void dispose() {
    _pages.dispose();
    _thumbs.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _index = index;
      _zoomed = false;
    });
    if (!_thumbs.hasClients) return;
    final position = _thumbs.position;
    final target =
        index * (_thumbWidth + _thumbGap) -
        (position.viewportDimension - _thumbWidth) / 2;
    unawaited(
      _thumbs.animateTo(
        target.clamp(0, position.maxScrollExtent),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = widget.paths.length;
    // Im Querformat gehört die ganze Höhe dem Bild.
    final showThumbs =
        count > 1 && MediaQuery.orientationOf(context) == Orientation.portrait;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: const CloseButton(),
        title: Text(
          l10n.titleGalleryPosition(_index + 1, count),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                onPageChanged: _onPageChanged,
                itemCount: count,
                itemBuilder: (_, index) => _ZoomableImage(
                  path: widget.paths[index],
                  label: l10n.titleGalleryImage(index + 1, count),
                  onZoomChanged: (zoomed) {
                    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
                  },
                ),
              ),
            ),
            if (showThumbs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  height: _thumbHeight,
                  child: ListView.separated(
                    controller: _thumbs,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    itemCount: count,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: _thumbGap),
                    itemBuilder: (_, index) => _Thumbnail(
                      path: widget.paths[index],
                      width: _thumbWidth,
                      height: _thumbHeight,
                      selected: index == _index,
                      label: l10n.titleGalleryOpen(index + 1, count),
                      onTap: () => _pages.jumpToPage(index),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZoomableImage extends StatefulWidget {
  const _ZoomableImage({
    required this.path,
    required this.label,
    required this.onZoomChanged,
  });

  final String path;
  final String label;
  final ValueChanged<bool> onZoomChanged;

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _transformation = TransformationController();
  var _zoomed = false;

  @override
  void initState() {
    super.initState();
    _transformation.addListener(_onTransform);
  }

  @override
  void dispose() {
    _transformation.dispose();
    super.dispose();
  }

  void _onTransform() {
    final zoomed = _transformation.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed == _zoomed) return;
    setState(() => _zoomed = zoomed);
    widget.onZoomChanged(zoomed);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: widget.label,
      child: LayoutBuilder(
        builder: (_, constraints) => InteractiveViewer(
          transformationController: _transformation,
          panEnabled: _zoomed,
          maxScale: 4,
          child: PosterImage(
            posterPath: widget.path,
            size: ImageSize.w1280,
            placeholderLabel: widget.label,
            placeholderIcon: Icons.image_outlined,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            borderRadius: BorderRadius.zero,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({
    required this.path,
    required this.width,
    required this.height,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final String path;
  final double width;
  final double height;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          foregroundDecoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(6)),
            border: selected ? Border.all(color: Colors.white, width: 2) : null,
            color: selected ? null : const Color(0x73000000),
          ),
          child: PosterImage(
            posterPath: path,
            size: ImageSize.w300,
            placeholderLabel: label,
            placeholderIcon: Icons.image_outlined,
            width: width,
            height: height,
            borderRadius: const BorderRadius.all(Radius.circular(6)),
          ),
        ),
      ),
    );
  }
}
