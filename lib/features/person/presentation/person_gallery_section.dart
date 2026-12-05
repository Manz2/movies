import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/gallery_tile.dart';

/// Porträts als Mosaik: links ein großes Foto, rechts vier kleine; das letzte
/// nennt die Zahl der weiteren Fotos.
///
/// Mit weniger als fünf Fotos stehen alle gleich groß nebeneinander.
class PersonGallerySection extends StatelessWidget {
  const PersonGallerySection({
    required this.paths,
    required this.onOpenImage,
    super.key,
  });

  final List<String> paths;

  /// Bekommt den Index des angetippten Fotos in [paths].
  final ValueChanged<int> onOpenImage;

  static const _gap = 6.0;
  static const _aspectRatio = 2 / 3;
  static const _mosaicCount = 5;

  @override
  Widget build(BuildContext context) {
    if (paths.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l10n.personGalleryHeading,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final hidden = paths.length - _mosaicCount;

            Widget tile(int index, double tileWidth, double tileHeight) {
              final more = index == _mosaicCount - 1 && hidden > 0 ? hidden : 0;
              return GalleryTile(
                path: paths[index],
                width: tileWidth,
                height: tileHeight,
                imageSize: ImageSize.w500,
                more: more,
                semanticLabel: more > 0
                    ? l10n.galleryOpenAll(paths.length)
                    : l10n.galleryOpen(index + 1, paths.length),
                onTap: () => onOpenImage(index),
              );
            }

            if (paths.length < _mosaicCount) {
              final count = paths.length;
              final tileWidth = (width - _gap * (count - 1)) / count;
              return Row(
                children: [
                  for (var i = 0; i < count; i++) ...[
                    if (i > 0) const SizedBox(width: _gap),
                    tile(i, tileWidth, tileWidth / _aspectRatio),
                  ],
                ],
              );
            }

            final leadWidth = (width - _gap) / 2;
            final leadHeight = leadWidth / _aspectRatio;
            final smallWidth = (leadWidth - _gap) / 2;
            final smallHeight = (leadHeight - _gap) / 2;
            Widget smallRow(int start) => Row(
              children: [
                tile(start, smallWidth, smallHeight),
                const SizedBox(width: _gap),
                tile(start + 1, smallWidth, smallHeight),
              ],
            );

            return Row(
              children: [
                tile(0, leadWidth, leadHeight),
                const SizedBox(width: _gap),
                Column(
                  children: [
                    smallRow(1),
                    const SizedBox(height: _gap),
                    smallRow(3),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
