import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/domain/sort_option.dart';
import '../../../core/error/failure.dart';
import '../../../core/settings/app_design.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../alerts/application/alert_actions.dart';
import '../../alerts/application/alert_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../application/account_actions.dart';
import 'about_section.dart';
import 'delete_account_dialog.dart';

/// Geräte-Einstellungen, Konto-Aktionen und „Über“.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(accountActionsProvider);
    ref.listen(alertActionsProvider, (_, error) {
      if (error != null) _showError(context, error.failure);
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Stack(
        children: [
          AbsorbPointer(
            absorbing: busy,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                _SectionTitle(l10n.settingsDeviceSection),
                const _DeviceSettingsSection(),
                const _SortSettingsSection(),
                _SectionTitle(l10n.settingsAlertsSection),
                _AlertsTile(
                  onDeleteAll: () => unawaited(_deleteAllAlerts(context, ref)),
                ),
                _SectionTitle(l10n.settingsAccountSection),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: Text(l10n.settingsSignOut),
                  onTap: () => unawaited(_signOut(context, ref)),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined),
                  title: Text(l10n.settingsDeleteAccount),
                  textColor: Theme.of(context).colorScheme.error,
                  iconColor: Theme.of(context).colorScheme.error,
                  onTap: () => unawaited(_deleteAccount(context, ref)),
                ),
                _SectionTitle(l10n.settingsAboutSection),
                const AboutSection(),
              ],
            ),
          ),
          if (busy)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(semanticsLabel: l10n.loading),
            ),
        ],
      ),
    );
  }

  Future<void> _deleteAllAlerts(BuildContext context, WidgetRef ref) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAllAlertsDialog(),
    );
    // Nach einem Kontowechsel darf die Antwort nichts mehr löschen.
    if (confirmed != true ||
        !context.mounted ||
        ref.read(currentUidProvider) != uid) {
      return;
    }
    // Die Zeile darüber zeigt danach „Keine Benachrichtigungen“; eine
    // zusätzliche Meldung ist nicht nötig.
    ref.read(alertActionsProvider.notifier).deleteAll(expectedUid: uid);
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final actions = ref.read(accountActionsProvider.notifier);
    var result = await actions.signOut();
    if (result.status == SignOutStatus.unsynced) {
      if (!context.mounted || !await _confirmForcedSignOut(context)) return;
      result = await actions.signOut(force: true);
    }
    final failure = result.failure;
    if (failure != null && context.mounted) _showError(context, failure);
  }

  Future<bool> _confirmForcedSignOut(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(l10n.settingsUnsyncedTitle),
        content: Text(l10n.settingsUnsyncedBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.settingsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.settingsSignOutAnyway),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final password = await showDeleteAccountDialog(context);
    if (password == null || !context.mounted) return;
    final failure = await ref
        .read(accountActionsProvider.notifier)
        .deleteAccount(password);
    if (failure != null && context.mounted) _showError(context, failure);
  }
}

void _showError(BuildContext context, Failure failure) {
  final l10n = AppLocalizations.of(context);
  final message = switch (failure) {
    NetworkFailure() => l10n.settingsNetworkError,
    AuthFailure(code: 'wrong-password' || 'invalid-credential') =>
      l10n.settingsWrongPassword,
    AuthFailure(code: 'too-many-requests') => l10n.settingsTooManyRequests,
    _ => l10n.settingsGenericError,
  };
  unawaited(
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(l10n.settingsErrorTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.settingsOk),
          ),
        ],
      ),
    ),
  );
}

class _AlertsTile extends ConsumerWidget {
  const _AlertsTile({required this.onDeleteAll});

  final VoidCallback onDeleteAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final alerts = ref.watch(alertsProvider);
    final count = alerts.value?.length;
    return ListTile(
      leading: const Icon(Icons.notifications_off_outlined),
      title: Text(l10n.settingsDeleteAlerts),
      subtitle: Text(switch (count) {
        null when alerts.hasError => l10n.settingsAlertsUnavailable,
        null => l10n.loading,
        0 => l10n.settingsNoAlerts,
        _ => l10n.settingsAlertCount(count),
      }),
      enabled: count != null && count > 0,
      onTap: onDeleteAll,
    );
  }
}

