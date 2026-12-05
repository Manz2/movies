// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(firebaseAuth)
final firebaseAuthProvider = FirebaseAuthProvider._();

final class FirebaseAuthProvider
    extends $FunctionalProvider<FirebaseAuth, FirebaseAuth, FirebaseAuth>
    with $Provider<FirebaseAuth> {
  FirebaseAuthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firebaseAuthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firebaseAuthHash();

  @$internal
  @override
  $ProviderElement<FirebaseAuth> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FirebaseAuth create(Ref ref) {
    return firebaseAuth(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseAuth value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseAuth>(value),
    );
  }
}

String _$firebaseAuthHash() => r'8c3e9d11b27110ca96130356b5ef4d5d34a5ffc2';

/// Firestore mit Offline-Persistenz. Die Settings müssen vor dem ersten
/// Zugriff gesetzt werden; deshalb nur über diesen Provider zugreifen.

@ProviderFor(firestore)
final firestoreProvider = FirestoreProvider._();

/// Firestore mit Offline-Persistenz. Die Settings müssen vor dem ersten
/// Zugriff gesetzt werden; deshalb nur über diesen Provider zugreifen.

final class FirestoreProvider
    extends
        $FunctionalProvider<
          FirebaseFirestore,
          FirebaseFirestore,
          FirebaseFirestore
        >
    with $Provider<FirebaseFirestore> {
  /// Firestore mit Offline-Persistenz. Die Settings müssen vor dem ersten
  /// Zugriff gesetzt werden; deshalb nur über diesen Provider zugreifen.
  FirestoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firestoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firestoreHash();

  @$internal
  @override
  $ProviderElement<FirebaseFirestore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FirebaseFirestore create(Ref ref) {
    return firestore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseFirestore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseFirestore>(value),
    );
  }
}

String _$firestoreHash() => r'08de5bffcf541b19a73e4414032f8e23e004f092';

/// Angemeldeter Nutzer; `null` = abgemeldet.

@ProviderFor(authState)
final authStateProvider = AuthStateProvider._();

/// Angemeldeter Nutzer; `null` = abgemeldet.

final class AuthStateProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  /// Angemeldeter Nutzer; `null` = abgemeldet.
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
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return authState(ref);
  }
}

String _$authStateHash() => r'4f403845df0a7b94f769c9a7d5f9b2e890f4960f';

/// UID des angemeldeten Nutzers oder `null`.
///
/// **Mandantenregel:** Jeder nutzerbezogene Provider hängt hiervon ab. Ändert
/// sich die UID, werden alle abhängigen Provider neu aufgebaut
/// (docs/architecture/06-security-and-multi-tenancy.md).

@ProviderFor(currentUid)
final currentUidProvider = CurrentUidProvider._();

/// UID des angemeldeten Nutzers oder `null`.
///
/// **Mandantenregel:** Jeder nutzerbezogene Provider hängt hiervon ab. Ändert
/// sich die UID, werden alle abhängigen Provider neu aufgebaut
/// (docs/architecture/06-security-and-multi-tenancy.md).

final class CurrentUidProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// UID des angemeldeten Nutzers oder `null`.
  ///
  /// **Mandantenregel:** Jeder nutzerbezogene Provider hängt hiervon ab. Ändert
  /// sich die UID, werden alle abhängigen Provider neu aufgebaut
  /// (docs/architecture/06-security-and-multi-tenancy.md).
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

String _$currentUidHash() => r'273859ab432628b4565d554a7b7a1acc27fa90bf';
