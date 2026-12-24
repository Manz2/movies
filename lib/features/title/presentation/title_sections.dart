import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../core/domain/tmdb_genres.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/tmdb_rating_format.dart';
import '../../../shared/widgets/countdown_line.dart';
import '../../../shared/widgets/fsk_logo.dart';
import '../../../shared/widgets/inline_notice.dart';
import '../../../shared/widgets/meta_chip.dart';
import '../../../shared/widgets/poster_image.dart';
import '../../../shared/widgets/star_rating_input.dart';
import '../application/title_actions.dart' show AlertEnableStep;
import 'title_labels.dart';

/// Abstand zwischen den Abschnitten der Detailseite.
const titleSectionGap = 28.0;

/// Anzahl Darsteller in der Besetzungsreihe der Detailseite.
const castPreviewCount = 20;

/// Titel, TMDB-Wertung und Metadaten am unteren Rand des Posters.
class TitleHeaderSection extends StatelessWidget {
  const TitleHeaderSection({
    required this.mediaRef,
    required this.summary,
    required this.oscarWins,
    this.onOpenOscars,
    this.numberOfSeasons,
    super.key,
  });

  final MediaRef mediaRef;
  final TitleSummary summary;
  final int oscarWins;

  /// Öffnet die Liste der gewonnenen Oscars; ohne Daten nicht antippbar.
  final VoidCallback? onOpenOscars;
  final int? numberOfSeasons;

  void _showFskDialog(BuildContext context, String fsk) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.libraryFskBadge(fsk)),
        content: Text(titleFskDescription(l10n, fsk)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.titleDialogClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                summary.title,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: -0.6,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            if (summary.voteAverage > 0) ...[
              const SizedBox(width: 16),
              _TmdbScore(voteAverage: summary.voteAverage),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MetaChip(label: titleMediaTypeLabel(l10n, mediaRef.type)),
            if (summary.year case final year?) MetaChip(label: '$year'),
            if (mediaRef.type == MediaType.tv) ...[
              if (numberOfSeasons case final count?)
                MetaChip(label: l10n.titleSeasonCount(count)),
            ] else if (summary.runtimeMinutes case final minutes?)
              MetaChip(label: formatTitleRuntime(l10n, minutes)),
            if (oscarWins > 0)
              MetaChip(
                label: l10n.oscarWinsCount(oscarWins),
                semanticLabel: onOpenOscars == null
                    ? null
                    : '${l10n.oscarWinsCount(oscarWins)}. ${l10n.oscarChipHint}',
                onTap: onOpenOscars,
                icon: Icons.emoji_events_outlined,
                iconColor: colorScheme.tertiary,
              ),
            if (summary.fsk case final fsk? when fsk.isNotEmpty)
              if (const {'0', '6', '12', '16', '18'}.contains(fsk))
                Semantics(
                  container: true,
                  label: l10n.libraryFskBadge(fsk),
                  child: Tooltip(
                    message: l10n.libraryFskBadge(fsk),
                    excludeFromSemantics: true,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: FskLogo(rating: fsk, size: 30),
                      onPressed: () => _showFskDialog(context, fsk),
                    ),
                  ),
                )
              else
                ActionChip(
                  label: Text(l10n.libraryFskBadge(fsk)),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _showFskDialog(context, fsk),
                ),
          ],
        ),
      ],
    );
  }
}

/// TMDB-Wertung auf der Skala 0–100 (D3) mit Quelle darunter.
class _TmdbScore extends StatelessWidget {
  const _TmdbScore({required this.voteAverage});

