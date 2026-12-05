import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/domain/media_ref.dart';
import '../../../core/domain/title.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/poster_title_tile.dart';
import '../application/title_actions.dart';
import '../application/title_providers.dart';
import 'title_labels.dart';

/// Vollständige Besetzung eines Titels (`/title/:type/:id/cast`).
class TitleCastScreen extends ConsumerWidget {
  const TitleCastScreen({required this.mediaRef, super.key});

  final MediaRef mediaRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(titleDetailsProvider(mediaRef));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.titleCastHeading)),
      body: switch (details) {
        AsyncData(:final value) when value.cast.isNotEmpty => GridView.builder(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            16 + MediaQuery.paddingOf(context).bottom,
          ),
          // Auf dem Handy im Hochformat zwei Spalten.
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2 / 3,
          ),
          itemCount: value.cast.length,
          itemBuilder: (_, index) => _CastTile(member: value.cast[index]),
        ),
        AsyncData() => Center(child: Text(l10n.titleCastEmpty)),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  titleErrorMessage(l10n, error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.tonal(
                  onPressed: () => ref
                      .read(titleActionsProvider.notifier)
                      .retryDetails(mediaRef),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Großes Porträt mit Name und Rolle auf dem Bild.
class _CastTile extends StatelessWidget {
  const _CastTile({required this.member});

  final CastMember member;

  @override
  Widget build(BuildContext context) {
    final character = member.character;
    return PosterTitleTile(
      posterPath: member.profilePath,
      title: member.name,
      detail: character == null || character.isEmpty ? null : character,
      placeholderLabel: member.name,
      placeholderIcon: Icons.person_outline,
      onTap: () => context.push<void>(Routes.person(member.personId)),
    );
  }
}
