import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/discover_result.dart';
import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/tmdb_rating_format.dart';
import '../../../shared/widgets/hero_header.dart';
import '../../../shared/widgets/library_glow.dart';
import '../../../shared/widgets/library_membership_badge.dart';
import '../../../shared/widgets/poster_image.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../application/discover_providers.dart';

/// Platz unter dem Inhalt, damit die schwebende Suche nichts verdeckt.
const _searchPillClearance = 96.0;

/// Entdecken: Ein zufälliger beliebter Film groß im Kopf, darunter die
/// beliebten Filme und Serien. Die Suche (300-ms-Debounce) schwebt unten und
/// ersetzt den Inhalt durch die Treffer.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({this.onSelectTitle, this.onSelectPerson, super.key});

  final void Function(MediaRef ref)? onSelectTitle;
  final void Function(int personId)? onSelectPerson;

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(discoverQueryProvider),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    ref.read(discoverQueryProvider.notifier).setQuery(value);
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {});
    ref.read(discoverQueryProvider.notifier).clear();
  }

  void _openTitle(MediaRef mediaRef) {
    final handler = widget.onSelectTitle;
    if (handler != null) {
      handler(mediaRef);
      return;
    }
    unawaited(context.push<void>(Routes.title(mediaRef)));
  }

  void _openPerson(int personId) {
    final handler = widget.onSelectPerson;
    if (handler != null) {
      handler(personId);
      return;
    }
    unawaited(context.push<void>(Routes.person(personId)));
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(discoverQueryProvider);
    // Auch während der Suche beobachten, damit der große Titel derselbe
    // bleibt, bis der Screen verlassen wird.
    final featured = ref.watch(discoverFeaturedProvider);

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: query.isEmpty
                ? _DiscoverStart(featured: featured, onSelectTitle: _openTitle)
                : _DiscoverSearch(
                    query: query,
                    onSelectTitle: _openTitle,
                    onSelectPerson: _openPerson,
                  ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: _SearchPill(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onClear: _clearSearch,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Einstieg ohne Suchbegriff.
class _DiscoverStart extends ConsumerWidget {
  const _DiscoverStart({required this.featured, required this.onSelectTitle});

  final AsyncValue<DiscoverResult?> featured;
  final void Function(MediaRef ref) onSelectTitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final movies = ref.watch(discoverPopularProvider(MediaType.movie));
    final series = ref.watch(discoverPopularProvider(MediaType.tv));
    final libraryRefs = ref.watch(discoverLibraryRefsProvider);

    Widget plainPage(Widget body) => Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: body,
    );

    void retry() {
      ref
        ..invalidate(discoverPopularProvider(MediaType.movie))
        ..invalidate(discoverPopularProvider(MediaType.tv));
    }

    List<Widget> rows(BuildContext context) => [
      for (final (heading, titles) in [
        (l10n.discoverPopularMovies, movies),
        (l10n.discoverPopularTv, series),
      ])
        ..._popularSection(
          context,
          heading: heading,
          titles: titles,
          libraryRefs: libraryRefs,
          onSelectTitle: onSelectTitle,
          onRetry: retry,
        ),
      SizedBox(
        height: _searchPillClearance + MediaQuery.paddingOf(context).bottom,
      ),
    ];

    switch (featured) {
      case AsyncError(:final error):
        return plainPage(
          _DiscoverMessageState(
            icon: Icons.error_outline,
            title: l10n.discoverLoadErrorTitle,
            body: _discoverErrorMessage(l10n, error),
            actionLabel: l10n.retry,
            onAction: retry,
          ),
        );
      case AsyncData(value: final DiscoverTitle title):
        return HeroScaffold(
          title: l10n.discoverTitle,
          titleTop: heroHeight(MediaQuery.sizeOf(context).width) - heroOverlap,
          actions: const [],
          bodyBuilder: (context, scrollController) => ListView(
            controller: scrollController,
            padding: EdgeInsets.zero,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _FeaturedTitle(
                featured: title,
                inLibrary: libraryRefs.contains(title.ref),
                onTap: () => onSelectTitle(title.ref),
              ),
              ...rows(context),
            ],
          ),
        );
      case AsyncData():
        if (series.asData?.value.isEmpty ?? false) {
          return plainPage(
            _DiscoverMessageState(
              icon: Icons.search_off,
              title: l10n.discoverPopularEmptyTitle,
              body: l10n.discoverPopularEmptyBody,
            ),
          );
        }
        return plainPage(
          ListView(padding: EdgeInsets.zero, children: rows(context)),
        );
      default:
        return plainPage(const _Loading());
    }
  }
}

