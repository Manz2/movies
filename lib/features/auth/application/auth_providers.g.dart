// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// `null` steht für eine abgemeldete Sitzung.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// `null` steht für eine abgemeldete Sitzung.

final class AuthStateProvider
    extends
        $FunctionalProvider<AsyncValue<AuthUser?>, AuthUser?, Stream<AuthUser?>>
    with $FutureModifier<AuthUser?>, $StreamProvider<AuthUser?> {
  /// `null` steht für eine abgemeldete Sitzung.
  AuthStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authStateHash();

  @$internal
  @override
  $StreamProviderElement<AuthUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AuthUser?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'117aee42293e43d1b1ba5345c43e840d6867a15b';

/// `true`, während Abmelden oder Account-Löschung den lokalen Cache leeren.

@ProviderFor(SessionClosing)
final sessionClosingProvider = SessionClosingProvider._();

/// `true`, während Abmelden oder Account-Löschung den lokalen Cache leeren.
final class SessionClosingProvider
    extends $NotifierProvider<SessionClosing, bool> {
  /// `true`, während Abmelden oder Account-Löschung den lokalen Cache leeren.
  SessionClosingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionClosingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionClosingHash();

  @$internal
  @override
  SessionClosing create() => SessionClosing();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sessionClosingHash() => r'c6a41c4f7e641c1c0a2ec9560e724fe29b904466';

/// `true`, während Abmelden oder Account-Löschung den lokalen Cache leeren.

abstract class _$SessionClosing extends $Notifier<bool> {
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

/// Nutzerbezogene Provider hängen für die Mandantentrennung von der UID ab.
/// Beim Schließen der Sitzung ist sie `null`, damit alle Listener enden.

@ProviderFor(currentUid)
final currentUidProvider = CurrentUidProvider._();

/// Nutzerbezogene Provider hängen für die Mandantentrennung von der UID ab.
/// Beim Schließen der Sitzung ist sie `null`, damit alle Listener enden.

final class CurrentUidProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// Nutzerbezogene Provider hängen für die Mandantentrennung von der UID ab.
  /// Beim Schließen der Sitzung ist sie `null`, damit alle Listener enden.
  CurrentUidProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentUidProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentUidHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return currentUid(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$currentUidHash() => r'29db63abe7edca4fe5d1ec623b5849e69ce082f3';