  final double voteAverage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final score = formatTmdbRating(voteAverage);
    return Semantics(
      container: true,
      label: l10n.titleTmdbRating(score),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.star_rounded,
                size: 24,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 2),
              Text(
                score,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            l10n.titleTmdbSource,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Hauptknopf „Zur Bibliothek hinzufügen“ plus beschriftete Kacheln.
///
/// Der Hauptknopf erscheint nur, solange der Titel nicht in der Bibliothek
/// ist; entfernt wird ausschließlich per langem Drücken in der Bibliothek.
/// Watchlist und Benachrichtigung bleiben beschriftet (D7). Den Trailer gibt
/// es nur per Drehen ins Querformat (D11).
///
/// Rückmeldungen stehen an der Stelle, die der Nutzer gerade bedient: Der
/// Hauptknopf wird kurz zur Quittung mit „Rückgängig“, die Watchlist-Kachel
/// zeigt ihren Zustand, und ein verweigerter Alert färbt seine Kachel.
class TitleActionsSection extends StatefulWidget {
  const TitleActionsSection({
    required this.inLibrary,
    required this.isOnWatchlist,
    required this.isAlertActive,
    required this.isAlertDenied,
    required this.isTogglingAlert,
    this.alertStep,
    required this.onAddToLibrary,
    required this.onUndoAddToLibrary,
    required this.onOpenWatchlists,
    required this.onToggleAlert,
    required this.onDismissAlertDenied,
    super.key,
  });

  /// Dauer, in der „Rückgängig“ nach dem Hinzufügen zur Bibliothek gilt.
  static const undoDuration = Duration(seconds: 4);

  final bool inLibrary;
  final bool isOnWatchlist;
  final bool isAlertActive;

  /// Das Gerät erlaubt keine Benachrichtigungen.
  final bool isAlertDenied;
  final bool isTogglingAlert;

  /// Aktueller Schritt beim Aktivieren eines Alerts, sonst `null`.
  final AlertEnableStep? alertStep;
  final VoidCallback onAddToLibrary;
  final VoidCallback onUndoAddToLibrary;
  final VoidCallback onOpenWatchlists;
  final VoidCallback onToggleAlert;
  final VoidCallback onDismissAlertDenied;

  @override
  State<TitleActionsSection> createState() => _TitleActionsSectionState();
}

class _TitleActionsSectionState extends State<TitleActionsSection> {
  /// Der Titel wurde eben hinzugefügt, „Rückgängig“ gilt noch.
  var _confirming = false;

  void _add() {
    setState(() => _confirming = true);
    widget.onAddToLibrary();
  }

  void _undo() {
    setState(() => _confirming = false);
    widget.onUndoAddToLibrary();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final denied = widget.isAlertDenied;

    final Widget library = _confirming
        ? Padding(
            key: const ValueKey('confirm'),
            padding: const EdgeInsets.only(bottom: 10),
            child: _LibraryAddedBar(
              label: l10n.titleInLibrary,
              undoLabel: l10n.titleUndo,
              duration: TitleActionsSection.undoDuration,
              onUndo: _undo,
              onElapsed: () {
                if (mounted) setState(() => _confirming = false);
              },
            ),
          )
        : widget.inLibrary
        ? const SizedBox(key: ValueKey('none'), width: double.infinity)
        : Padding(
            key: const ValueKey('add'),
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                ),
              ),
              onPressed: _add,
              icon: const Icon(Icons.bookmark_add_outlined),
              label: Text(l10n.titleAddToLibrary),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: library,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _ActionTile(
                icon: widget.isOnWatchlist
                    ? Icons.playlist_add_check
                    : Icons.playlist_add,
                label: widget.isOnWatchlist
                    ? l10n.titleWatchlistOnList
                    : l10n.titleWatchlistButton,
                selected: widget.isOnWatchlist,
                onTap: widget.onOpenWatchlists,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                icon: denied
                    ? Icons.notifications_off_outlined
                    : widget.isAlertActive
                    ? Icons.notifications_active
                    : Icons.notifications_none,
                label: denied
                    ? l10n.titleAlertDenied
                    : widget.isAlertActive
                    ? l10n.titleAlertDisable
                    : l10n.titleAlertEnable,
                selected: widget.isAlertActive && !denied,
                error: denied,
                onTap: widget.isTogglingAlert ? null : widget.onToggleAlert,
              ),
            ),
          ],
        ),
        if (widget.alertStep case final step?) ...[
          const SizedBox(height: 10),
          _AlertProgress(step: step),
        ],
        if (denied) ...[
          const SizedBox(height: 10),
          InlineNotice(
            message: l10n.titleAlertPermissionDenied,
            dismissLabel: l10n.noticeDismiss,
            onDismiss: widget.onDismissAlertDenied,
          ),
        ],
      ],
    );
  }
}

