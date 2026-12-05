import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class HomeAppBarButton extends StatelessWidget {
  const HomeAppBarButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.home_outlined),
    tooltip: AppLocalizations.of(context).backToLibrary,
    onPressed: onPressed,
  );
}
