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

@ProviderFor(TitleActions)
final titleActionsProvider = TitleActionsProvider._();

/// Schreibaktionen der Detailseite ohne `BuildContext`.
///
/// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
/// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
final class TitleActionsProvider
    extends $NotifierProvider<TitleActions, TitleActionsState> {
  /// Schreibaktionen der Detailseite ohne `BuildContext`.
  ///
  /// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
  /// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).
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

String _$titleActionsHash() => r'92f16f0f6da4f104e0b44f46efec366a6707f5ef';

/// Schreibaktionen der Detailseite ohne `BuildContext`.
///
/// Alle Schreibvorgänge sind strikt UID-gebunden (`currentUidProvider`) und
/// blockieren nicht auf ausstehende Server-Bestätigungen (ADR-0016).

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
