// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Schreibaktionen über alle Alerts des angemeldeten Kontos.
///
/// Der State ist der letzte Schreibfehler. Er wird beim Abmelden oder
/// UID-Wechsel verworfen.

@ProviderFor(AlertActions)
final alertActionsProvider = AlertActionsProvider._();

/// Schreibaktionen über alle Alerts des angemeldeten Kontos.
///
/// Der State ist der letzte Schreibfehler. Er wird beim Abmelden oder
/// UID-Wechsel verworfen.
final class AlertActionsProvider
    extends $NotifierProvider<AlertActions, AlertCommandError?> {
  /// Schreibaktionen über alle Alerts des angemeldeten Kontos.
  ///
  /// Der State ist der letzte Schreibfehler. Er wird beim Abmelden oder
  /// UID-Wechsel verworfen.
  AlertActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertActionsHash();

  @$internal
  @override
  AlertActions create() => AlertActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlertCommandError? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlertCommandError?>(value),
    );
  }
}

String _$alertActionsHash() => r'fc79a40f5c5a3211de18c24c3386b1a6ad8af0b9';

/// Schreibaktionen über alle Alerts des angemeldeten Kontos.
///
/// Der State ist der letzte Schreibfehler. Er wird beim Abmelden oder
/// UID-Wechsel verworfen.

abstract class _$AlertActions extends $Notifier<AlertCommandError?> {
  AlertCommandError? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AlertCommandError?, AlertCommandError?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AlertCommandError?, AlertCommandError?>,
              AlertCommandError?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
