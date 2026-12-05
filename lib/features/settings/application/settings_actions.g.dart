// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Schreibt die nutzerbezogene Standardsortierung (offline-fähig, ADR-0016).

@ProviderFor(SettingsActions)
final settingsActionsProvider = SettingsActionsProvider._();

/// Schreibt die nutzerbezogene Standardsortierung (offline-fähig, ADR-0016).
final class SettingsActionsProvider
    extends $NotifierProvider<SettingsActions, SettingsError?> {
  /// Schreibt die nutzerbezogene Standardsortierung (offline-fähig, ADR-0016).
  SettingsActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsActionsHash();

  @$internal
  @override
  SettingsActions create() => SettingsActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SettingsError? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SettingsError?>(value),
    );
  }
}

String _$settingsActionsHash() => r'eabd25ac5d9005895db4683e024dcac21190e0be';

/// Schreibt die nutzerbezogene Standardsortierung (offline-fähig, ADR-0016).

abstract class _$SettingsActions extends $Notifier<SettingsError?> {
  SettingsError? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SettingsError?, SettingsError?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SettingsError?, SettingsError?>,
              SettingsError?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
