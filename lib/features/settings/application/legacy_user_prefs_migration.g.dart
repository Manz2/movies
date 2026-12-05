// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legacy_user_prefs_migration.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Legacy preferences were device-wide. Claim the current watchlist once so a
/// logout or failed Firestore write cannot pass it to a different account. The
/// legacy sort order becomes a device setting (`migrateLegacySort`, ADR-0020).

@ProviderFor(legacyUserPrefsMigration)
final legacyUserPrefsMigrationProvider = LegacyUserPrefsMigrationProvider._();

/// Legacy preferences were device-wide. Claim the current watchlist once so a
/// logout or failed Firestore write cannot pass it to a different account. The
/// legacy sort order becomes a device setting (`migrateLegacySort`, ADR-0020).

final class LegacyUserPrefsMigrationProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Legacy preferences were device-wide. Claim the current watchlist once so a
  /// logout or failed Firestore write cannot pass it to a different account. The
  /// legacy sort order becomes a device setting (`migrateLegacySort`, ADR-0020).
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
    r'fa753a125155648a634e1ff6032bba2e9f54cabc';
