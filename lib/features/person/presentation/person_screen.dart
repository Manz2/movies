import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/person.dart';
import '../../../core/time/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/tmdb_rating_format.dart';
import '../../../shared/widgets/hero_header.dart';
import '../../../shared/widgets/home_app_bar_button.dart';
import '../../../shared/widgets/library_glow.dart';
import '../../../shared/widgets/meta_chip.dart';
import '../../../shared/widgets/paper_poster.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../../oscars/application/oscar_providers.dart';
import '../../oscars/presentation/oscar_awards_sheet.dart';
import '../application/person_providers.dart';
import '../domain/person_filmography.dart';
import 'person_error_message.dart';
import 'person_gallery_section.dart';
import 'portrait_placeholder.dart';

const _sectionGap = 28.0;

/// Detailansicht einer Person im Aufbau der Titel-Detailseite: Profilbild als
/// Kopf, Lebensdaten, aufklappbare Biografie und die mit der eigenen Bibliothek
/// abgeglichene Filmografie als Poster-Raster.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({required this.personId, this.onSelectTitle, super.key});

  final int personId;
  final void Function(MediaRef ref)? onSelectTitle;

  void _openTitle(BuildContext context, MediaRef ref) {
    final handler = onSelectTitle;
    if (handler != null) {
      handler(ref);
      return;
    }
    unawaited(context.push<void>('/title/${ref.type.name}/${ref.tmdbId}'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(personDetailsProvider(personId));
    final filmography = ref.watch(personFilmographyProvider(personId));
    final now = ref.watch(clockProvider).now();
    final titleTop =
        portraitHeroHeight(MediaQuery.sizeOf(context)) - portraitHeroOverlap;

    final homeButton = HomeAppBarButton(
      onPressed: () => context.go(Routes.home),
    );

    Scaffold plainPage(Widget body) => Scaffold(
      appBar: AppBar(title: Text(l10n.personTitle), actions: [homeButton]),
      body: body,
    );

    return switch (details) {
      // Derselbe Aufbau wie nach dem Laden, damit das Porträt nicht springt.
      AsyncLoading() => HeroScaffold(
        title: l10n.personTitle,
        titleTop: titleTop,
        actions: [homeButton],
        bodyBuilder: (context, scrollController) => Semantics(
          label: l10n.loading,
          child: _PersonLoadingSkeleton(scrollController: scrollController),
        ),
      ),
      AsyncError(:final error) => plainPage(
        _PersonMessageState(
          icon: Icons.error_outline,
          title: l10n.personLoadErrorTitle,
          body: personErrorMessage(l10n, error),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(personDetailsProvider(personId)),
        ),
      ),
      AsyncData(:final value) => HeroScaffold(
        title: value.name,
        titleTop: titleTop,
        actions: [homeButton],
        bodyBuilder: (context, scrollController) => _PersonContent(
          scrollController: scrollController,
          person: value,
          filmography: filmography.asData?.value ?? const [],
          now: now,
          onSelectTitle: (mediaRef) => _openTitle(context, mediaRef),
          onOpenImage: (index) => unawaited(
            context.push<void>(Routes.personImages(personId, start: index)),
          ),
        ),
      ),
    };
  }
}

/// Fehleransicht für ungültige Personen-Routenparameter (`/person/:id`).
class InvalidPersonScreen extends StatelessWidget {
  const InvalidPersonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.personTitle),
        actions: [HomeAppBarButton(onPressed: () => context.go(Routes.home))],
      ),
      body: _PersonMessageState(
        icon: Icons.person_off_outlined,
        title: l10n.personInvalidIdTitle,
        body: l10n.personInvalidIdBody,
      ),
    );
  }
}

class _PersonContent extends StatefulWidget {
  const _PersonContent({
    required this.scrollController,
    required this.person,
    required this.filmography,
    required this.now,
    required this.onSelectTitle,
    required this.onOpenImage,
  });

  final ScrollController scrollController;
  final PersonDetails person;
  final List<PersonFilmographyItem> filmography;
  final DateTime now;
  final void Function(MediaRef ref) onSelectTitle;
  final ValueChanged<int> onOpenImage;

  @override
  State<_PersonContent> createState() => _PersonContentState();
}

