// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Schreibaktionen der Detailseite ohne `BuildContext`.
///
/// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
/// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
/// So lange bleibt die Fortschrittsanzeige beim Aktivieren eines Alerts
/// mindestens sichtbar, damit man sie lesen kann. In Tests überschreibbar.

@ProviderFor(alertStepMinimumDuration)
final alertStepMinimumDurationProvider = AlertStepMinimumDurationProvider._();

/// Schreibaktionen der Detailseite ohne `BuildContext`.
///
/// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
/// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
/// So lange bleibt die Fortschrittsanzeige beim Aktivieren eines Alerts
/// mindestens sichtbar, damit man sie lesen kann. In Tests überschreibbar.

final class AlertStepMinimumDurationProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// Schreibaktionen der Detailseite ohne `BuildContext`.
  ///
  /// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
  /// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
  /// So lange bleibt die Fortschrittsanzeige beim Aktivieren eines Alerts
  /// mindestens sichtbar, damit man sie lesen kann. In Tests überschreibbar.
  AlertStepMinimumDurationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertStepMinimumDurationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertStepMinimumDurationHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return alertStepMinimumDuration(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$alertStepMinimumDurationHash() =>
    r'e5f5f795070148e4c968592272ff9155a1c626e2';

@ProviderFor(TitleActions)
final titleActionsProvider = TitleActionsProvider._();

final class TitleActionsProvider
    extends $NotifierProvider<TitleActions, TitleActionsState> {
  TitleActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleActionsHash();

  @$internal
  @override
  TitleActions create() => TitleActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TitleActionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TitleActionsState>(value),
    );
  }
}

String _$titleActionsHash() => r'd15f2f6ad0c420b231a0191fcb6ec0729fc366f7';

abstract class _$TitleActions extends $Notifier<TitleActionsState> {
  TitleActionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TitleActionsState, TitleActionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TitleActionsState, TitleActionsState>,
              TitleActionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
