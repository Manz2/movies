import 'package:material_ui/material_ui.dart';

import '../../core/domain/image_size.dart';
import '../../l10n/app_localizations.dart';
import 'poster_image.dart';

/// Antippbares Bild eines Galerie-Mosaiks.
class GalleryTile extends StatelessWidget {
  const GalleryTile({
    required this.path,
    required this.width,
    required this.height,
    required this.more,
    required this.semanticLabel,
    required this.onTap,
    this.imageSize = ImageSize.w780,
    super.key,
  });

  final String path;
  final double width;
  final double height;

  /// Zahl der nicht gezeigten Bilder; `0` ohne Abdeckung.
  final int more;
  final String semanticLabel;
  final VoidCallback onTap;
  final ImageSize imageSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PosterImage(
                posterPath: path,
                size: imageSize,
                placeholderLabel: semanticLabel,
                placeholderIcon: Icons.image_outlined,
                width: width,
                height: height,
                borderRadius: BorderRadius.zero,
              ),
              if (more > 0)
                ColoredBox(
                  color: const Color(0x9E000000),
                  child: Center(
                    child: Text(
                      l10n.galleryMore(more),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
