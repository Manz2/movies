import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../domain/library_entry.dart';

/// Lazy gebautes Cover-Raster der Bibliothek als Sliver: immer zwei Titel pro
/// Reihe, Poster in `ImageSize.w500`. Titel und Jahr liegen auf dem Poster,
/// das nur dahinter weich gezeichnet und abgedunkelt ist.
class LibraryCoverGrid extends StatelessWidget {
  const LibraryCoverGrid({
    required this.entries,
    this.onSelectEntry,
    this.onDeleteEntry,
    super.key,
  });

  static const columnCount = 2;
  static const _spacing = 10.0;
  static const _posterAspect = 1.5;

  final List<LibraryEntry> entries;
  final void Function(LibraryEntry entry)? onSelectEntry;

  /// Langes Drücken auf ein Cover.
  final void Function(LibraryEntry entry)? onDeleteEntry;

  @override
  Widget build(BuildContext context) => SliverGrid.builder(
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columnCount,
      mainAxisSpacing: _spacing,
      crossAxisSpacing: _spacing,
      childAspectRatio: 1 / _posterAspect,
    ),
    itemCount: entries.length,
    itemBuilder: (context, index) {
      final entry = entries[index];
      return _LibraryCoverTile(
        key: ValueKey(entry.ref.key),
        entry: entry,
        onTap: onSelectEntry == null ? null : () => onSelectEntry!(entry),
        onDelete: onDeleteEntry == null ? null : () => onDeleteEntry!(entry),
      );
    },
  );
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
