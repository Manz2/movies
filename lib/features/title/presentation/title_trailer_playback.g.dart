// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_trailer_playback.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(trailerPlayer)
final trailerPlayerProvider = TrailerPlayerProvider._();

final class TrailerPlayerProvider
    extends
        $FunctionalProvider<
          TrailerPlayerBuilder,
          TrailerPlayerBuilder,
          TrailerPlayerBuilder
        >
    with $Provider<TrailerPlayerBuilder> {
  TrailerPlayerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'trailerPlayerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$trailerPlayerHash();

  @$internal
  @override
  $ProviderElement<TrailerPlayerBuilder> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TrailerPlayerBuilder create(Ref ref) {
    return trailerPlayer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TrailerPlayerBuilder value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TrailerPlayerBuilder>(value),
    );
  }
}

String _$trailerPlayerHash() => r'e84d7cc64198b44de163595026bb26122217e514';
