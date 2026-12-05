// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(libraryRepository)
final libraryRepositoryProvider = LibraryRepositoryProvider._();

final class LibraryRepositoryProvider
    extends
        $FunctionalProvider<
          LibraryRepository?,
          LibraryRepository?,
          LibraryRepository?
        >
    with $Provider<LibraryRepository?> {
  LibraryRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryRepositoryHash();

  @$internal
  @override
  $ProviderElement<LibraryRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LibraryRepository? create(Ref ref) {
    return libraryRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryRepository?>(value),
    );
  }
}

String _$libraryRepositoryHash() => r'6186915105fb138e58fcd2d4c0e37cbc0da72a16';

@ProviderFor(library)
final libraryProvider = LibraryProvider._();

final class LibraryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibraryEntry>>,
          AsyncValue<List<LibraryEntry>>,
          AsyncValue<List<LibraryEntry>>
        >
    with $Provider<AsyncValue<List<LibraryEntry>>> {
  LibraryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<LibraryEntry>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<LibraryEntry>> create(Ref ref) {
    return library(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<LibraryEntry>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<LibraryEntry>>>(
        value,
      ),
    );
  }
}

String _$libraryHash() => r'eb21760667247ed3caadb9d24b5d053debef20ca';

@ProviderFor(_libraryForUid)
final _libraryForUidProvider = _LibraryForUidFamily._();

final class _LibraryForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibraryEntry>>,
          List<LibraryEntry>,
          Stream<List<LibraryEntry>>
        >
    with
        $FutureModifier<List<LibraryEntry>>,
        $StreamProvider<List<LibraryEntry>> {
  _LibraryForUidProvider._({
    required _LibraryForUidFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_libraryForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_libraryForUidHash();

  @override
  String toString() {
    return r'_libraryForUidProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<LibraryEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<LibraryEntry>> create(Ref ref) {
    final argument = this.argument as String;
    return _libraryForUid(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _LibraryForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_libraryForUidHash() => r'660964afb450ad7806d04b0c1b89f3b4a779e237';

final class _LibraryForUidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<LibraryEntry>>, String> {
  _LibraryForUidFamily._()
    : super(
        retry: null,
        name: r'_libraryForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _LibraryForUidProvider call(String uid) =>
      _LibraryForUidProvider._(argument: uid, from: this);

  @override
  String toString() => r'_libraryForUidProvider';
}

@ProviderFor(libraryEntry)
final libraryEntryProvider = LibraryEntryFamily._();

final class LibraryEntryProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibraryEntry?>,
          AsyncValue<LibraryEntry?>,
          AsyncValue<LibraryEntry?>
        >
    with $Provider<AsyncValue<LibraryEntry?>> {
  LibraryEntryProvider._({
    required LibraryEntryFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: null,
         name: r'libraryEntryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryEntryHash();

  @override
  String toString() {
    return r'libraryEntryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<LibraryEntry?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<LibraryEntry?> create(Ref ref) {
    final argument = this.argument as MediaRef;
    return libraryEntry(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<LibraryEntry?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<LibraryEntry?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryEntryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryEntryHash() => r'34d2a95c22010582094741ac87919d2cfca9664c';

final class LibraryEntryFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<LibraryEntry?>, MediaRef> {
  LibraryEntryFamily._()
    : super(
        retry: null,
        name: r'libraryEntryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  LibraryEntryProvider call(MediaRef media) =>
      LibraryEntryProvider._(argument: media, from: this);

  @override
  String toString() => r'libraryEntryProvider';
}

@ProviderFor(_libraryEntryForUid)
final _libraryEntryForUidProvider = _LibraryEntryForUidFamily._();

final class _LibraryEntryForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibraryEntry?>,
          LibraryEntry?,
          Stream<LibraryEntry?>
        >
    with $FutureModifier<LibraryEntry?>, $StreamProvider<LibraryEntry?> {
  _LibraryEntryForUidProvider._({
    required _LibraryEntryForUidFamily super.from,
    required (String, MediaRef) super.argument,
  }) : super(
         retry: null,
         name: r'_libraryEntryForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_libraryEntryForUidHash();

  @override
  String toString() {
    return r'_libraryEntryForUidProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<LibraryEntry?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<LibraryEntry?> create(Ref ref) {
    final argument = this.argument as (String, MediaRef);
    return _libraryEntryForUid(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is _LibraryEntryForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_libraryEntryForUidHash() =>
    r'027016d5c0cba56d59007cd3df5c85ba96bcbee5';

final class _LibraryEntryForUidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<LibraryEntry?>, (String, MediaRef)> {
  _LibraryEntryForUidFamily._()
    : super(
        retry: null,
        name: r'_libraryEntryForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _LibraryEntryForUidProvider call(String uid, MediaRef media) =>
      _LibraryEntryForUidProvider._(argument: (uid, media), from: this);

  @override
  String toString() => r'_libraryEntryForUidProvider';
}
