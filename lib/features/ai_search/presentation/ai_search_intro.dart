import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/app_colors.dart';
import 'ai_gradient_frame.dart';
import 'ai_search_section.dart';

/// Pause, bevor der Hinweis erscheint: Der Screen soll erst stehen.
const aiSearchIntroDelay = Duration(milliseconds: 900);

/// Sprechblase über der Suchleiste, die einmal pro Gerät auf die KI-Suche
/// hinweist.
///
/// Sie erscheint beim ersten Besuch von „Entdecken“ nach dem Update und merkt
/// sich das Gerät sofort, kommt also nicht wieder. Sie verschwindet mit
/// „Verstanden“, mit dem Beispiel oder sobald der Nutzer tippt ([active] ist
/// dann `false`).
class AiSearchIntro extends ConsumerStatefulWidget {
  const AiSearchIntro({
    required this.active,
    required this.onTryExample,
    super.key,
  });

  /// `false`, solange etwas im Suchfeld steht.
  final bool active;

  /// Der Nutzer tippt auf das Beispiel; es soll in die Suche übernommen werden.
  final ValueChanged<String> onTryExample;

  @override
  ConsumerState<AiSearchIntro> createState() => _AiSearchIntroState();
}

class _AiSearchIntroState extends ConsumerState<AiSearchIntro> {
  Timer? _timer;
  bool _visible = false;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    if (!ref.read(deviceSettingsProvider).aiSearchIntroSeen) {
      _timer = Timer(aiSearchIntroDelay, _show);
    }
  }

  void _show() {
    if (!mounted) return;
    setState(() => _visible = true);
    unawaited(
      ref.read(deviceSettingsProvider.notifier).markAiSearchIntroSeen(),
    );
  }

  @override
  void didUpdateWidget(AiSearchIntro oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Wer zu tippen beginnt, hat die Suche gefunden: nicht wieder einblenden.
    if (!widget.active) _dismissed = true;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _dismiss() => setState(() => _dismissed = true);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final show = _visible && !_dismissed && widget.active;
    final animate = !MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: animate ? const Duration(milliseconds: 380) : Duration.zero,
      reverseDuration: animate
          ? const Duration(milliseconds: 160)
          : Duration.zero,
      // Keine Kurve mit Überschwingen: Die Überblendung erlaubt nur 0 bis 1.
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      // Die Blase wächst aus der Suchleiste heraus (links unten).
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: .86, end: 1).animate(animation),
          alignment: Alignment.bottomLeft,
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.bottomLeft,
        children: [...previous, ?current],
      ),
      child: show
          ? _IntroBubble(
              key: const ValueKey('ai-search-intro'),
              title: l10n.aiSearchIntroTitle,
              body: l10n.aiSearchIntroBody,
              exampleLabel: l10n.aiSearchIntroExampleLabel,
              example: l10n.aiSearchIntroExample,
              dismissLabel: l10n.aiSearchIntroDismiss,
              onExample: () {
                _dismiss();
                widget.onTryExample(l10n.aiSearchIntroExample);
              },
              onDismiss: _dismiss,
            )
          : const SizedBox.shrink(key: ValueKey('ai-search-intro-hidden')),
    );
  }
}

class _IntroBubble extends StatelessWidget {
  const _IntroBubble({
    required this.title,
    required this.body,
    required this.exampleLabel,
    required this.example,
    required this.dismissLabel,
    required this.onExample,
    required this.onDismiss,
    super.key,
  });

  final String title;
  final String body;
  final String exampleLabel;
  final String example;
  final String dismissLabel;
  final VoidCallback onExample;
  final VoidCallback onDismiss;

  static const _radius = BorderRadius.all(Radius.circular(20));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final ai = AppColors.of(theme).ai;
    final background = colorScheme.surfaceContainerHigh;

    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $body',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: Colors.transparent,
              elevation: 8,
              borderRadius: _radius,
              child: AiGradientFrame(
                borderRadius: _radius,
                child: Container(
                  decoration: BoxDecoration(
                    color: background,
                    borderRadius: _radius,
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2, right: 10),
                            child: ExcludeSemantics(
                              child: Icon(aiSearchIcon, size: 20, color: ai),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title, style: theme.textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(
                                  body,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Flexible(
                            child: ActionChip(
                              avatar: Icon(
                                Icons.north_west,
                                size: 16,
                                color: ai,
                              ),
                              label: Text(
                                example,
                                overflow: TextOverflow.ellipsis,
                              ),
                              tooltip: exampleLabel,
                              onPressed: onExample,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: onDismiss,
                            child: Text(dismissLabel),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Spitze der Sprechblase, zeigt auf das KI-Zeichen der Suchleiste.
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 26),
              child: CustomPaint(
                size: const Size(18, 9),
                painter: _TailPainter(background),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter oldDelegate) => oldDelegate.color != color;
}
