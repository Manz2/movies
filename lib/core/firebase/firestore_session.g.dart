// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firestore_session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(firestoreSession)
final firestoreSessionProvider = FirestoreSessionProvider._();

final class FirestoreSessionProvider
    extends
        $FunctionalProvider<
          FirestoreSession,
          FirestoreSession,
          FirestoreSession
        >
    with $Provider<FirestoreSession> {
  FirestoreSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'firestoreSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$firestoreSessionHash();

  @$internal
  @override
  $ProviderElement<FirestoreSession> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FirestoreSession create(Ref ref) {
    return firestoreSession(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirestoreSession value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirestoreSession>(value),
    );
  }
}

String _$firestoreSessionHash() => r'de34fcc6afffcadf1b2e701263885be11f731b3b';
