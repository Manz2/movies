// Platzhalter bis zur Portierung der Features in Phase 3 (ADR-0011).
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Semantics(
        label: AppLocalizations.of(context).loading,
        child: const CircularProgressIndicator(),
      ),
    ),
  );
}

class PlaceholderHomeScreen extends StatelessWidget {
  const PlaceholderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _PlaceholderScaffold(
      title: l10n.appTitle,
      heading: l10n.placeholderHomeTitle,
      body: l10n.placeholderHomeBody,
    );
  }
}

class PlaceholderLoginScreen extends StatelessWidget {
  const PlaceholderLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _PlaceholderScaffold(
      title: l10n.appTitle,
      heading: l10n.placeholderLoginTitle,
      body: l10n.placeholderLoginBody,
    );
  }
}

class _PlaceholderScaffold extends StatelessWidget {
  const _PlaceholderScaffold({
    required this.title,
    required this.heading,
    required this.body,
  });

  final String title;
  final String heading;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(heading, style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(body, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
