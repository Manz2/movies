import 'package:material_ui/material_ui.dart';

import 'countdown_line.dart';

/// Farbgebung einer [InlineNotice].
enum InlineNoticeTone { error, info }

/// Rückmeldung, die dort im Inhalt steht, wo etwas passiert ist.
///
/// Ersetzt die Snackbar am unteren Rand: Fehler und zeitlich begrenzte
/// Rückgängig-Angebote erscheinen als Karte im Seitenfluss. Mit [countdown]
/// läuft eine Linie ab und ruft danach [onElapsed].
class InlineNotice extends StatelessWidget {
  const InlineNotice({
    required this.message,
    this.tone = InlineNoticeTone.error,
    this.actionLabel,
    this.onAction,
    this.dismissLabel,
    this.onDismiss,
    this.countdown,
    this.onElapsed,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel und onAction gehören zusammen',
       ),
       assert(
         (dismissLabel == null) == (onDismiss == null),
         'dismissLabel und onDismiss gehören zusammen',
       ),
       assert(
         (countdown == null) == (onElapsed == null),
         'countdown und onElapsed gehören zusammen',
       );

  final String message;
  final InlineNoticeTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Bedienhilfe-Text des Schließen-Knopfs.
  final String? dismissLabel;
  final VoidCallback? onDismiss;
  final Duration? countdown;
  final VoidCallback? onElapsed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (background, foreground) = switch (tone) {
      InlineNoticeTone.error => (
        colors.errorContainer,
        colors.onErrorContainer,
      ),
      InlineNoticeTone.info => (
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
    };
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      container: true,
      liveRegion: true,
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: ColoredBox(
          color: background,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          message,
                          style: textTheme.bodyMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                    ),
                    if (actionLabel case final label?)
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: foreground,
                        ),
                        onPressed: onAction,
                        child: Text(label),
                      ),
                    if (dismissLabel case final label?)
                      IconButton(
                        tooltip: label,
                        color: foreground,
                        onPressed: onDismiss,
                        icon: const Icon(Icons.close, size: 20),
                      ),
                  ],
                ),
              ),
              if (countdown case final duration?)
                CountdownLine(
                  duration: duration,
                  onElapsed: onElapsed!,
                  color: foreground,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
