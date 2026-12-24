import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/media_ref.dart';
import '../../../core/error/failure.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_colors.dart';
import '../../../shared/widgets/discover_result_slivers.dart';
import '../../../shared/widgets/inline_notice.dart';
import '../application/ai_search_providers.dart';
import '../domain/ai_search_outcome.dart';
import '../domain/ai_search_result.dart';
import 'ai_gradient_frame.dart';

/// KI-Zeichen, überall dort, wo die KI spricht.
const aiSearchIcon = Icons.auto_awesome;

/// Bereich unter „Entdecken“, wenn die Titelsuche nichts fand und die KI
/// übernimmt: Hinweis, Platzhalter beim Warten, Vorschläge als dieselben
/// Poster-Kacheln wie bei der normalen Suche, Fehler als [InlineNotice]
/// (ADR-0024, keine Snackbar).
class AiSearchSection extends ConsumerWidget {
  const AiSearchSection({
    required this.query,
    required this.libraryRefs,
    required this.onSelectTitle,
    required this.onSelectPerson,
    required this.bottomPadding,
    required this.noResultsFallback,
    super.key,
  });

  final String query;
  final Set<MediaRef> libraryRefs;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;

  /// Platz unter dem Inhalt für die schwebende Suchleiste.
  final double bottomPadding;

  /// Die normale Leere-Ansicht, auf die ein Fehler zurückfällt.
  final Widget noResultsFallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final result = ref.watch(aiSearchProvider(query));
    final previous = ref.watch(aiLastOutcomeProvider);
    // Treffer merken, damit sie bei der nächsten Anfrage stehen bleiben. Nicht
    // im Build ändern: erst nach dem Frame.
    if (result case AsyncData(value: final outcome?)
        when (outcome.hits.isNotEmpty || outcome.people.isNotEmpty) &&
            outcome != previous) {
      unawaited(
        Future.microtask(() {
          if (context.mounted) {
            ref.read(aiLastOutcomeProvider.notifier).remember(outcome);
          }
        }),
      );
    }

    void titleOnly() => ref.read(aiTitleOnlyProvider.notifier).enable();

    return switch (result) {
      AsyncError(:final error) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: InlineNotice(
              message: _aiErrorMessage(l10n, error),
              actionLabel: _canRetry(error) ? l10n.retry : null,
              onAction: _canRetry(error)
                  ? () => ref.invalidate(aiSearchProvider(query))
                  : null,
            ),
          ),
          Expanded(child: noResultsFallback),
        ],
      ),
      AsyncData(:final value?)
          when value.hits.isEmpty && value.people.isEmpty =>
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              label: l10n.aiSearchResultsHeading,
              interpretation: value.interpretation,
              onTitleOnly: titleOnly,
            ),
            Expanded(
              child: _EmptyState(
                title: l10n.aiSearchEmptyTitle,
                body: l10n.aiSearchEmptyBody(query),
                bottomPadding: bottomPadding,
              ),
            ),
          ],
        ),
      AsyncData(:final value?) => CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              label: l10n.aiSearchResultsHeading,
              interpretation: value.interpretation,
              onTitleOnly: titleOnly,
            ),
          ),
          // Luft zwischen Lesart und erster Reihe.
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          DiscoverResultSlivers(
            results: [...value.people, for (final hit in value.hits) hit.title],
            libraryRefs: libraryRefs,
            onSelectTitle: onSelectTitle,
            onSelectPerson: onSelectPerson,
            bottomPadding: bottomPadding,
          ),
        ],
      ),
      // Die KI springt doch nicht an (z. B. weil die Titelsuche inzwischen
      // Treffer hat): zurück zur normalen Leere-Ansicht.
      AsyncData() => noResultsFallback,
      // Neue Anfrage läuft: Mit alten Treffern bleiben sie abgedunkelt stehen,
      // sonst zeigt das Gerüst die Wartezeit.
      _ => switch (previous) {
        final outcome? => _RefreshingState(
          outcome: outcome,
          libraryRefs: libraryRefs,
          onSelectTitle: onSelectTitle,
          onSelectPerson: onSelectPerson,
          onTitleOnly: titleOnly,
          bottomPadding: bottomPadding,
        ),
        null => _LoadingState(
          onTitleOnly: titleOnly,
          bottomPadding: bottomPadding,
        ),
      },
    };
  }
}

bool _canRetry(Object error) =>
    error is! AiFailure || error.reason != AiFailureReason.quotaExceeded;

String _aiErrorMessage(AppLocalizations l10n, Object error) => switch (error) {
  AiFailure(reason: AiFailureReason.quotaExceeded) => l10n.aiSearchErrorQuota,
  NetworkFailure() => l10n.errorNetwork,
  _ => l10n.aiSearchErrorUnavailable,
};

/// Streifen „Vorschläge der KI“ mit Schalter und der Lesart als Chips.
class _Header extends StatelessWidget {
  const _Header({
    required this.label,
    required this.interpretation,
    required this.onTitleOnly,
  });

