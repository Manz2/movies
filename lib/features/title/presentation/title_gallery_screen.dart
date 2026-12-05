import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/image_gallery_viewer.dart';
import '../application/title_actions.dart';
import '../application/title_providers.dart';
import 'title_labels.dart';
import 'title_placeholder.dart';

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

    return ImageGalleryTheme(
      child: switch (details) {
        AsyncData(:final value) when value.galleryPaths.isNotEmpty =>
          ImageGalleryViewer(
            paths: value.galleryPaths,
            initialIndex: initialIndex,
            loadingPlaceholder: Center(
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: TitlePlaceholder(
                  type: mediaRef.type,
                  background: Colors.black,
                ),
              ),
            ),
          ),
        AsyncData() => ImageGalleryMessage(message: l10n.titleGalleryEmpty),
        AsyncError(:final error) => ImageGalleryMessage(
          message: titleErrorMessage(l10n, error),
          onRetry: () =>
              ref.read(titleActionsProvider.notifier).retryDetails(mediaRef),
        ),
        _ => const ImageGalleryMessage(),
      },
    );
  }
}