class _PersonContentState extends State<_PersonContent> {
  /// Gewählte Medienart; `null` zeigt Filme und Serien.
  MediaType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final person = widget.person;
    final height = portraitHeroHeight(MediaQuery.sizeOf(context));
    final types = {for (final item in widget.filmography) item.credit.ref.type};
    // Nur eine Medienart: nichts zu filtern.
    final type = types.length > 1 ? _type : null;
    final shown = [
      for (final item in widget.filmography)
        if (type == null || item.credit.ref.type == type) item,
    ];

    return CustomScrollView(
      controller: widget.scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: Stack(
            children: [
              HeroImage(
                imagePath: person.profilePath,
                height: height,
                placeholderLabel: l10n.personNoPhotoLabel,
                placeholderIcon: Icons.person_outline,
                alignment: Alignment.topCenter,
                fadeStops: portraitHeroFadeStops,
                loadingPlaceholder: const PortraitPlaceholder(),
                // Ohne Netz läuft die Animation weiter, bis das Bild da ist.
                loadingGrace: _portraitLoadingGrace,
                fallback: PaperPoster.person(
                  name: person.name,
                  label: l10n.personNoPhotoLabel,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  height - portraitHeroOverlap,
                  16,
                  0,
                ),
                child: _PersonHeader(person: person, now: widget.now),
              ),
            ],
          ),
        ),
        if (person.biography.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: _ExpandableBiography(text: person.biography),
            ),
          ),
        // Ein einzelnes Foto steht schon als Kopfbild oben.
        if (person.photoPaths.length > 1 || person.backdropPaths.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, _sectionGap, 16, 0),
              child: PersonGallerySection(
                paths: person.photoPaths,
                backdropPaths: person.backdropPaths,
                onOpenImage: widget.onOpenImage,
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, _sectionGap, 16, 10),
            child: Text(
              l10n.personFilmographyTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (types.length > 1)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (option, label) in [
                    (MediaType.movie, l10n.personFilterMovies),
                    (MediaType.tv, l10n.personFilterTv),
                  ])
                    _FilterChip(
                      label: label,
                      selected: type == option,
                      // Erneutes Antippen zeigt wieder alles.
                      onSelected: () => setState(
                        () => _type = type == option ? null : option,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (widget.filmography.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                l10n.personFilmographyEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            // Seiten- und Oberabstand lassen dem Leuchten Platz.
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) => SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _gridColumns(
                    context,
                    constraints.crossAxisExtent,
                  ),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2 / 3,
                ),
                itemCount: shown.length,
                itemBuilder: (context, index) {
                  final item = shown[index];
                  return _FilmographyTile(
                    key: ValueKey(item.credit.ref),
                    item: item,
                    onTap: () => widget.onSelectTitle(item.credit.ref),
                  );
                },
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.only(
            bottom: 32 + MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
  }
}

/// Spaltenzahl des Rasters; große Schrift führt zu breiteren Kacheln.
int _gridColumns(BuildContext context, double width) {
  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
  final minTileWidth = 110 * (scale > 1 ? scale : 1);
  return ((width + 12) / (minTileWidth + 12)).floor().clamp(2, 6);
}

/// Name und Eckdaten am unteren Rand des Profilbilds.
/// So lange läuft die Ladeanimation des Porträts ohne Netz weiter, bevor ein
/// ruhiger Platzhalter erscheint.
const _portraitLoadingGrace = Duration(seconds: 15);

class _PersonHeader extends ConsumerWidget {
  const _PersonHeader({required this.person, required this.now});

  final PersonDetails person;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final oscars =
        ref.watch(personOscarAwardsProvider(person.imdbId)).value ?? const [];
    final department = switch (person.knownForDepartment) {
      'Acting' => l10n.personDepartmentActing,
      'Directing' => l10n.personRoleDirector,
      _ => null,
    };
    final birthday = person.birthday;
    final deathday = person.deathday;
    // Bei Verstorbenen das Alter zum Todestag.
    final age = birthday == null
        ? null
        : calculateAge(birthday, deathday ?? now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          person.name,
          style: theme.textTheme.headlineLarge?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.05,
            letterSpacing: -0.6,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (department != null) MetaChip(label: department),
            if (oscars.isNotEmpty)
              MetaChip(
                label: l10n.oscarWinsCount(oscars.length),
                semanticLabel:
                    '${l10n.oscarWinsCount(oscars.length)}. ${l10n.oscarChipHint}',
                icon: Icons.emoji_events_outlined,
                iconColor: theme.colorScheme.tertiary,
                onTap: () => unawaited(
                  showOscarAwardsSheet(
                    context,
                    title: person.name,
                    awards: oscars,
                  ),
                ),
              ),
            if (age != null) MetaChip(label: l10n.personAge(age)),
            if (birthday != null)
              MetaChip(
                label: '* ${_formatDate(birthday)}',
                semanticLabel: l10n.personBornDateOnly(_formatDate(birthday)),
              ),
            if (deathday != null)
              MetaChip(
                label: '† ${_formatDate(deathday)}',
                semanticLabel: l10n.personDiedDateOnly(_formatDate(deathday)),
              ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(14)),
      side: selected
          ? BorderSide.none
          : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    onSelected: (_) => onSelected(),
  );
}

