import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// Pflicht-Attributionen für TMDB, JustWatch und die Oscar-Daten.
class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const tmdbLogo = 'assets/images/tmdb.png';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Image.asset(
            tmdbLogo,
            height: 48,
            semanticLabel: l10n.aboutTmdbLogoLabel,
          ),
          Text(l10n.aboutTmdbNotice),
          Text(l10n.aboutJustWatch),
          Text(l10n.aboutOscarData),
        ],
      ),
    );
  }
}
