// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'push_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Titel einer angetippten Benachrichtigung, bis die App dorthin navigieren
/// kann. Ohne Anmeldung wird er verworfen.

@ProviderFor(PendingPushTarget)
final pendingPushTargetProvider = PendingPushTargetProvider._();

/// Titel einer angetippten Benachrichtigung, bis die App dorthin navigieren
/// kann. Ohne Anmeldung wird er verworfen.
final class PendingPushTargetProvider
    extends $NotifierProvider<PendingPushTarget, MediaRef?> {
  /// Titel einer angetippten Benachrichtigung, bis die App dorthin navigieren
  /// kann. Ohne Anmeldung wird er verworfen.
  PendingPushTargetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pendingPushTargetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pendingPushTargetHash();

  @$internal
  @override
  PendingPushTarget create() => PendingPushTarget();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaRef? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaRef?>(value),
    );
  }
}

String _$pendingPushTargetHash() => r'c151f8f5066fac9f6b6ebe3b6d83be01f7ea2638';

/// Titel einer angetippten Benachrichtigung, bis die App dorthin navigieren
/// kann. Ohne Anmeldung wird er verworfen.

abstract class _$PendingPushTarget extends $Notifier<MediaRef?> {
  MediaRef? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<MediaRef?, MediaRef?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<MediaRef?, MediaRef?>,
              MediaRef?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