/// Zeigt, was beim Aktivieren einer Benachrichtigung gerade passiert.
class _AlertProgress extends StatelessWidget {
  const _AlertProgress({required this.step});

  final AlertEnableStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storing = step == AlertEnableStep.storing;
    final rows = [
      (l10n.titleAlertStepPermission, storing, !storing),
      (l10n.titleAlertStepStore, false, storing),
    ];
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.titleAlertProgressTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              for (final (label, done, active) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 18,
                        child: done
                            ? const Icon(Icons.check_circle, size: 18)
                            : active
                            ? const CircularProgressIndicator(strokeWidth: 2)
                            : const Icon(
                                Icons.radio_button_unchecked,
                                size: 18,
                              ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(label)),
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

/// Quittung anstelle von „Zur Bibliothek hinzufügen“: bestätigt das Hinzufügen
/// und bietet für [duration] „Rückgängig“ an.
class _LibraryAddedBar extends StatelessWidget {
  const _LibraryAddedBar({
    required this.label,
    required this.undoLabel,
    required this.duration,
    required this.onUndo,
    required this.onElapsed,
  });

  final String label;
  final String undoLabel;
  final Duration duration;
  final VoidCallback onUndo;
  final VoidCallback onElapsed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: ColoredBox(
          color: colors.secondaryContainer,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 49,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(
                      Icons.check,
                      size: 20,
                      color: colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        label,
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onSecondaryContainer,
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: onUndo,
                      child: Text(undoLabel),
                    ),
                    const SizedBox(width: 6),
                  ],
                ),
              ),
              CountdownLine(
                duration: duration,
                onElapsed: onElapsed,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.error = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  /// Die Aktion ist gescheitert; die Kachel trägt die Fehlerfarbe.
  final bool error;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final enabled = onTap != null;
    final foreground = error
        ? colorScheme.error
        : selected
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurface;

    final tile = Material(
      color: selected ? colorScheme.secondaryContainer : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        side: selected
            ? BorderSide.none
            : BorderSide(
                color: error ? colorScheme.error : colorScheme.outlineVariant,
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: foreground),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(button: true, enabled: enabled, child: tile);
  }
}

/// Hinweis, dass der Trailer per Drehen eingebettet startet (D11).
class TitleTrailerHint extends StatelessWidget {
  const TitleTrailerHint({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.screen_rotation_outlined, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            AppLocalizations.of(context).titleTrailerRotateDevice,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Interaktive 0..5-Sterne-Bewertung für Titel in der Bibliothek.
class TitleRatingSection extends StatelessWidget {
  const TitleRatingSection({
    required this.rating,
    required this.onRatingChanged,
    super.key,
  });

  final double rating;
  final ValueChanged<double> onRatingChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.titlePrivateRatingLabel,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.titlePrivateRatingValue(
                    formatDecimalRating(l10n, rating),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            StarRatingInput(
              value: rating,
              onChanged: onRatingChanged,
              semanticLabel: l10n.titlePrivateRatingLabel,
              semanticValue: (value) => l10n.titlePrivateRatingValue(
                formatDecimalRating(l10n, value),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Beschreibung, ab 220 Zeichen auf 4 Zeilen gekürzt (D10).
class TitleOverviewSection extends StatefulWidget {
  const TitleOverviewSection({required this.overview, super.key});

  final String overview;

  @override
  State<TitleOverviewSection> createState() => _TitleOverviewSectionState();
}

class _TitleOverviewSectionState extends State<TitleOverviewSection> {
  var _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = widget.overview.trim();
    final isLong = text.length > 220;
    final bodyStyle = theme.textTheme.bodyLarge?.copyWith(height: 1.45);

    if (text.isEmpty) {
      return Text(
        l10n.titleOverviewEmpty,
        style: bodyStyle?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          maxLines: _expanded || !isLong ? null : 4,
          overflow: _expanded || !isLong ? null : TextOverflow.ellipsis,
          style: bodyStyle,
        ),
        if (isLong)
          TextButton(
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(
              _expanded
                  ? l10n.titleOverviewShowLess
                  : l10n.titleOverviewShowMore,
            ),
          ),
      ],
    );
  }
}

/// Genres als Chips unter der Beschreibung.
class TitleGenresSection extends StatelessWidget {
  const TitleGenresSection({required this.genreIds, super.key});

  final List<int> genreIds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final genreLabels = [
      for (final id in genreIds)
        if (TmdbGenre.byId(id) case final genre?) titleGenreLabel(l10n, genre),
    ];
    if (genreLabels.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final label in genreLabels)
          Chip(label: Text(label), visualDensity: VisualDensity.compact),
      ],
    );
  }
}

/// Regie als antippbare Kachel (Tippen → Personenseite).
class TitleDirectorSection extends StatelessWidget {
  const TitleDirectorSection({
    required this.director,
    required this.onOpenPerson,
    super.key,
  });

  final PersonCredit director;
  final ValueChanged<int> onOpenPerson;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _FactTile(
      label: AppLocalizations.of(context).titleDirectorLabel,
      onTap: () => onOpenPerson(director.personId),
      children: [
        Text(
          director.name,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.label, required this.children, this.onTap});

  final String label;
  final List<Widget> children;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 6),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Überschrift eines Abschnitts mit optionaler Aktion rechts.
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

/// Runde Porträts der ersten [castPreviewCount] Darsteller; Tap navigiert zu
/// `/person/:id`. Bei längerer Besetzung führt „Alle anzeigen“ zur Liste.
class TitleCastSection extends StatelessWidget {
  const TitleCastSection({
    required this.cast,
    required this.onOpenPerson,
    required this.onShowAll,
    super.key,
  });

  final List<CastMember> cast;
  final ValueChanged<int> onOpenPerson;
  final VoidCallback onShowAll;

  static const _photo = 100.0;

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final textHeight = MediaQuery.textScalerOf(context).scale(56);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: l10n.titleCastHeading,
          action: cast.length > castPreviewCount
              ? TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: onShowAll,
                  child: Text(l10n.titleCastShowAll),
                )
              : null,
        ),
        SizedBox(
          height: _photo + 8 + textHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: math.min(cast.length, castPreviewCount),
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, index) {
              final member = cast[index];
              return SizedBox(
                width: 110,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onOpenPerson(member.personId),
                  child: Column(
                    children: [
                      PosterImage(
                        posterPath: member.profilePath,
                        size: ImageSize.w185,
                        placeholderLabel: member.name,
                        placeholderIcon: Icons.person_outline,
                        width: _photo,
                        height: _photo,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(_photo / 2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        member.name,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge,
                      ),
                      if (member.character case final character?
                          when character.isNotEmpty)
                        Text(
                          character,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

enum _OfferKind { flatrate, rent, buy }

/// Watch-Provider in Deutschland mit verpflichtender JustWatch-Attribution.
///
/// Ein Anbieter erscheint einmal; darunter steht, wie er den Titel anbietet.
class TitleWatchProvidersSection extends StatelessWidget {
  const TitleWatchProvidersSection({
    required this.providers,
    required this.onOpenLink,
    super.key,
  });

  final WatchProviders providers;
  final ValueChanged<String> onOpenLink;

  String _kindLabel(AppLocalizations l10n, _OfferKind kind) => switch (kind) {
    _OfferKind.flatrate => l10n.titleProvidersFlatrate,
    _OfferKind.rent => l10n.titleProvidersRent,
    _OfferKind.buy => l10n.titleProvidersBuy,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final link = providers.link;
    final hasLink = link != null && link.isNotEmpty;

    final offers = <int, (WatchProvider, Set<_OfferKind>)>{};
    for (final (kind, items) in [
      (_OfferKind.flatrate, providers.flatrate),
      (_OfferKind.rent, providers.rent),
      (_OfferKind.buy, providers.buy),
    ]) {
      for (final provider in items) {
        offers.putIfAbsent(provider.id, () => (provider, {})).$2.add(kind);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: l10n.titleProvidersHeading,
          action: hasLink
              ? TextButton.icon(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  onPressed: () => onOpenLink(link),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right, size: 18),
                  label: Text(l10n.titleProvidersOpenLink),
                )
              : null,
        ),
        if (offers.isEmpty)
          Text(
            l10n.titleProvidersEmpty,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (index, (provider, kinds)) in offers.values.indexed)
                  Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                    child: _ProviderTile(
                      provider: provider,
                      offerLabel: [
                        for (final kind in _OfferKind.values)
                          if (kinds.contains(kind)) _kindLabel(l10n, kind),
                      ].join(', '),
                      onTap: hasLink ? () => onOpenLink(link) : null,
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Text(
          l10n.titleProvidersAttribution,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({
    required this.provider,
    required this.offerLabel,
    required this.onTap,
  });

  final WatchProvider provider;
  final String offerLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return SizedBox(
      width: 96,
      child: Material(
        color: colorScheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 10),
            child: Column(
              children: [
                PosterImage(
                  posterPath: provider.logoPath,
                  size: ImageSize.w92,
                  placeholderLabel: provider.name,
                  placeholderIcon: Icons.live_tv_outlined,
                  width: 44,
                  height: 44,
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                ),
                const SizedBox(height: 8),
                Text(
                  provider.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                ),
                Text(
                  offerLabel,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empfehlungen als Poster mit Titel im Bild; Tap navigiert zum Titel.
class TitleRecommendationsSection extends StatelessWidget {
  const TitleRecommendationsSection({
    required this.recommendations,
    required this.onOpenTitle,
    super.key,
  });

  final List<RecommendedTitle> recommendations;
  final ValueChanged<MediaRef> onOpenTitle;

  static const _width = 118.0;
  static const _height = 177.0;

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(title: l10n.titleRecommendationsHeading),
        SizedBox(
          height: _height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recommendations.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (_, index) {
              final rec = recommendations[index];
              return SizedBox(
                width: _width,
                child: Material(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onOpenTitle(rec.ref),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PosterImage(
                          posterPath: rec.summary.posterPath,
                          size: ImageSize.w185,
                          placeholderLabel: rec.summary.title,
                          width: _width,
                          height: _height,
                          borderRadius: BorderRadius.zero,
                        ),
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment(0, 0.1),
                              end: Alignment.bottomCenter,
                              colors: [Color(0x00000000), Color(0xD9000000)],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 8,
                          bottom: 8,
                          child: Text(
                            rec.summary.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Nicht-blockierendes Skeleton für nachladende TMDB-Abschnitte.
class TitleDetailsSkeleton extends StatelessWidget {
  const TitleDetailsSkeleton({required this.includeHeader, super.key});

  final bool includeHeader;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;

    return Semantics(
      label: l10n.loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (includeHeader) ...[
            _SkeletonBox(width: double.infinity, height: 36, color: color),
            const SizedBox(height: 12),
            _SkeletonBox(width: 180, height: 26, color: color),
            const SizedBox(height: 20),
            _SkeletonBox(width: double.infinity, height: 52, color: color),
            const SizedBox(height: titleSectionGap),
          ],
          _SkeletonBox(width: double.infinity, height: 16, color: color),
          const SizedBox(height: 8),
          _SkeletonBox(width: double.infinity, height: 16, color: color),
          const SizedBox(height: 8),
          _SkeletonBox(width: 220, height: 16, color: color),
          const SizedBox(height: titleSectionGap),
          Row(
            children: [
              Expanded(
                child: _SkeletonBox(
                  width: double.infinity,
                  height: 72,
                  color: color,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SkeletonBox(
                  width: double.infinity,
                  height: 72,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: titleSectionGap),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _SkeletonBox(width: 96, height: 104, color: color),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(10),
    ),
  );
}