List<Widget> _popularSection(
  BuildContext context, {
  required String heading,
  required AsyncValue<List<DiscoverResult>> titles,
  required Set<MediaRef> libraryRefs,
  required void Function(MediaRef ref) onSelectTitle,
  required VoidCallback onRetry,
}) {
  final l10n = AppLocalizations.of(context);
  final content = switch (titles) {
    AsyncData(:final value) when value.isEmpty => null,
    AsyncData(:final value) => _PopularRow(
      titles: value.whereType<DiscoverTitle>().toList(),
      libraryRefs: libraryRefs,
      onSelectTitle: onSelectTitle,
    ),
    AsyncError(:final error) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_discoverErrorMessage(l10n, error)),
          const SizedBox(height: 8),
          FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    ),
    _ => const SizedBox(height: 120, child: _Loading()),
  };
  if (content == null) return const [];
  return [_SectionHeading(heading), content];
}

/// Poster des großen Titels über die volle Breite, wie auf der Detailseite.
class _FeaturedTitle extends StatelessWidget {
  const _FeaturedTitle({
    required this.featured,
    required this.inLibrary,
    required this.onTap,
  });

  final DiscoverTitle featured;
  final bool inLibrary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final height = heroHeight(MediaQuery.sizeOf(context).width);
    final summary = featured.summary;
    final meta = [
      l10n.discoverFeaturedLabel,
      if (summary.year case final year?) '$year',
      if (summary.voteAverage > 0) '★ ${formatTmdbRating(summary.voteAverage)}',
    ].join(' · ');

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Semantics(
        button: true,
        child: InkWell(
          key: const ValueKey('discover-featured'),
          onTap: onTap,
          child: Stack(
            children: [
              HeroImage(
                imagePath: summary.posterPath,
                height: height,
                placeholderLabel: l10n.discoverNoImageLabel,
              ),
              // Wächst bei großer Schrift über das Bild hinaus, statt
              // abgeschnitten zu werden.
              Padding(
                padding: EdgeInsets.fromLTRB(20, height - heroOverlap, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      meta,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (inLibrary) ...[
                      const SizedBox(height: 8),
                      const LibraryMembershipBadge(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.5),
      ),
    ),
  );
}

/// Waagerechte Reihe aus Postern mit Titel darunter; Bibliothekstitel leuchten.
class _PopularRow extends StatelessWidget {
  const _PopularRow({
    required this.titles,
    required this.libraryRefs,
    required this.onSelectTitle,
  });

  static const _width = 126.0;
  static const _posterHeight = 189.0;

  /// Abstand um die Poster, damit das Leuchten nicht abgeschnitten wird.
  static const _glowSpace = 16.0;
  static const _radius = BorderRadius.all(Radius.circular(14));

  final List<DiscoverTitle> titles;
  final Set<MediaRef> libraryRefs;
  final void Function(MediaRef ref) onSelectTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final textHeight = MediaQuery.textScalerOf(context).scale(14) * 1.5;

    return SizedBox(
      height: _posterHeight + 2 * _glowSpace + textHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, _glowSpace, 16, 0),
        itemCount: titles.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = titles[index];
          final inLibrary = libraryRefs.contains(item.ref);
          final poster = PosterImage(
            posterPath: item.summary.posterPath,
            size: ImageSize.w342,
            width: _width,
            height: _posterHeight,
            borderRadius: _radius,
            placeholderLabel: l10n.discoverNoImageLabel,
          );
          void open() => onSelectTitle(item.ref);

          // Das Leuchten allein trägt keine Information für Screenreader.
          return Semantics(
            key: ValueKey(item.ref.key),
            container: true,
            button: true,
            label: [
              item.summary.title,
              if (inLibrary) l10n.libraryMembershipLabel,
            ].join(', '),
            onTap: open,
            excludeSemantics: true,
            child: InkWell(
              onTap: open,
              child: SizedBox(
                width: _width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    inLibrary
                        ? LibraryGlow(borderRadius: _radius, child: poster)
                        : poster,
                    const SizedBox(height: _glowSpace / 2),
                    Text(
                      item.summary.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Treffer: Personen als runde Reihe, Titel als zweispaltiges Poster-Raster.
class _DiscoverSearch extends ConsumerWidget {
  const _DiscoverSearch({
    required this.query,
    required this.onSelectTitle,
    required this.onSelectPerson,
  });

  final String query;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final results = ref.watch(discoverResultsProvider);
    final libraryRefs = ref.watch(discoverLibraryRefsProvider);
    final count = results is AsyncData<List<DiscoverResult>>
        ? results.value.length
        : null;
    final canPop = ModalRoute.of(context)?.canPop ?? false;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(canPop ? 4 : 20, 12, 8, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (canPop) const BackButton(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.discoverTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1,
                            height: 1.05,
                          ),
                        ),
                      ),
                      if (count != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l10n.discoverResultCount(count),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: switch (results) {
              AsyncLoading() => const _Loading(),
              AsyncError(:final error) => _DiscoverMessageState(
                icon: Icons.error_outline,
                title: l10n.discoverLoadErrorTitle,
                body: _discoverErrorMessage(l10n, error),
                actionLabel: l10n.retry,
                onAction: () => ref.invalidate(discoverResultsProvider),
              ),
              AsyncData(:final value) when value.isEmpty =>
                _DiscoverMessageState(
                  icon: Icons.search_off,
                  title: l10n.discoverNoResultsTitle,
                  body: l10n.discoverNoResultsBody(query),
                ),
              AsyncData(:final value) => _ResultList(
                results: value,
                libraryRefs: libraryRefs,
                onSelectTitle: onSelectTitle,
                onSelectPerson: onSelectPerson,
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _ResultList extends StatelessWidget {
  const _ResultList({
    required this.results,
    required this.libraryRefs,
    required this.onSelectTitle,
    required this.onSelectPerson,
  });

  final List<DiscoverResult> results;
  final Set<MediaRef> libraryRefs;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;

  @override
  Widget build(BuildContext context) {
    final people = results.whereType<DiscoverPerson>().toList();
    final titles = results.whereType<DiscoverTitle>().toList();
    final textScale = MediaQuery.textScalerOf(context).scale(12) / 12;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (people.isNotEmpty)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 84 + 36 * textScale,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: people.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (context, index) => _PersonAvatar(
                  person: people[index],
                  onTap: () => onSelectPerson(people[index].personId),
                ),
              ),
            ),
          ),
        SliverPadding(
          // Seiten- und Oberabstand lassen dem Leuchten Platz.
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            _searchPillClearance + MediaQuery.paddingOf(context).bottom,
          ),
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
      if (summary.voteAverage > 0) '★ ${formatTmdbRating(summary.voteAverage)}',
    ].join(' · ');
    final tile = PosterTitleTile(
      posterPath: summary.posterPath,
      title: summary.title,
      subtitle: meta,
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
            children: [
              PosterImage(
                posterPath: person.profilePath,
                size: ImageSize.w185,
                width: _size,
                height: _size,
                borderRadius: const BorderRadius.all(Radius.circular(_size)),
                alignment: Alignment.topCenter,
                placeholderIcon: Icons.person_outline,
                placeholderLabel: l10n.personNoPhotoLabel,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  person.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Schwebendes Suchfeld als gefüllte Pille; „×“ leert die Suche.
class _SearchPill extends StatelessWidget {
  const _SearchPill({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(999));
    const shape = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    );
    return Material(
      color: Colors.transparent,
      elevation: 8,
      borderRadius: radius,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: l10n.discoverSearchHint,
          prefixIcon: const Padding(
            padding: EdgeInsetsDirectional.only(start: 16, end: 8),
            child: Icon(Icons.search),
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  tooltip: l10n.discoverClearSearch,
                  icon: const Icon(Icons.clear),
                  onPressed: onClear,
                )
              : null,
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest,
          border: shape,
          enabledBorder: shape,
          focusedBorder: shape.copyWith(
            borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: AppLocalizations.of(context).loading,
      child: const CircularProgressIndicator(),
    ),
  );
}

class _DiscoverMessageState extends StatelessWidget {
  const _DiscoverMessageState({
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
      // Bei Tastatur oder großer Schrift scrollt der Hinweis.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, _searchPillClearance),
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

String _discoverErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      TmdbFailure() => l10n.errorTmdb,
      NotFoundFailure() => l10n.errorNotFound,
      PermissionFailure() => l10n.errorPermission,
      AuthFailure() => l10n.errorAuth,
      _ => l10n.errorUnexpected,
    };
