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

String _$authDestinationHash() => r'a2aba1ef927d24bb6abfa0779acb5849e28a207d';
