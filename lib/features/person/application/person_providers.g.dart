// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
/// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.

@ProviderFor(personDetails)
final personDetailsProvider = PersonDetailsFamily._();

/// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
/// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.

final class PersonDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<PersonDetails>,
          PersonDetails,
          FutureOr<PersonDetails>
        >
    with $FutureModifier<PersonDetails>, $FutureProvider<PersonDetails> {
  /// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
  /// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.
  PersonDetailsProvider._({
    required PersonDetailsFamily super.from,
    required int super.argument,
  }) : super(
         retry: _noRetry,
         name: r'personDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$personDetailsHash();

  @override
  String toString() {
    return r'personDetailsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PersonDetails> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PersonDetails> create(Ref ref) {
    final argument = this.argument as int;
    return personDetails(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PersonDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$personDetailsHash() => r'628cbddcbdb0735bf3c0bf88814f7a0ea861adbc';

/// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
/// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.

final class PersonDetailsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PersonDetails>, int> {
  PersonDetailsFamily._()
    : super(
        retry: _noRetry,
        name: r'personDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Lädt Personen-Details inkl. Filmografie in einem TMDB-Request.
  /// Retries übernimmt bereits der `RetryInterceptor` in `TmdbClient`.

  PersonDetailsProvider call(int personId) =>
      PersonDetailsProvider._(argument: personId, from: this);

  @override
  String toString() => r'personDetailsProvider';
}

/// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
///
/// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
/// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
/// zugrunde liegende Liste zu mutieren.

@ProviderFor(personFilmography)
final personFilmographyProvider = PersonFilmographyFamily._();

/// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
///
/// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
/// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
/// zugrunde liegende Liste zu mutieren.

final class PersonFilmographyProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PersonFilmographyItem>>,
          AsyncValue<List<PersonFilmographyItem>>,
          AsyncValue<List<PersonFilmographyItem>>
        >
    with $Provider<AsyncValue<List<PersonFilmographyItem>>> {
  /// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
  ///
  /// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
  /// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
  /// zugrunde liegende Liste zu mutieren.
  PersonFilmographyProvider._({
    required PersonFilmographyFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'personFilmographyProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$personFilmographyHash();

  @override
  String toString() {
    return r'personFilmographyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<PersonFilmographyItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<PersonFilmographyItem>> create(Ref ref) {
    final argument = this.argument as int;
    return personFilmography(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<PersonFilmographyItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride:
          $SyncValueProvider<AsyncValue<List<PersonFilmographyItem>>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PersonFilmographyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$personFilmographyHash() => r'7c4720eb399918861c80287f64fa33dca84160ed';

/// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
///
/// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
/// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
/// zugrunde liegende Liste zu mutieren.

final class PersonFilmographyFamily extends $Family
    with
        $FunctionalFamilyOverride<
          AsyncValue<List<PersonFilmographyItem>>,
          int
        > {
  PersonFilmographyFamily._()
    : super(
        retry: null,
        name: r'personFilmographyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Reaktiv mit [libraryProvider] abgeglichene Filmografie.
  ///
  /// Titel aus der Bibliothek des aktuellen Nutzers (via `currentUidProvider` in
  /// [libraryProvider]) werden hervorgehoben und zuerst einsortiert, ohne die
  /// zugrunde liegende Liste zu mutieren.

  PersonFilmographyProvider call(int personId) =>
      PersonFilmographyProvider._(argument: personId, from: this);

  @override
  String toString() => r'personFilmographyProvider';
}
