// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Wartezeit auf den Server vor dem Abmelden.

@ProviderFor(signOutSyncTimeout)
final signOutSyncTimeoutProvider = SignOutSyncTimeoutProvider._();

/// Wartezeit auf den Server vor dem Abmelden.

final class SignOutSyncTimeoutProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// Wartezeit auf den Server vor dem Abmelden.
  SignOutSyncTimeoutProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signOutSyncTimeoutProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signOutSyncTimeoutHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return signOutSyncTimeout(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$signOutSyncTimeoutHash() =>
    r'bd127537d5b59b4b6d5c9dd7fa832bbad7dc3606';

/// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
///
/// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
/// Settings-Screen beim Ende der Sitzung entfernt.

@ProviderFor(AccountActions)
final accountActionsProvider = AccountActionsProvider._();

/// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
///
/// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
/// Settings-Screen beim Ende der Sitzung entfernt.
final class AccountActionsProvider
    extends $NotifierProvider<AccountActions, bool> {
  /// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
  ///
  /// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
  /// Settings-Screen beim Ende der Sitzung entfernt.
  AccountActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountActionsHash();

  @$internal
  @override
  AccountActions create() => AccountActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$accountActionsHash() => r'dc5c66f843926c6bc31dacd2fca084ee950832f2';

/// Abmelden und Account-Löschung. `true`, solange einer der Abläufe läuft.
///
/// Ein laufender Ablauf hält den Provider am Leben, weil der Router den
/// Settings-Screen beim Ende der Sitzung entfernt.

abstract class _$AccountActions extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
