// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'firebase_ai_search_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(aiSearchRepository)
final aiSearchRepositoryProvider = AiSearchRepositoryProvider._();

final class AiSearchRepositoryProvider
    extends
        $FunctionalProvider<
          AiSearchRepository,
          AiSearchRepository,
          AiSearchRepository
        >
    with $Provider<AiSearchRepository> {
  AiSearchRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiSearchRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiSearchRepositoryHash();

  @$internal
  @override
  $ProviderElement<AiSearchRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AiSearchRepository create(Ref ref) {
    return aiSearchRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiSearchRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiSearchRepository>(value),
    );
  }
}

String _$aiSearchRepositoryHash() =>
    r'984cc640f1c70878e124e8af27e6dc35e72d58c1';
