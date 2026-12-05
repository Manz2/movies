import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/discover_result.dart';
import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/list_row_extent.dart';
import '../../../shared/widgets/poster_image.dart';
import '../application/discover_providers.dart';

/// Suche nach Filmen, Serien und Personen mit 300-ms-Debounce sowie
/// Einstiegsansicht mit beliebten Titeln.
class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({
    this.onSelectTitle,
    this.onSelectPerson,
    super.key,
  });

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
    unawaited(context.push<void>('/title/${mediaRef.type.name}/${mediaRef.tmdbId}'));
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
    final l10n = AppLocalizations.of(context);
    final debouncedQuery = ref.watch(discoverQueryProvider);
    final popularType = ref.watch(discoverPopularTypeProvider);
    final results = ref.watch(discoverResultsProvider);
    final libraryRefs = ref.watch(discoverLibraryRefsProvider);
    final hasInput = _searchController.text.isNotEmpty;
    final showPopularControls = debouncedQuery.isEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoverTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.discoverSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: hasInput
                    ? IconButton(
                        tooltip: l10n.discoverClearSearch,
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          if (showPopularControls)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Text(
                    l10n.discoverPopularHeading,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  SegmentedButton<MediaType>(
                    segments: [
                      ButtonSegment<MediaType>(
                        value: MediaType.movie,
                        label: Text(l10n.discoverPopularMovies),
                      ),
                      ButtonSegment<MediaType>(
                        value: MediaType.tv,
                        label: Text(l10n.discoverPopularTv),
                      ),
                    ],
                    selected: {popularType},
                    onSelectionChanged: (selection) => ref
                        .read(discoverPopularTypeProvider.notifier)
                        .setType(selection.first),
                  ),
                ],
              ),
            ),
          Expanded(
            child: switch (results) {
              AsyncLoading() => Center(
                child: Semantics(
                  label: l10n.loading,
                  child: const CircularProgressIndicator(),
                ),
              ),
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
                  title: debouncedQuery.isEmpty
                      ? l10n.discoverPopularEmptyTitle
                      : l10n.discoverNoResultsTitle,
                  body: debouncedQuery.isEmpty
                      ? l10n.discoverPopularEmptyBody
                      : l10n.discoverNoResultsBody(debouncedQuery),
                ),
              AsyncData(:final value) => ListView.builder(
                itemCount: value.length,
                itemExtent: listRowExtent(
                  context,
                  _DiscoverResultRow.itemExtent,
                ),
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemBuilder: (context, index) {
                  final item = value[index];
                  final inLibrary = switch (item) {
                    DiscoverTitle(:final ref) => libraryRefs.contains(ref),
                    DiscoverPerson() => false,
                  };
                  return _DiscoverResultRow(
                    result: item,
                    inLibrary: inLibrary,
                    onTap: () => switch (item) {
                      DiscoverTitle(:final ref) => _openTitle(ref),
                      DiscoverPerson(:final personId) => _openPerson(personId),
                    },
                  );
                },
              ),
            },
          ),
        ],
      ),
    );
  }
}

class _DiscoverResultRow extends StatelessWidget {
  const _DiscoverResultRow({
    required this.result,
    required this.inLibrary,
    required this.onTap,
  });

  static const double itemExtent = 104;

  final DiscoverResult result;
  final bool inLibrary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final String title;
    final String subtitle;
    final String? imagePath;
    final IconData placeholderIcon;
    final String placeholderLabel;

    switch (result) {
      case DiscoverTitle(:final ref, :final summary):
        title = summary.title;
        final parts = <String>[
          switch (ref.type) {
            MediaType.movie => l10n.discoverMediaTypeMovie,
            MediaType.tv => l10n.discoverMediaTypeTv,
          },
          if (summary.year case final year?) '$year',
          if (summary.voteAverage > 0)
            '★ ${summary.voteAverage.toStringAsFixed(1).replaceAll('.', ',')}',
        ];
        subtitle = parts.join(' · ');
        imagePath = summary.posterPath;
        placeholderIcon = Icons.movie_outlined;
        placeholderLabel = l10n.discoverNoImageLabel;
      case DiscoverPerson(:final name, :final profilePath):
        title = name;
        subtitle = l10n.discoverMediaTypePerson;
        imagePath = profilePath;
        placeholderIcon = Icons.person_outline;
        placeholderLabel = l10n.personNoPhotoLabel;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            PosterImage(
              posterPath: imagePath,
              size: ImageSize.w185,
              width: 56,
              height: 84,
              placeholderIcon: placeholderIcon,
              placeholderLabel: placeholderLabel,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (inLibrary) ...[
              const SizedBox(width: 8),
              Tooltip(
                message: l10n.discoverInLibrary,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_added_outlined,
                        size: 16,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.discoverInLibrary,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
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

String _discoverErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      TmdbFailure() => l10n.errorTmdb,
      NotFoundFailure() => l10n.errorNotFound,
      PermissionFailure() => l10n.errorPermission,
      AuthFailure() => l10n.errorAuth,
      _ => l10n.errorUnexpected,
    };
