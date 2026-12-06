import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../../../shared/widgets/undo_poster_tile.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Raster der Bibliothek als Sliver: immer zwei Titel pro
/// Reihe, Poster in `ImageSize.w500`. Titel und Jahr liegen auf dem Poster,
/// das nur dahinter weich gezeichnet und abgedunkelt ist.
///
/// Ein gerade gelöschter Titel bleibt als [UndoPosterTile] an seinem Platz
/// ([undoEntry] bei [undoIndex]), bis die Rückgängig-Frist abläuft.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    this.onDeleteEntry,
    this.undoEntry,
    this.undoIndex = 0,
    this.onUndo,
    this.onUndoElapsed,
    super.key,
  });

  static const columnCount = 2;
  static const _spacing = 10.0;
  static const _posterAspect = 1.5;

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry)? onSelectEntry;

  /// Langes Drücken auf ein Cover.
  final void Function(LibraryEntry entry)? onDeleteEntry;

  /// Gerade gelöschter Titel, der noch zurückgeholt werden kann.
  final LibraryEntry? undoEntry;

  /// Platz in [entries], an dem der Titel vor dem Löschen stand.
  final int undoIndex;
  final VoidCallback? onUndo;
  final VoidCallback? onUndoElapsed;

  @override
  Widget build(BuildContext context) {
    final undo = undoEntry;
    final slot = undo == null ? -1 : undoIndex.clamp(0, entries.length);
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        mainAxisSpacing: _spacing,
        crossAxisSpacing: _spacing,
        childAspectRatio: 1 / _posterAspect,
      ),
      itemCount: entries.length + (undo == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (undo != null && index == slot) {
          final l10n = AppLocalizations.of(context);
          return UndoPosterTile(
            key: ValueKey('undo-${undo.ref.key}'),
            title: undo.summary.title,
            label: l10n.libraryDeletedTileLabel,
            undoLabel: l10n.libraryUndo,
            duration: UndoPosterTile.defaultDuration,
            onUndo: onUndo ?? () {},
            onElapsed: onUndoElapsed ?? () {},
          );
        }
        final entry = entries[undo != null && index > slot ? index - 1 : index];
        return _LibraryCoverTile(
          key: ValueKey(entry.ref.key),
          entry: entry,
          onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
          onDelete: onDeleteEntry == null ? null : () => onDeleteEntry!(entry),
        );
      },
    );
  }
}

class _LibraryCoverTile extends StatelessWidget {
  const _LibraryCoverTile({
    required this.entry,
    this.onTap,
    this.onDelete,
    super.key,
  });

  final LibraryEntry entry;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = entry.summary;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.libraryDeleteAction): ?onDelete,
      },
      child: PosterTitleTile(
        posterPath: summary.posterPath,
        title: summary.title,
        subtitle: summary.year?.toString(),
        placeholderLabel: l10n.libraryNoPosterLabel,
        onTap: onTap,
        onLongPress: onDelete,
      ),
    );
  }
}