  final String label;
  final List<AiInterpretation> interpretation;
  final VoidCallback onTitleOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ai = AppColors.of(theme).ai;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(aiSearchIcon, size: 18, color: ai),
              const SizedBox(width: 8),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: ai,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: _TitleOnlyLink(
                  label: l10n.aiSearchTitleOnly,
                  onTap: onTitleOnly,
                ),
              ),
            ],
          ),
          if (interpretation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Semantics(
              container: true,
              label: l10n.aiSearchInterpretationLabel,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final item in interpretation)
                    _InterpretationChip(label: item.label),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InterpretationChip extends StatelessWidget {
  const _InterpretationChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ai = AppColors.of(theme).ai;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ai.withValues(alpha: 0.16),
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: ai),
        ),
      ),
    );
  }
}

/// Textlink „Nur nach Titel suchen“ mit mindestens 48 dp Trefferfläche.
class _TitleOnlyLink extends StatelessWidget {
  const _TitleOnlyLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wartezustand: Hinweis, Lauf-Zeile und das Gerüst der Kacheln.
class _LoadingState extends StatelessWidget {
  const _LoadingState({required this.onTitleOnly, required this.bottomPadding});

  final VoidCallback onTitleOnly;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ai = AppColors.of(theme).ai;

    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
      children: [
        _HintBanner(onTitleOnly: onTitleOnly),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          container: true,
          child: Row(
            children: [
              Icon(aiSearchIcon, size: 18, color: ai),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.aiSearchLoading,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: ai,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _SkeletonGrid(),
      ],
    );
  }
}

/// Die Suchanfrage hat sich geändert: Hinweis mit Lauf-Zeile, darunter die
/// bisherigen Treffer abgedunkelt, bis die neuen da sind.
class _RefreshingState extends StatelessWidget {
  const _RefreshingState({
    required this.outcome,
    required this.libraryRefs,
    required this.onSelectTitle,
    required this.onSelectPerson,
    required this.onTitleOnly,
    required this.bottomPadding,
  });

  final AiSearchOutcome outcome;
  final Set<MediaRef> libraryRefs;
  final void Function(MediaRef ref) onSelectTitle;
  final void Function(int personId) onSelectPerson;
  final VoidCallback onTitleOnly;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ai = AppColors.of(theme).ai;
    return CustomScrollView(
      key: const ValueKey('ai-search-refreshing'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          sliver: SliverToBoxAdapter(
            child: _HintBanner(onTitleOnly: onTitleOnly),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Semantics(
              liveRegion: true,
              container: true,
              child: Row(
                children: [
                  Icon(aiSearchIcon, size: 18, color: ai),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.aiSearchLoading,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: ai,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: LinearProgressIndicator(minHeight: 2)),
        SliverOpacity(
          opacity: 0.45,
          sliver: SliverIgnorePointer(
            sliver: DiscoverResultSlivers(
              results: [
                ...outcome.people,
                for (final hit in outcome.hits) hit.title,
              ],
              libraryRefs: libraryRefs,
              onSelectTitle: onSelectTitle,
              onSelectPerson: onSelectPerson,
              bottomPadding: bottomPadding,
            ),
          ),
        ),
      ],
    );
  }
}

/// „Das klingt nach einer Beschreibung“ mit dem Schalter zurück zur Titelsuche.
class _HintBanner extends StatelessWidget {
  const _HintBanner({required this.onTitleOnly});

  final VoidCallback onTitleOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ai = AppColors.of(theme).ai;

    return AiGradientFrame(
      borderRadius: const BorderRadius.all(Radius.circular(18)),
      child: ColoredBox(
        color: theme.colorScheme.surfaceContainerHigh,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(aiSearchIcon, size: 16, color: ai),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.aiSearchHintTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: ai,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.aiSearchHintBody,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _TitleOnlyLink(
                  label: l10n.aiSearchTitleOnly,
                  onTap: onTitleOnly,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gerüst im Raster der Treffer, damit nichts springt, wenn sie kommen.
class _SkeletonGrid extends StatefulWidget {
  const _SkeletonGrid();

  @override
  State<_SkeletonGrid> createState() => _SkeletonGridState();
}

class _SkeletonGridState extends State<_SkeletonGrid>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final shift = _controller.value * 3 - 1.5;
          return GridView.count(
            key: const ValueKey('ai-search-skeleton'),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 2 / 3,
            children: [
              for (var i = 0; i < 4; i++)
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    gradient: LinearGradient(
                      begin: Alignment(shift - 1, 0),
                      end: Alignment(shift + 1, 0),
                      colors: [
                        colors.surfaceContainer,
                        colors.surfaceContainerHighest,
                        colors.surfaceContainer,
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.body,
    required this.bottomPadding,
  });

  final String title;
  final String body;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, bottomPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              aiSearchIcon,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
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
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
