// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_push_notifications.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(pushNotifications)
final pushNotificationsProvider = PushNotificationsProvider._();

final class PushNotificationsProvider
    extends
        $FunctionalProvider<
          PushNotifications,
          PushNotifications,
          PushNotifications
        >
    with $Provider<PushNotifications> {
  PushNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pushNotificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pushNotificationsHash();

  @$internal
  @override
  $ProviderElement<PushNotifications> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PushNotifications create(Ref ref) {
    return pushNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PushNotifications value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PushNotifications>(value),
    );
  }
}

String _$pushNotificationsHash() => r'07a5e948a65ec537c49315fc96968b62e6a4ef05';
