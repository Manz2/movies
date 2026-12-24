import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/image_gallery_viewer.dart';
import '../../../shared/widgets/paper_poster.dart';
import '../application/person_providers.dart';
import 'person_error_message.dart';
import 'portrait_placeholder.dart';

/// Porträts einer Person im Vollbild (`/person/:id/images`).
class PersonGalleryScreen extends ConsumerWidget {
  const PersonGalleryScreen({
    required this.personId,
    this.initialIndex = 0,
    super.key,
  });

  final int personId;
  final int initialIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(personDetailsProvider(personId));
    final posterTheme = Theme.of(context);

    Widget paperPoster(String name, String label) => Center(
      child: AspectRatio(
        aspectRatio: 2 / 3,
        child: Theme(
          data: posterTheme,
          child: PaperPoster.person(name: name, label: label),
        ),
      ),
    );

    return ImageGalleryTheme(
      child: switch (details) {
        AsyncData(:final value)
            when value.photoPaths.isNotEmpty ||
                value.backdropPaths.isNotEmpty =>
          ImageGalleryViewer(
            paths: [...value.photoPaths, ...value.backdropPaths],
            initialIndex: initialIndex,
            thumbnailSize: const Size(44, 66),
            fallback: paperPoster(value.name, l10n.discoverNoImageLabel),
            // Mittig im 2:3-Format, dort, wo gleich das Foto erscheint.
            loadingPlaceholder: const Center(
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: PortraitPlaceholder(background: Colors.black),
              ),
            ),
          ),
        AsyncData(:final value) => ImageGalleryMessage(
          emptyPlaceholder: paperPoster(value.name, l10n.personGalleryEmpty),
        ),
        AsyncError(:final error) => ImageGalleryMessage(
          message: personErrorMessage(l10n, error),
          onRetry: () => ref.invalidate(personDetailsProvider(personId)),
        ),
        _ => const ImageGalleryMessage(),
      },
    );
  }
}
