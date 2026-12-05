// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legacy_user_prefs_migration.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Legacy preferences were device-wide. Claim them once so a logout or failed
/// Firestore write cannot pass them to a different account.

@ProviderFor(legacyUserPrefsMigration)
final legacyUserPrefsMigrationProvider = LegacyUserPrefsMigrationProvider._();

/// Legacy preferences were device-wide. Claim them once so a logout or failed
/// Firestore write cannot pass them to a different account.

final class LegacyUserPrefsMigrationProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Legacy preferences were device-wide. Claim them once so a logout or failed
  /// Firestore write cannot pass them to a different account.
  LegacyUserPrefsMigrationProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'legacyUserPrefsMigrationProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$legacyUserPrefsMigrationHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return legacyUserPrefsMigration(ref);
  }
}

String _$legacyUserPrefsMigrationHash() =>
    r'5cfdc0b3c7fb695fdf5abcf98e94ca75bc55b82d';
