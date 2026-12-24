import 'package:material_ui/material_ui.dart';

import '../../core/domain/discover_result.dart';
import '../../core/domain/image_size.dart';
import '../../core/domain/media_ref.dart';
import '../../l10n/app_localizations.dart';
import '../tmdb_rating_format.dart';
import 'library_glow.dart';
import 'poster_image.dart';
import 'poster_title_tile.dart';

/// Treffer der Katalogsuche als Sliver: Personen als runde Reihe, Titel als
/// zweispaltiges Poster-Raster. Gemeinsam genutzt von Entdecken und von der
/// Bibliothekssuche, die bei null Treffern in den Katalog umschwenkt.
class DiscoverResultSlivers extends StatelessWidget {
  const DiscoverResultSlivers({
    required this.results,
    required this.libraryRefs,
    required this.onSelectTitle,
    required this.onSelectPerson,
    required this.bottomPadding,
    super.key,
  });

  final List<DiscoverResult> results;
  final Set<MediaRef> libraryRefs;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;

  /// Platz unter dem Raster für schwebende Bedienelemente.
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final people = results.whereType<DiscoverPerson>().toList();
    final titles = results.whereType<DiscoverTitle>().toList();

    return SliverMainAxisGroup(
      slivers: [
        if (people.isNotEmpty)
          SliverToBoxAdapter(
            // Natürliche Höhe: Foto plus Name in einer oder zwei Zeilen, ohne
            // festen Leerraum darunter.
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  for (final person in people)
                    _PersonAvatar(
                      person: person,
                      onTap: () => onSelectPerson(person.personId),
                    ),
                ],
              ),
            ),
          ),
        SliverPadding(
          // Seiten- und Oberabstand lassen dem Leuchten Platz.
          padding: EdgeInsets.fromLTRB(16, 16, 16, bottomPadding),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 2 / 3,
            ),
            itemCount: titles.length,
            itemBuilder: (context, index) {
              final item = titles[index];
              return _ResultTile(
                key: ValueKey(item.ref.key),
                item: item,
                inLibrary: libraryRefs.contains(item.ref),
                onTap: () => onSelectTitle(item.ref),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.item,
    required this.inLibrary,
    required this.onTap,
    super.key,
  });

  final DiscoverTitle item;
  final bool inLibrary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = item.summary;
    final meta = [
      switch (item.ref.type) {
        MediaType.movie => l10n.discoverMediaTypeMovie,
        MediaType.tv => l10n.discoverMediaTypeTv,
      },
      if (summary.year case final year?) '$year',
    ].join(' · ');
    final tile = PosterTitleTile(
      posterPath: summary.posterPath,
      title: summary.title,
      subtitle: meta,
      rating: summary.voteAverage,
      placeholderLabel: l10n.discoverNoImageLabel,
      onTap: onTap,
    );

    // Das Leuchten allein trägt keine Information für Screenreader.
    return Semantics(
      container: true,
      button: true,
      label: [
        summary.title,
        meta,
        if (summary.voteAverage > 0)
          'TMDB ${formatTmdbRating(summary.voteAverage)}',
        if (inLibrary) l10n.libraryMembershipLabel,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: inLibrary
          ? LibraryGlow(borderRadius: PosterTitleTile.radius, child: tile)
          : tile,
    );
  }
}

class _PersonAvatar extends StatelessWidget {
  const _PersonAvatar({required this.person, required this.onTap});

  static const _size = 68.0;

  final DiscoverPerson person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      button: true,
      label: '${person.name}, ${l10n.discoverMediaTypePerson}',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 78,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PersonPortrait(
                profilePath: person.profilePath,
                size: _size,
                placeholderLabel: l10n.personNoPhotoLabel,
              ),
              const SizedBox(height: 6),
              Text(
                person.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rundes Personenbild mit dem Gesicht in der Mitte.
///
/// TMDB-Porträts sind hochkant, das Gesicht sitzt im oberen Drittel. Ein
/// quadratischer Ausschnitt von oben zeigt es zu hoch und klein; darum wird
/// das Bild vom oberen Rand aus [_zoom]-fach vergrößert, bis das Gesicht in
/// der Mitte des Kreises liegt.
class _PersonPortrait extends StatelessWidget {
  const _PersonPortrait({
    required this.profilePath,
    required this.size,
    required this.placeholderLabel,
  });

  /// Gesichter sitzen in TMDB-Porträts im oberen Drittel; ohne Zoom, aber mit
  /// Ausschnitt etwas oberhalb der Mitte.
  static const _faceAlignment = Alignment(0, -0.45);

  final String? profilePath;
  final double size;
  final String placeholderLabel;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = profilePath != null && profilePath!.isNotEmpty;
    final image = PosterImage(
      posterPath: profilePath,
      size: ImageSize.w185,
      width: size,
      height: size,
      borderRadius: hasPhoto
          ? BorderRadius.zero
          : BorderRadius.all(Radius.circular(size)),
      alignment: _faceAlignment,
      placeholderIcon: Icons.person_outline,
      placeholderLabel: placeholderLabel,
    );
    if (!hasPhoto) return image;
    return ClipOval(child: image);
  }
}
