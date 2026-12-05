import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/gallery_tile.dart';

/// Szenenbilder als Mosaik: ein großes Bild, darunter zwei kleine; das letzte
/// nennt die Zahl der weiteren Bilder.
///
/// Mit einem oder zwei Bildern entfallen die fehlenden Kacheln.
class TitleGallerySection extends StatelessWidget {
  const TitleGallerySection({
    required this.paths,
    required this.onOpenImage,
    super.key,
  });

  final List<String> paths;

  /// Bekommt den Index des angetippten Bildes in [paths].
  final ValueChanged<int> onOpenImage;

  static const _gap = 6.0;
  static const _aspectRatio = 16 / 9;

  @override
  Widget build(BuildContext context) {
    if (paths.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Zwei Bilder stehen nebeneinander, ab drei führt ein großes.
    final hasLead = paths.length != 2;
    final smallStart = hasLead ? 1 : 0;
    final smallCount = (paths.length - smallStart).clamp(0, 2);
    final hidden = paths.length - smallStart - smallCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l10n.titleGalleryHeading,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final smallWidth = (width - _gap) / 2;

            Widget tile(int index, double tileWidth, {int more = 0}) {
              return GalleryTile(
                path: paths[index],
                width: tileWidth,
                height: tileWidth / _aspectRatio,
                more: more,
                semanticLabel: more > 0
                    ? l10n.galleryOpenAll(paths.length)
                    : l10n.galleryOpen(index + 1, paths.length),
                onTap: () => onOpenImage(index),
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasLead) tile(0, width),
                if (smallCount > 0) ...[
                  if (hasLead) const SizedBox(height: _gap),
                  Row(
                    children: [
                      for (var i = 0; i < smallCount; i++) ...[
                        if (i > 0) const SizedBox(width: _gap),
                        tile(
                          smallStart + i,
                          smallWidth,
                          more: i == smallCount - 1 ? hidden : 0,
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
