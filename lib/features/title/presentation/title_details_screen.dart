import 'dart:async';

import 'package:flutter/services.dart';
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
  final _scrollController = ScrollController();

  /// Zuletzt berechnete Posterhöhe; bestimmt, ab wann die AppBar deckend wird.
  double _heroHeight = 0;
  var _heroScrolledAway = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tryReconcileSummary();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final threshold = _heroHeight - titleHeroOverlap - kToolbarHeight;
    final hidden = _scrollController.offset > threshold;
    if (hidden != _heroScrolledAway) {
      setState(() => _heroScrolledAway = hidden);
    }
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

    final colorScheme = Theme.of(context).colorScheme;
    final heroHeight = titleHeroHeight(MediaQuery.sizeOf(context).width);
    _heroHeight = heroHeight;
    final heroHidden = _heroScrolledAway;

    final detailPage = Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: heroHidden ? colorScheme.surface : Colors.transparent,
        foregroundColor: heroHidden ? colorScheme.onSurface : Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: heroHidden ? null : SystemUiOverlayStyle.light,
        title: AnimatedOpacity(
          opacity: heroHidden ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Text(summary?.title ?? ''),
        ),
        actions: [HomeAppBarButton(onPressed: () => context.go(Routes.home))],
      ),
      body: ListView(
        controller: _scrollController,
        padding: EdgeInsets.only(
          bottom: 32 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Stack(
            children: [
              TitlePoster(posterPath: summary?.posterPath, height: heroHeight),
              if (summary != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    heroHeight - titleHeroOverlap,
                    16,
                    0,
                  ),
                  child: TitleHeaderSection(
                    mediaRef: widget.mediaRef,
                    summary: summary,
                    oscarWins: oscarWins,
                    numberOfSeasons: details?.numberOfSeasons,
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (summary != null) ...[
                  const SizedBox(height: 20),
                  TitleActionsSection(
                    inLibrary: entry != null,
                    isAlertActive: isAlertActive,
                    isTogglingAlert: isTogglingAlert,
                    onAddToLibrary: () => ref
                        .read(titleActionsProvider.notifier)
                        .addToLibrary(widget.mediaRef, summary),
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
                          .toggleAlert(
                            media: widget.mediaRef,
                            title: summary.title,
                          ),
                    ),
                  ),
                  if (trailerId != null) ...[
                    const SizedBox(height: 10),
                    const TitleTrailerHint(),
                  ],
                  if (entry != null) ...[
                    const SizedBox(height: 16),
                    TitleRatingSection(
                      rating: pendingRating ?? entry.privateRating,
                      onRatingChanged: (rating) => ref
                          .read(titleActionsProvider.notifier)
                          .setPrivateRating(widget.mediaRef, rating),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TitleOverviewSection(overview: value.overview),
                      if (value.summary.genreIds.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        TitleGenresSection(genreIds: value.summary.genreIds),
                      ],
                      if (value.director case final director?) ...[
                        const SizedBox(height: 20),
                        TitleDirectorSection(
                          director: director,
                          onOpenPerson: _navigateToPerson,
                        ),
                      ],
                      const SizedBox(height: titleSectionGap),
                      TitleWatchProvidersSection(
                        providers: value.providers,
                        onOpenLink: (url) => unawaited(_openExternalUrl(url)),
                      ),
                      if (value.cast.isNotEmpty) ...[
                        const SizedBox(height: titleSectionGap),
                        TitleCastSection(
                          cast: value.cast,
                          onOpenPerson: _navigateToPerson,
                        ),
                      ],
                      if (value.recommendations.isNotEmpty) ...[
                        const SizedBox(height: titleSectionGap),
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
          ),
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