/// Rückfrage; schließt sich bei Abmeldung oder Kontowechsel.
class _DeleteAllAlertsDialog extends ConsumerWidget {
  const _DeleteAllAlertsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.listen(currentUidProvider, (_, _) {
      final route = ModalRoute.of(context);
      if (route != null && route.isCurrent) Navigator.of(context).pop(false);
    });
    return ConfirmDialog(
      title: l10n.settingsDeleteAlertsTitle,
      message: l10n.settingsDeleteAlertsBody,
      confirmLabel: l10n.settingsDeleteAlertsConfirm,
      cancelLabel: l10n.settingsCancel,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _DeviceSettingsSection extends ConsumerStatefulWidget {
  const _DeviceSettingsSection();

  @override
  ConsumerState<_DeviceSettingsSection> createState() =>
      _DeviceSettingsSectionState();
}

class _DeviceSettingsSectionState
    extends ConsumerState<_DeviceSettingsSection> {
  static const _minFontSize = 15.0;
  static const _maxFontSize = 25.0;

  /// Wert während des Ziehens; gespeichert wird erst beim Loslassen.
  double? _draggedFontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(deviceSettingsProvider);
    final notifier = ref.read(deviceSettingsProvider.notifier);
    final fontSize = (_draggedFontSize ?? settings.fontSize).clamp(
      _minFontSize,
      _maxFontSize,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l10n.settingsTheme),
        ),
        Column(
          children: [
            for (final design in AppDesign.values)
              _DesignTile(
                design: design,
                selected: design == settings.design,
                onTap: () => unawaited(notifier.setDesign(design)),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(l10n.settingsFontSize),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Slider(
            min: _minFontSize,
            max: _maxFontSize,
            divisions: (_maxFontSize - _minFontSize).round(),
            value: fontSize,
            label: fontSize.round().toString(),
            onChanged: (value) => setState(() => _draggedFontSize = value),
            onChangeEnd: (value) {
              unawaited(notifier.setFontSize(value));
              setState(() => _draggedFontSize = null);
            },
          ),
        ),
      ],
    );
  }
}

/// Auswählbares Design mit Farbvorschau und Häkchen.
class _DesignTile extends StatelessWidget {
  const _DesignTile({
    required this.design,
    required this.selected,
    required this.onTap,
  });

  final AppDesign design;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (name, hint) = switch (design) {
      AppDesign.system => (
        l10n.settingsThemeSystem,
        l10n.settingsThemeSystemHint,
      ),
      AppDesign.matinee => (
        l10n.settingsThemeMatinee,
        l10n.settingsThemeMatineeHint,
      ),
      AppDesign.lateShow => (
        l10n.settingsThemeLateShow,
        l10n.settingsThemeLateShowHint,
      ),
      AppDesign.velvet => (
        l10n.settingsThemeVelvet,
        l10n.settingsThemeVelvetHint,
      ),
      AppDesign.credits => (
        l10n.settingsThemeCredits,
        l10n.settingsThemeCreditsHint,
      ),
    };
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: ListTile(
        leading: _DesignSwatch(design: design),
        title: Text(name),
        subtitle: Text(hint),
        trailing: selected
            ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
            : null,
        onTap: onTap,
      ),
    );
  }
}

/// Grundfarbe mit Akzentpunkt; „Automatisch“ zeigt beide Gründe geteilt.
class _DesignSwatch extends StatelessWidget {
  const _DesignSwatch({required this.design});

  final AppDesign design;

  @override
  Widget build(BuildContext context) {
    final light = AppTheme.lightFor(design).colorScheme;
    final dark = AppTheme.darkFor(design).colorScheme;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [light.surface, light.surface, dark.surface, dark.surface],
          stops: const [0, 0.5, 0.5, 1],
        ),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: dark.primary),
        child: const SizedBox.square(dimension: 16),
      ),
    );
  }
}

class _SortSettingsSection extends ConsumerWidget {
  const _SortSettingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(deviceSettingsProvider);
    void save(SortOption sort, {required bool ascending}) => unawaited(
      ref
          .read(deviceSettingsProvider.notifier)
          .setDefaultSort(sort, ascending: ascending),
    );

    return Column(
      children: [
        ListTile(
          title: Text(l10n.settingsDefaultSort),
          trailing: DropdownButton<SortOption>(
            value: settings.defaultSort,
            onChanged: (sort) {
              if (sort == null) return;
              save(sort, ascending: settings.sortAscending);
            },
            items: [
              for (final option in SortOption.values)
                DropdownMenuItem(
                  value: option,
                  child: Text(_sortLabel(l10n, option)),
                ),
            ],
          ),
        ),
        SwitchListTile(
          title: Text(l10n.settingsSortAscending),
          value: settings.sortAscending,
          onChanged: (ascending) =>
              save(settings.defaultSort, ascending: ascending),
        ),
      ],
    );
  }
}

String _sortLabel(AppLocalizations l10n, SortOption option) => switch (option) {
  SortOption.added => l10n.sortOptionAdded,
  SortOption.title => l10n.sortOptionTitle,
  SortOption.runtime => l10n.sortOptionRuntime,
  SortOption.voteAverage => l10n.sortOptionVoteAverage,
  SortOption.privateRating => l10n.sortOptionPrivateRating,
  SortOption.year => l10n.sortOptionYear,
};
