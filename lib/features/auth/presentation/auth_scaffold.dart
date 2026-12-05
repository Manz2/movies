import 'package:material_ui/material_ui.dart';

/// Scrollbare, zentrierte Seite der Auth-Formulare. Ohne [title] gibt es keine
/// AppBar.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final content = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: child,
        ),
      ),
    );
    return Scaffold(
      appBar: switch (title) {
        final title? => AppBar(title: Text(title)),
        null => null,
      },
      body: SafeArea(child: title == null ? Center(child: content) : content),
    );
  }
}

class AuthFeedback extends StatelessWidget {
  const AuthFeedback({required this.message, required this.isError, super.key});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: isError
            ? TextStyle(color: Theme.of(context).colorScheme.error)
            : null,
      ),
    ),
  );
}