class _ExpandableBiography extends StatefulWidget {
  const _ExpandableBiography({required this.text});

  final String text;

  static const int _collapsedMaxLines = 4;
  static const int _toggleLengthThreshold = 180;

  @override
  State<_ExpandableBiography> createState() => _ExpandableBiographyState();
}

class _ExpandableBiographyState extends State<_ExpandableBiography> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLong =
        widget.text.length > _ExpandableBiography._toggleLengthThreshold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded || !isLong
              ? null
              : _ExpandableBiography._collapsedMaxLines,
          overflow: _expanded || !isLong ? null : TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
        ),
        if (isLong)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? l10n.personShowLess : l10n.personShowMore),
          ),
      ],
    );
  }
}

/// Kachel wie auf der Startseite: Titel, Rolle und Jahr auf weichgezeichnetem
/// Grund im Poster. Bibliothekstitel leuchten.
class _FilmographyTile extends StatelessWidget {
  const _FilmographyTile({required this.item, required this.onTap, super.key});

  final PersonFilmographyItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final credit = item.credit;
    final roles = _formatCreditRoles(l10n, credit);
    final metadata = _formatCreditMetadata(l10n, credit);

    final poster = PosterTitleTile(
      posterPath: credit.posterPath,
      title: credit.title,
      detail: roles.isEmpty ? null : roles,
      subtitle: metadata,
      rating: credit.voteAverage,
      dense: true,
      placeholderLabel: l10n.discoverNoImageLabel,
      onTap: onTap,
    );

    // Das Leuchten allein trägt keine Information für Screenreader.
    return Semantics(
      container: true,
      button: true,
      label: [
        credit.title,
        if (roles.isNotEmpty) roles,
        metadata,
        if (credit.voteAverage > 0)
          'TMDB ${formatTmdbRating(credit.voteAverage)}',
        if (item.inLibrary) l10n.libraryMembershipLabel,
      ].join(', '),
      onTap: onTap,
      excludeSemantics: true,
      child: item.inLibrary
          ? LibraryGlow(borderRadius: PosterTitleTile.radius, child: poster)
          : poster,
    );
  }
}

class _PersonLoadingSkeleton extends StatelessWidget {
  const _PersonLoadingSkeleton({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final skeletonColor = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget box({double? width, required double height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: skeletonColor,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    final height = portraitHeroHeight(MediaQuery.sizeOf(context));

    return SingleChildScrollView(
      controller: scrollController,
      child: Stack(
        children: [
          HeroImage(
            imagePath: null,
            height: height,
            placeholderLabel: '',
            fadeStops: portraitHeroFadeStops,
            fallback: const PortraitPlaceholder(),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              height - portraitHeroOverlap,
              16,
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                box(width: 180, height: 32),
                const SizedBox(height: 12),
                box(width: 220, height: 24),
                const SizedBox(height: 24),
                box(height: 14),
                const SizedBox(height: 8),
                box(height: 14),
                const SizedBox(height: 8),
                box(width: 220, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonMessageState extends StatelessWidget {
  const _PersonMessageState({
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: colorScheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month.${date.year}';
}

String _formatCreditMetadata(
  AppLocalizations l10n,
  PersonFilmographyEntry credit,
) {
  final parts = <String>[
    switch (credit.ref.type) {
      MediaType.movie => l10n.discoverMediaTypeMovie,
      MediaType.tv => l10n.discoverMediaTypeTv,
    },
    if (credit.year case final year?) '$year',
  ];
  return parts.join(' · ');
}

String _formatCreditRoles(
  AppLocalizations l10n,
  PersonFilmographyEntry credit,
) {
  final parts = <String>[
    if (credit.isDirector) l10n.personRoleDirector,
    ...credit.characters,
  ];
  return parts.join(' · ');
}
