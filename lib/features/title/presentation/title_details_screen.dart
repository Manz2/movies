import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/error/app_logger.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/home_app_bar_button.dart';
import '../../auth/application/auth_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/library_entry.dart';
import '../../oscars/application/oscar_providers.dart';
import '../application/title_actions.dart';
import '../application/title_providers.dart';
import 'title_external_launcher.dart';
import 'title_labels.dart';
import 'title_sections.dart';
import 'title_trailer_playback.dart';
import 'title_watchlist_dialog.dart';

/// Detailseite für Filme und Serien.
///
/// Zeigt vorhandene Bibliotheksdaten sofort an, lädt TMDB-Details ohne
/// blockierenden Dialog nach und gleicht geänderte/veraltete Auszüge mit
/// Firestore ab.
class TitleDetailsScreen extends ConsumerStatefulWidget {
  const TitleDetailsScreen({
    required this.mediaRef,
    this.onOpenPerson,
    this.onOpenTitle,
    super.key,
  });

  final MediaRef mediaRef;
  final ValueChanged<int>? onOpenPerson;
  final ValueChanged<MediaRef>? onOpenTitle;

  @override
  ConsumerState<TitleDetailsScreen> createState() => _TitleDetailsScreenState();
}

class _TitleDetailsScreenState extends ConsumerState<TitleDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tryReconcileSummary();
    });
  }

  void _tryReconcileSummary({
    LibraryEntry? entryOverride,
    TitleDetails? detailsOverride,
  }) {
    final entry =
        entryOverride ?? ref.read(libraryEntryProvider(widget.mediaRef)).value;
    final details =
        detailsOverride ??
        ref.read(titleDetailsProvider(widget.mediaRef)).value;
    if (entry == null || details == null) return;
    ref
        .read(titleActionsProvider.notifier)
        .reconcileSummaryIfNeeded(stored: entry, freshSummary: details.summary);
  }

  Future<void> _openTrailer(String videoKey) =>
      _openExternalUrl('https://www.youtube.com/watch?v=$videoKey');

  Future<void> _openExternalUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl);
    if (uri == null) {
      _showSnackBar(AppLocalizations.of(context).titleExternalLinkError);
      return;
    }
    try {
      final launched = await ref.read(externalUrlLauncherProvider)(uri);
      if (!mounted) return;
      if (!launched) {
        _showSnackBar(AppLocalizations.of(context).titleExternalLinkError);
      }
    } on Object catch (error, stackTrace) {
      ref
          .read(appLoggerProvider)
          .warning(
            'Externer Link konnte nicht geöffnet werden',
            error,
            stackTrace,
          );
      if (!mounted) return;
      _showSnackBar(AppLocalizations.of(context).titleExternalLinkError);
    }
  }

  void _showSnackBar(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleFeedback(TitleActionFeedback feedback) {
    final l10n = AppLocalizations.of(context);
    final message = switch (feedback.kind) {
      TitleActionFeedbackKind.addedToLibrary => l10n.titleAddedToLibrary,
      TitleActionFeedbackKind.addedToWatchlist => l10n.titleWatchlistAdded,
      TitleActionFeedbackKind.removedFromLibrary =>
        l10n.titleRemovedFromLibrary,
      TitleActionFeedbackKind.alertEnabled => l10n.titleAlertEnabledMessage,
      TitleActionFeedbackKind.alertDisabled => l10n.titleAlertDisabledMessage,
      TitleActionFeedbackKind.alertPermissionDenied =>
        l10n.titleAlertPermissionDenied,
    };
    _showSnackBar(message);
  }

  void _navigateToPerson(int personId) {
    final custom = widget.onOpenPerson;
    if (custom != null) {
      custom(personId);
      return;
    }
    unawaited(context.push<void>('/person/$personId'));
  }

  void _navigateToTitle(MediaRef target) {
    final custom = widget.onOpenTitle;
    if (custom != null) {
      custom(target);
      return;
    }
    unawaited(context.push<void>(Routes.title(target)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    ref.listen(currentUidProvider, (_, _) {
      ScaffoldMessenger.maybeOf(context)?.hideCurrentSnackBar();
    });
    ref.listen(libraryEntryProvider(widget.mediaRef), (_, next) {
      final entry = next.value;
      if (entry != null) {
        _tryReconcileSummary(entryOverride: entry);
      }
    });
    ref.listen(titleDetailsProvider(widget.mediaRef), (_, next) {
      final details = next.value;
      if (details != null) {
        _tryReconcileSummary(detailsOverride: details);
      }
    });
    ref.listen(titleActionsProvider.select((state) => state.lastError), (
      previous,
      next,
    ) {
      if (next != null && next.id != previous?.id) {
        _showSnackBar(titleErrorMessage(l10n, next.failure));
      }
    });
    ref.listen(titleActionsProvider.select((state) => state.lastFeedback), (
      previous,
      next,
    ) {
      if (next != null && next.id != previous?.id) {
        _handleFeedback(next);
      }
    });

    final entry = ref.watch(libraryEntryProvider(widget.mediaRef)).value;
    final detailsAsync = ref.watch(titleDetailsProvider(widget.mediaRef));
    final details = detailsAsync.value;
    final summary = details?.summary ?? entry?.summary;
    final oscarWins =
        ref.watch(oscarWinsForImdbProvider(summary?.imdbId)).value ?? 0;
    final isAlertActive = ref.watch(
      isTitleAlertActiveProvider(widget.mediaRef),
    );
    final isTogglingAlert = ref.watch(
      titleActionsProvider.select((state) => state.isTogglingAlert),
    );
    final pendingRating = ref.watch(
      titleActionsProvider.select(
        (state) => state.pendingRatings[widget.mediaRef],
      ),
    );

    final trailerId = details?.youtubeTrailerKeys.firstOrNull;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final showTrailer = trailerId != null && landscape;
    final isCurrent = ModalRoute.isCurrentOf(context) ?? true;

    final detailPage = Scaffold(
      appBar: AppBar(
        title: Text(summary?.title ?? ''),
        actions: [HomeAppBarButton(onPressed: () => context.go(Routes.home))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TitlePoster(posterPath: summary?.posterPath),
          const SizedBox(height: 16),
          if (summary != null) ...[
            TitleHeaderSection(
              mediaRef: widget.mediaRef,
              summary: summary,
              oscarWins: oscarWins,
              numberOfSeasons: details?.numberOfSeasons,
            ),
            const SizedBox(height: 16),
            _TitleActionBar(
              mediaRef: widget.mediaRef,
              summary: summary,
              inLibrary: entry != null,
              isAlertActive: isAlertActive,
              isTogglingAlert: isTogglingAlert,
              onToggleLibrary: () {
                final actions = ref.read(titleActionsProvider.notifier);
                if (entry != null) {
                  actions.removeFromLibrary(widget.mediaRef);
                } else {
                  actions.addToLibrary(widget.mediaRef, summary);
                }
              },
              onOpenWatchlists: () => unawaited(
                showTitleWatchlistDialog(
                  context,
                  media: widget.mediaRef,
                  title: summary.title,
                  posterPath: summary.posterPath,
                ),
              ),
              onToggleAlert: () => unawaited(
                ref
                    .read(titleActionsProvider.notifier)
                    .toggleAlert(media: widget.mediaRef, title: summary.title),
              ),
            ),
            if (entry != null) ...[
              const SizedBox(height: 12),
              TitleRatingSection(
                rating: pendingRating ?? entry.privateRating,
                onRatingChanged: (rating) => ref
                    .read(titleActionsProvider.notifier)
                    .setPrivateRating(widget.mediaRef, rating),
              ),
            ],
            const SizedBox(height: 20),
          ],
          switch (detailsAsync) {
            AsyncLoading() => TitleDetailsSkeleton(
              includeHeader: summary == null,
            ),
            AsyncError(:final error) => _TitleDetailsErrorCard(
              message: titleErrorMessage(l10n, error),
              onRetry: () => ref
                  .read(titleActionsProvider.notifier)
                  .retryDetails(widget.mediaRef),
            ),
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitleOverviewSection(overview: value.overview),
                if (value.youtubeTrailerKeys.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  TitleTrailerSection(
                    youtubeKeys: value.youtubeTrailerKeys,
                    onOpenTrailer: (key) => unawaited(_openTrailer(key)),
                  ),
                ],
                if (value.director != null || value.cast.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  TitleCastSection(
                    director: value.director,
                    cast: value.cast,
                    onOpenPerson: _navigateToPerson,
                  ),
                ],
                const SizedBox(height: 20),
                TitleWatchProvidersSection(
                  providers: value.providers,
                  onOpenLink: (url) => unawaited(_openExternalUrl(url)),
                ),
                if (value.recommendations.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  TitleRecommendationsSection(
                    recommendations: value.recommendations,
                    onOpenTitle: _navigateToTitle,
                  ),
                ],
              ],
            ),
          },
        ],
      ),
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(offstage: showTrailer, child: detailPage),
        if (trailerId != null)
          TitleTrailerPlayback(
            key: ValueKey(trailerId),
            videoId: trailerId,
            fullscreen: showTrailer,
            playing: showTrailer && isCurrent,
            onOpenYoutube: () => unawaited(_openTrailer(trailerId)),
          ),
      ],
    );
  }
}

