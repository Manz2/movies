import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/error/failure.dart';
import '../../../core/settings/device_settings.dart';
import '../../../l10n/app_localizations.dart';
import '../application/account_actions.dart';
import '../application/settings_actions.dart';
import '../application/user_settings_providers.dart';
import '../domain/user_settings.dart';
import 'about_section.dart';
import 'delete_account_dialog.dart';

/// Geräte- und Nutzer-Einstellungen, Konto-Aktionen und „Über“.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final busy = ref.watch(accountActionsProvider);
    ref.listen(settingsActionsProvider, (_, error) {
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
                _SectionTitle(l10n.settingsUserSection),
                const _UserSettingsSection(),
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
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(l10n.settingsTheme),
          SegmentedButton<ThemeMode>(
            segments: [
              ButtonSegment(
                value: ThemeMode.system,
                label: Text(l10n.settingsThemeSystem),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                label: Text(l10n.settingsThemeLight),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                label: Text(l10n.settingsThemeDark),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) =>
                unawaited(notifier.setThemeMode(selection.single)),
          ),
          Text(l10n.settingsFontSize),
          Slider(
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
          Text(l10n.settingsLibraryView),
          SegmentedButton<LibraryViewMode>(
            segments: [
              ButtonSegment(
                value: LibraryViewMode.list,
                label: Text(l10n.settingsLibraryViewList),
              ),
              ButtonSegment(
                value: LibraryViewMode.cover,
                label: Text(l10n.settingsLibraryViewCover),
              ),
            ],
            selected: {settings.libraryViewMode},
            onSelectionChanged: (selection) =>
                unawaited(notifier.setLibraryViewMode(selection.single)),
          ),
        ],
      ),
    );
  }
}

class _UserSettingsSection extends ConsumerWidget {
  const _UserSettingsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(userSettingsProvider);
    final enabled = settings is AsyncData<UserSettings>;
    final current = settings.value ?? const UserSettings();
    void save(SortOption sort, {required bool ascending}) => ref
        .read(settingsActionsProvider.notifier)
        .setDefaultSort(sort, ascending: ascending);

    return Column(
      children: [
        ListTile(
          title: Text(l10n.settingsDefaultSort),
          trailing: DropdownButton<SortOption>(
            value: current.defaultSort,
            onChanged: enabled
                ? (sort) {
                    if (sort == null) return;
                    save(sort, ascending: current.ascending);
                  }
                : null,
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
          value: current.ascending,
          onChanged: enabled
              ? (ascending) => save(current.defaultSort, ascending: ascending)
              : null,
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
