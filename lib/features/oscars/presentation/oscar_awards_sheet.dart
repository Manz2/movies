import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/oscar_awards.dart';

/// Zeigt, wofür [title] Oscars gewonnen hat: je Zeile Kategorie und darunter
/// die Gewinner (bei einem Titel) oder der Film (bei einer Person).
Future<void> showOscarAwardsSheet(
  BuildContext context, {
  required String title,
  required List<OscarAward> awards,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: Theme.of(context).colorScheme.surface,
  builder: (_) => OscarAwardsSheet(title: title, awards: awards),
);

class OscarAwardsSheet extends StatelessWidget {
  const OscarAwardsSheet({
    required this.title,
    required this.awards,
    super.key,
  });

  final String title;
  final List<OscarAward> awards;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(
          l10n.oscarSheetTitle(title),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        for (final award in awards)
          Semantics(
            container: true,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                Icons.emoji_events_outlined,
                color: theme.colorScheme.tertiary,
              ),
              title: Text(award.category),
              subtitle: award.detail.isEmpty ? null : Text(award.detail),
            ),
          ),
      ],
    );
  }
}
