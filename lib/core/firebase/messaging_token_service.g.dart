// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'messaging_token_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(messagingTokenService)
final messagingTokenServiceProvider = MessagingTokenServiceProvider._();

final class MessagingTokenServiceProvider
    extends
        $FunctionalProvider<
          MessagingTokenService,
          MessagingTokenService,
          MessagingTokenService
        >
    with $Provider<MessagingTokenService> {
  MessagingTokenServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'messagingTokenServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$messagingTokenServiceHash();

  @$internal
  @override
  $ProviderElement<MessagingTokenService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MessagingTokenService create(Ref ref) {
    return messagingTokenService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MessagingTokenService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MessagingTokenService>(value),
    );
  }
}

String _$messagingTokenServiceHash() =>
    r'c0e6882d092c8e442b9a07b89afd133a271aee91';
