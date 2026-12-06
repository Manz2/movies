import 'package:material_ui/material_ui.dart';

import 'countdown_line.dart';
import 'poster_title_tile.dart';

/// Ersetzt eine gelöschte Poster-Kachel an derselben Stelle im Raster und
/// bietet „Rückgängig“ an.
///
/// Eine Linie am unteren Rand zeigt, wie lange das noch geht. Danach ruft die
/// Kachel [onElapsed], und der Aufrufer nimmt sie aus dem Raster.
class UndoPosterTile extends StatelessWidget {
  const UndoPosterTile({
    required this.title,
    required this.label,
    required this.undoLabel,
    required this.duration,
    required this.onUndo,
    required this.onElapsed,
    super.key,
  });

  /// Dauer, in der das Rückgängig-Angebot gilt.
  static const defaultDuration = Duration(seconds: 6);

  final String title;

  /// Kurzer Zustand unter dem Titel, z. B. „Gelöscht“.
  final String label;
  final String undoLabel;
  final Duration duration;
  final VoidCallback onUndo;
  final VoidCallback onElapsed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ClipRRect(
      borderRadius: PosterTitleTile.radius,
      child: ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 16),
              child: Center(
                // Screenreader sagen die neue Lage an, ohne dass der Fokus
                // springt.
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.delete_outline,
                        size: 28,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      FilledButton.tonal(
                        onPressed: onUndo,
                        child: Text(undoLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: CountdownLine(duration: duration, onElapsed: onElapsed),
            ),
          ],
        ),
      ),
    );
  }
}