class _TitleActionBar extends StatelessWidget {
  const _TitleActionBar({
    required this.mediaRef,
    required this.summary,
    required this.inLibrary,
    required this.isAlertActive,
    required this.isTogglingAlert,
    required this.onToggleLibrary,
    required this.onOpenWatchlists,
    required this.onToggleAlert,
  });

  final MediaRef mediaRef;
  final TitleSummary summary;
  final bool inLibrary;
  final bool isAlertActive;
  final bool isTogglingAlert;
  final VoidCallback onToggleLibrary;
  final VoidCallback onOpenWatchlists;
  final VoidCallback onToggleAlert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (inLibrary)
          FilledButton.tonalIcon(
            onPressed: onToggleLibrary,
            icon: const Icon(Icons.bookmark_remove_outlined),
            label: Text(l10n.titleRemoveFromLibrary),
          )
        else
          FilledButton.icon(
            onPressed: onToggleLibrary,
            icon: const Icon(Icons.bookmark_add_outlined),
            label: Text(l10n.titleAddToLibrary),
          ),
        OutlinedButton.icon(
          onPressed: onOpenWatchlists,
          icon: const Icon(Icons.playlist_add),
          label: Text(l10n.titleWatchlistButton),
        ),
        if (isAlertActive)
          FilledButton.tonalIcon(
            onPressed: isTogglingAlert ? null : onToggleAlert,
            icon: const Icon(Icons.notifications_active),
            label: Text(l10n.titleAlertDisable),
          )
        else
          OutlinedButton.icon(
            onPressed: isTogglingAlert ? null : onToggleAlert,
            icon: const Icon(Icons.notifications_none),
            label: Text(l10n.titleAlertEnable),
          ),
      ],
    );
  }
}

class _TitleDetailsErrorCard extends StatelessWidget {
  const _TitleDetailsErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.error_outline, size: 40, color: theme.colorScheme.error),
            const SizedBox(height: 12),
            Text(
              l10n.titleLoadErrorTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retry)),
          ],
        ),
      ),
    );
  }
}

/// Fallback-Screen für ungültige `/title/:type/:id`-Routenparameter.
class InvalidTitleRouteScreen extends StatelessWidget {
  const InvalidTitleRouteScreen({this.onBackToLibrary, super.key});

  final VoidCallback? onBackToLibrary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.titleInvalidRouteTitle)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.broken_image_outlined,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.titleInvalidRouteTitle,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.titleInvalidRouteBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.tonal(
                onPressed: onBackToLibrary ?? () => context.go(Routes.home),
                child: Text(l10n.titleBackToLibrary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
