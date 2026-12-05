import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/image_size.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/person.dart';
import '../../../core/error/failure.dart';
import '../../../core/time/clock_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/list_row_extent.dart';
import '../../../shared/widgets/poster_image.dart';
import '../application/person_providers.dart';
import '../domain/person_filmography.dart';

/// Detailansicht einer Person mit Profilbild, Lebensdaten, aufklappbarer
/// Biografie und mit der eigenen Bibliothek abgeglichener Filmografie.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({
    required this.personId,
    this.onSelectTitle,
    super.key,
  });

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

    final titleText = details.asData?.value.name;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titleText != null && titleText.isNotEmpty
              ? titleText
              : l10n.personTitle,
        ),
      ),
      body: switch (details) {
        AsyncLoading() => Semantics(
          label: l10n.loading,
          child: const _PersonLoadingSkeleton(),
        ),
        AsyncError(:final error) => _PersonMessageState(
          icon: Icons.error_outline,
          title: l10n.personLoadErrorTitle,
          body: _personErrorMessage(l10n, error),
          actionLabel: l10n.retry,
          onAction: () => ref.invalidate(personDetailsProvider(personId)),
        ),
        AsyncData(:final value) => _PersonContent(
          person: value,
          filmography: filmography.asData?.value ?? const [],
          now: now,
          onSelectTitle: (mediaRef) => _openTitle(context, mediaRef),
        ),
      },
    );
  }
}

/// Fehleransicht für ungültige Personen-Routenparameter (`/person/:id`).
class InvalidPersonScreen extends StatelessWidget {
  const InvalidPersonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.personTitle)),
      body: _PersonMessageState(
        icon: Icons.person_off_outlined,
        title: l10n.personInvalidIdTitle,
        body: l10n.personInvalidIdBody,
      ),
    );
  }
}

class _PersonContent extends StatelessWidget {
  const _PersonContent({
    required this.person,
    required this.filmography,
    required this.now,
    required this.onSelectTitle,
  });

  final PersonDetails person;
  final List<PersonFilmographyItem> filmography;
  final DateTime now;
  final void Function(MediaRef ref) onSelectTitle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final lifeLines = _formatLifeDates(l10n, person, now);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PosterImage(
                  posterPath: person.profilePath,
                  size: ImageSize.w342,
                  width: 108,
                  height: 162,
                  placeholderIcon: Icons.person_outline,
                  placeholderLabel: l10n.personNoPhotoLabel,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: theme.textTheme.headlineSmall,
                      ),
                      for (final line in lifeLines) ...[
                        const SizedBox(height: 6),
                        Text(
                          line,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (person.biography.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.personBiographyTitle,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  _ExpandableBiography(text: person.biography),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              l10n.personFilmographyTitle,
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        if (filmography.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                l10n.personFilmographyEmpty,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          SliverFixedExtentList.builder(
            itemExtent: listRowExtent(context, _FilmographyRow.itemExtent),
            itemCount: filmography.length,
            itemBuilder: (context, index) {
              final item = filmography[index];
              return _FilmographyRow(
                item: item,
                onTap: () => onSelectTitle(item.credit.ref),
              );
            },
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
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
    final isLong = widget.text.length > _ExpandableBiography._toggleLengthThreshold;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.text,
          maxLines: _expanded ? null : _ExpandableBiography._collapsedMaxLines,
          overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        if (isLong)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? l10n.personShowLess : l10n.personShowMore,
              ),
            ),
          ),
      ],
    );
  }
}

class _FilmographyRow extends StatelessWidget {
  const _FilmographyRow({required this.item, required this.onTap});

  static const double itemExtent = 104;

  final PersonFilmographyItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final credit = item.credit;
    final metadata = _formatCreditMetadata(l10n, credit);
    final roles = _formatCreditRoles(l10n, credit);

    return ColoredBox(
      color: item.inLibrary
          ? colorScheme.secondaryContainer.withValues(alpha: 0.35)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              PosterImage(
                posterPath: credit.posterPath,
                size: ImageSize.w185,
                width: 56,
                height: 84,
                placeholderLabel: l10n.discoverNoImageLabel,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      credit.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      metadata,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (roles.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        roles,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (item.inLibrary) ...[
                const SizedBox(width: 8),
                Container(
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
                        l10n.personInLibrary,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PersonLoadingSkeleton extends StatelessWidget {
  const _PersonLoadingSkeleton();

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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            box(width: 108, height: 162),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  box(width: 180, height: 24),
                  const SizedBox(height: 12),
                  box(width: 140, height: 16),
                  const SizedBox(height: 8),
                  box(width: 110, height: 16),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        box(width: 120, height: 20),
        const SizedBox(height: 10),
        box(height: 14),
        const SizedBox(height: 8),
        box(height: 14),
        const SizedBox(height: 8),
        box(width: 220, height: 14),
        const SizedBox(height: 24),
        box(width: 120, height: 20),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++) ...[
          Row(
            children: [
              box(width: 56, height: 84),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(width: 160, height: 18),
                    const SizedBox(height: 8),
                    box(width: 110, height: 14),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ],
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

List<String> _formatLifeDates(
  AppLocalizations l10n,
  PersonDetails person,
  DateTime now,
) {
  final lines = <String>[];
  final birthday = person.birthday;
  final deathday = person.deathday;

  if (birthday != null) {
    final formatted = _formatDate(birthday);
    if (deathday == null) {
      final age = calculateAge(birthday, now);
      lines.add(
        age != null
            ? l10n.personBornDate(formatted, age)
            : l10n.personBornDateOnly(formatted),
      );
    } else {
      lines.add(l10n.personBornDateOnly(formatted));
    }
  }

  if (deathday != null) {
    final formatted = _formatDate(deathday);
    final age = birthday != null ? calculateAge(birthday, deathday) : null;
    lines.add(
      age != null
          ? l10n.personDiedDate(formatted, age)
          : l10n.personDiedDateOnly(formatted),
    );
  }

  return lines;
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

String _personErrorMessage(AppLocalizations l10n, Object? error) =>
    switch (error) {
      NetworkFailure() => l10n.errorNetwork,
      TmdbFailure() => l10n.errorTmdb,
      NotFoundFailure() => l10n.errorNotFound,
      PermissionFailure() => l10n.errorPermission,
      AuthFailure() => l10n.errorAuth,
      _ => l10n.errorUnexpected,
    };
