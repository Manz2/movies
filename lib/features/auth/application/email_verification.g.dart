// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'email_verification.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(VerificationHistory)
final verificationHistoryProvider = VerificationHistoryProvider._();

final class VerificationHistoryProvider
    extends $NotifierProvider<VerificationHistory, VerificationHistoryState> {
  VerificationHistoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'verificationHistoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$verificationHistoryHash();

  @$internal
  @override
  VerificationHistory create() => VerificationHistory();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(VerificationHistoryState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<VerificationHistoryState>(value),
    );
  }
}

String _$verificationHistoryHash() =>
    r'8a8b9a775b4228729643091603d177642dd1ff81';

abstract class _$VerificationHistory
    extends $Notifier<VerificationHistoryState> {
  VerificationHistoryState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<VerificationHistoryState, VerificationHistoryState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<VerificationHistoryState, VerificationHistoryState>,
              VerificationHistoryState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(Registration)
final registrationProvider = RegistrationProvider._();

final class RegistrationProvider
    extends $NotifierProvider<Registration, RegistrationState> {
  RegistrationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'registrationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$registrationHash();

  @$internal
  @override
  Registration create() => Registration();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RegistrationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RegistrationState>(value),
    );
  }
}

String _$registrationHash() => r'a4508e7612a117fddd374d5bd3408ec9e5d74c68';

abstract class _$Registration extends $Notifier<RegistrationState> {
  RegistrationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<RegistrationState, RegistrationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<RegistrationState, RegistrationState>,
              RegistrationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
/// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
/// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
/// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.

@ProviderFor(verificationRefresh)
final verificationRefreshProvider = VerificationRefreshFamily._();

/// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
/// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
/// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
/// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.

final class VerificationRefreshProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
  /// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
  /// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
  /// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.
  VerificationRefreshProvider._({
    required VerificationRefreshFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'verificationRefreshProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$verificationRefreshHash();

  @override
  String toString() {
    return r'verificationRefreshProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    final argument = this.argument as String;
    return verificationRefresh(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is VerificationRefreshProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$verificationRefreshHash() =>
    r'aa6b930b2e442d77619ddd7efe22c9be27fa8762';

/// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
/// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
/// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
/// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.

final class VerificationRefreshFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<void>, String> {
  VerificationRefreshFamily._()
    : super(
        retry: null,
        name: r'verificationRefreshProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Gleicht den gecachten `emailVerified`-Wert einmal pro Sitzung und UID mit
  /// dem Server ab. Das SDK aktualisiert ihn nicht von selbst: Wurde die Adresse
  /// auf einem anderen Gerät bestätigt, bliebe sonst die Nachfrage bestehen.
  /// Schlägt der Abgleich fehl (z. B. offline), gilt der gecachte Stand.

  VerificationRefreshProvider call(String uid) =>
      VerificationRefreshProvider._(argument: uid, from: this);

  @override
  String toString() => r'verificationRefreshProvider';
}

@ProviderFor(authDestination)
final authDestinationProvider = AuthDestinationProvider._();

final class AuthDestinationProvider
    extends
        $FunctionalProvider<AuthDestination, AuthDestination, AuthDestination>
    with $Provider<AuthDestination> {
  AuthDestinationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authDestinationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authDestinationHash();

  @$internal
  @override
  $ProviderElement<AuthDestination> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthDestination create(Ref ref) {
    return authDestination(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthDestination value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthDestination>(value),
    );
  }
}

String _$authDestinationHash() => r'cad56cde13bdad38173e2e7fd28bac2644e4afb8';
