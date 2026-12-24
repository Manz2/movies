import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/image_size.dart';
import 'poster_image.dart';

/// Wie weit Titel und Metadaten in das untere Ende des Kopfbilds ragen.
const heroOverlap = 96.0;

/// Höhe des Kopfbilds für die Breite [width].
double heroHeight(double width) => (width * 1.1).clamp(340.0, 540.0);

/// Wie weit die Überschrift in den unteren Rand eines Hochformatbilds ragt.
const portraitHeroOverlap = 40.0;

/// Verlauf, der den oberen Teil eines Hochformatbilds sichtbar lässt.
const portraitHeroFadeStops = [0.68, 0.88, 1.0];

/// Möglichst das ganze Hochformat (2:3), höchstens drei Viertel des Bildschirms.
double portraitHeroHeight(Size screen) =>
    math.min(screen.width * 1.5, screen.height * 0.75);

/// Bild über die volle Breite, unten in die Fläche der Seite verlaufend.
///
/// Bild und Platzhalter teilen sich beim Laden dieselbe Fläche, damit die
/// Seite nicht springt.
class HeroImage extends StatelessWidget {
  const HeroImage({
    required this.imagePath,
    required this.height,
    required this.placeholderLabel,
    this.placeholderIcon = Icons.movie_outlined,
    this.alignment = Alignment.center,
    this.fadeStops = const [0.4, 0.72, 1],
    this.loadingPlaceholder,
    this.fallback,
    this.loadingGrace,
    super.key,
  });

  final String? imagePath;
  final double height;
  final String placeholderLabel;
  final IconData placeholderIcon;

  /// Bestimmt den sichtbaren Ausschnitt, z. B. oben für Porträts.
  final Alignment alignment;

  /// Anteile der Höhe, an denen der untere Verlauf beginnt, überwiegend deckt
  /// und endet.
  final List<double> fadeStops;

  /// Siehe [PosterImage.loadingPlaceholder] und [PosterImage.fallback].
  final Widget? loadingPlaceholder;
  final Widget? fallback;

  /// Siehe [PosterImage.loadingGrace].
  final Duration? loadingGrace;

  /// Dunkelt oben ab, damit Statusleiste und AppBar-Symbole lesbar bleiben.
  static const _topScrim = BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment(0, -0.45),
      colors: [Color(0x8C000000), Color(0x00000000)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final surface = colorScheme.surface;
    // Dunkle Platzhalter brauchen keine Abdunklung; über ihnen zeigte der
    // Verlauf nur farbige Streifen.
    final dark = colorScheme.brightness == Brightness.dark;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PosterImage(
            posterPath: imagePath,
            size: ImageSize.w780,
            placeholderLabel: placeholderLabel,
            placeholderIcon: placeholderIcon,
            width: double.infinity,
            height: height,
            borderRadius: BorderRadius.zero,
            alignment: alignment,
            loadingPlaceholder: loadingPlaceholder,
            fallback: fallback,
            loadingGrace: loadingGrace,
            imageForeground: dark ? _topScrim : null,
          ),
          if (!dark) const DecoratedBox(decoration: _topScrim),
          // Unten in die Seitenfläche auslaufen; Titel liegt auf diesem Verlauf.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: fadeStops,
                colors: [
                  surface.withValues(alpha: 0),
                  surface.withValues(alpha: 0.6),
                  surface,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Seite, deren Inhalt mit einem [HeroImage] hinter der AppBar beginnt.
///
/// Die AppBar ist durchsichtig und wird mit [title] deckend, sobald das Bild
/// weggescrollt ist.
class HeroScaffold extends StatefulWidget {
  const HeroScaffold({
    required this.title,
    required this.titleTop,
    required this.actions,
    required this.bodyBuilder,
    super.key,
  });

  final String title;

  /// Abstand der Seitenüberschrift vom oberen Rand; ist sie hinter der AppBar
  /// verschwunden, übernimmt diese den [title].
  final double titleTop;
  final List<Widget> actions;

  /// Muss den übergebenen Controller an die scrollende Liste weitergeben.
  final Widget Function(BuildContext context, ScrollController controller)
  bodyBuilder;

  @override
  State<HeroScaffold> createState() => _HeroScaffoldState();
}

class _HeroScaffoldState extends State<HeroScaffold> {
  final _controller = ScrollController();

  var _scrolledAway = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    final threshold = widget.titleTop - kToolbarHeight;
    final scrolledAway = _controller.offset > threshold;
    if (scrolledAway != _scrolledAway) {
      setState(() => _scrolledAway = scrolledAway);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final opaque = _scrolledAway;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: opaque ? colorScheme.surface : Colors.transparent,
        foregroundColor: opaque ? colorScheme.onSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: opaque ? null : SystemUiOverlayStyle.light,
        title: AnimatedOpacity(
          opacity: opaque ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Text(widget.title),
        ),
        actions: widget.actions,
      ),
      body: widget.bodyBuilder(context, _controller),
    );
  }
}
