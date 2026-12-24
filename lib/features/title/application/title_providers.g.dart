// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
/// genau einem TMDB-Request.
///
/// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
/// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
/// vervielfachen.

@ProviderFor(titleDetails)
final titleDetailsProvider = TitleDetailsFamily._();

/// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
/// genau einem TMDB-Request.
///
/// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
/// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
/// vervielfachen.

final class TitleDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleDetails>,
          TitleDetails,
          FutureOr<TitleDetails>
        >
    with $FutureModifier<TitleDetails>, $FutureProvider<TitleDetails> {
  /// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
  /// genau einem TMDB-Request.
  ///
  /// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
  /// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
  /// vervielfachen.
  TitleDetailsProvider._({
    required TitleDetailsFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: _noRetry,
         name: r'titleDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleDetailsHash();

  @override
  String toString() {
    return r'titleDetailsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<TitleDetails> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleDetails> create(Ref ref) {
    final argument = this.argument as MediaRef;
    return titleDetails(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TitleDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleDetailsHash() => r'6c7aaa48182e361e56bfc4eef3425a7515bd4c8e';

/// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
/// genau einem TMDB-Request.
///
/// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
/// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
/// vervielfachen.

final class TitleDetailsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TitleDetails>, MediaRef> {
  TitleDetailsFamily._()
    : super(
        retry: _noRetry,
        name: r'titleDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Lädt alle Detaildaten eines Titels über [TmdbClient.fetchTitleDetails] mit
  /// genau einem TMDB-Request.
  ///
  /// Retries übernimmt bereits der `RetryInterceptor` von [TmdbClient]; ein
  /// zusätzliches Riverpod-Retry würde Fehlerzustände verzögern und Anfragen
  /// vervielfachen.

  TitleDetailsProvider call(MediaRef media) =>
      TitleDetailsProvider._(argument: media, from: this);

  @override
  String toString() => r'titleDetailsProvider';
}

/// TMDB-Bewertung (0 bis 10) für Cover ohne eigenen Auszug, etwa in der
/// Watchlist. Titel der Bibliothek liefern sie aus ihrem Auszug; sonst kommt
/// sie aus [titleDetailsProvider] (ein TMDB-Request, nur für sichtbare Kacheln,
/// vom Cache der Detailseite mitgenutzt). Gespeichert wird sie nicht.
/// `null`, solange sie lädt, fehlt oder der Abruf scheitert.

@ProviderFor(tmdbRating)
final tmdbRatingProvider = TmdbRatingFamily._();

/// TMDB-Bewertung (0 bis 10) für Cover ohne eigenen Auszug, etwa in der
/// Watchlist. Titel der Bibliothek liefern sie aus ihrem Auszug; sonst kommt
/// sie aus [titleDetailsProvider] (ein TMDB-Request, nur für sichtbare Kacheln,
/// vom Cache der Detailseite mitgenutzt). Gespeichert wird sie nicht.
/// `null`, solange sie lädt, fehlt oder der Abruf scheitert.

final class TmdbRatingProvider
    extends $FunctionalProvider<double?, double?, double?>
    with $Provider<double?> {
  /// TMDB-Bewertung (0 bis 10) für Cover ohne eigenen Auszug, etwa in der
  /// Watchlist. Titel der Bibliothek liefern sie aus ihrem Auszug; sonst kommt
  /// sie aus [titleDetailsProvider] (ein TMDB-Request, nur für sichtbare Kacheln,
  /// vom Cache der Detailseite mitgenutzt). Gespeichert wird sie nicht.
  /// `null`, solange sie lädt, fehlt oder der Abruf scheitert.
  TmdbRatingProvider._({
    required TmdbRatingFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: null,
         name: r'tmdbRatingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tmdbRatingHash();

  @override
  String toString() {
    return r'tmdbRatingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<double?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  double? create(Ref ref) {
    final argument = this.argument as MediaRef;
    return tmdbRating(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TmdbRatingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tmdbRatingHash() => r'494b348ba5f5784237f3da2695f92ffe24703b7a';

/// TMDB-Bewertung (0 bis 10) für Cover ohne eigenen Auszug, etwa in der
/// Watchlist. Titel der Bibliothek liefern sie aus ihrem Auszug; sonst kommt
/// sie aus [titleDetailsProvider] (ein TMDB-Request, nur für sichtbare Kacheln,
/// vom Cache der Detailseite mitgenutzt). Gespeichert wird sie nicht.
/// `null`, solange sie lädt, fehlt oder der Abruf scheitert.

final class TmdbRatingFamily extends $Family
    with $FunctionalFamilyOverride<double?, MediaRef> {
  TmdbRatingFamily._()
    : super(
        retry: null,
        name: r'tmdbRatingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// TMDB-Bewertung (0 bis 10) für Cover ohne eigenen Auszug, etwa in der
  /// Watchlist. Titel der Bibliothek liefern sie aus ihrem Auszug; sonst kommt
  /// sie aus [titleDetailsProvider] (ein TMDB-Request, nur für sichtbare Kacheln,
  /// vom Cache der Detailseite mitgenutzt). Gespeichert wird sie nicht.
  /// `null`, solange sie lädt, fehlt oder der Abruf scheitert.

  TmdbRatingProvider call(MediaRef media) =>
      TmdbRatingProvider._(argument: media, from: this);

  @override
  String toString() => r'tmdbRatingProvider';
}

/// Liest das aktuelle Geräte-FCM-Token ohne Berechtigungsdialog.
///
/// Fehler werden geloggt und als `null` zurückgegeben, damit die Detailseite
/// auch ohne verfügbares Messaging-Token nutzbar bleibt.

@ProviderFor(CurrentMessagingToken)
final currentMessagingTokenProvider = CurrentMessagingTokenProvider._();

/// Liest das aktuelle Geräte-FCM-Token ohne Berechtigungsdialog.
///
/// Fehler werden geloggt und als `null` zurückgegeben, damit die Detailseite
/// auch ohne verfügbares Messaging-Token nutzbar bleibt.
final class CurrentMessagingTokenProvider
    extends $AsyncNotifierProvider<CurrentMessagingToken, String?> {
  /// Liest das aktuelle Geräte-FCM-Token ohne Berechtigungsdialog.
  ///
  /// Fehler werden geloggt und als `null` zurückgegeben, damit die Detailseite
  /// auch ohne verfügbares Messaging-Token nutzbar bleibt.
  CurrentMessagingTokenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentMessagingTokenProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentMessagingTokenHash();

  @$internal
  @override
  CurrentMessagingToken create() => CurrentMessagingToken();
}

String _$currentMessagingTokenHash() =>
    r'75a7784c201d4bb1b1a7c83de3b6ba684ac49965';

/// Liest das aktuelle Geräte-FCM-Token ohne Berechtigungsdialog.
///
/// Fehler werden geloggt und als `null` zurückgegeben, damit die Detailseite
/// auch ohne verfügbares Messaging-Token nutzbar bleibt.

abstract class _$CurrentMessagingToken extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, String?>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
/// [alertsProvider] oder `null`.

@ProviderFor(titleAlert)
final titleAlertProvider = TitleAlertFamily._();

/// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
/// [alertsProvider] oder `null`.

final class TitleAlertProvider
    extends $FunctionalProvider<Alert?, Alert?, Alert?>
    with $Provider<Alert?> {
  /// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
  /// [alertsProvider] oder `null`.
  TitleAlertProvider._({
    required TitleAlertFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: null,
         name: r'titleAlertProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$titleAlertHash();

  @override
  String toString() {
    return r'titleAlertProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Alert?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Alert? create(Ref ref) {
    final argument = this.argument as MediaRef;
    return titleAlert(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Alert? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Alert?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TitleAlertProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$titleAlertHash() => r'80e5e6a6197d5e77ec5d5e949620e7a540036f9b';

/// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
/// [alertsProvider] oder `null`.

final class TitleAlertFamily extends $Family
    with $FunctionalFamilyOverride<Alert?, MediaRef> {
  TitleAlertFamily._()
    : super(
        retry: null,
        name: r'titleAlertProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Liefert den gespeicherten [Alert] für [media] aus dem UID-gebundenen
  /// [alertsProvider] oder `null`.

  TitleAlertProvider call(MediaRef media) =>
      TitleAlertProvider._(argument: media, from: this);

  @override
  String toString() => r'titleAlertProvider';
}

/// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.

@ProviderFor(isTitleAlertActive)
final isTitleAlertActiveProvider = IsTitleAlertActiveFamily._();

/// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.

final class IsTitleAlertActiveProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.
  IsTitleAlertActiveProvider._({
    required IsTitleAlertActiveFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: null,
         name: r'isTitleAlertActiveProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isTitleAlertActiveHash();

  @override
  String toString() {
    return r'isTitleAlertActiveProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as MediaRef;
    return isTitleAlertActive(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsTitleAlertActiveProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isTitleAlertActiveHash() =>
    r'97db3acea63350234b01b683817d579a48092e7a';

/// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.

final class IsTitleAlertActiveFamily extends $Family
    with $FunctionalFamilyOverride<bool, MediaRef> {
  IsTitleAlertActiveFamily._()
    : super(
        retry: null,
        name: r'isTitleAlertActiveProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Ob für [media] auf diesem Gerät aktuell ein Verfügbarkeits-Alert aktiv ist.

  IsTitleAlertActiveProvider call(MediaRef media) =>
      IsTitleAlertActiveProvider._(argument: media, from: this);

  @override
  String toString() => r'isTitleAlertActiveProvider';
}

/// Ob [media] auf mindestens einer Watchlist des Kontos steht.

@ProviderFor(isTitleOnWatchlist)
final isTitleOnWatchlistProvider = IsTitleOnWatchlistFamily._();

/// Ob [media] auf mindestens einer Watchlist des Kontos steht.

final class IsTitleOnWatchlistProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Ob [media] auf mindestens einer Watchlist des Kontos steht.
  IsTitleOnWatchlistProvider._({
    required IsTitleOnWatchlistFamily super.from,
    required MediaRef super.argument,
  }) : super(
         retry: null,
         name: r'isTitleOnWatchlistProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$isTitleOnWatchlistHash();

  @override
  String toString() {
    return r'isTitleOnWatchlistProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    final argument = this.argument as MediaRef;
    return isTitleOnWatchlist(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is IsTitleOnWatchlistProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$isTitleOnWatchlistHash() =>
    r'cc9ff1b8ed1c0d4c6174c2c0c62fa8432b7bdb09';

/// Ob [media] auf mindestens einer Watchlist des Kontos steht.

final class IsTitleOnWatchlistFamily extends $Family
    with $FunctionalFamilyOverride<bool, MediaRef> {
  IsTitleOnWatchlistFamily._()
    : super(
        retry: null,
        name: r'isTitleOnWatchlistProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Ob [media] auf mindestens einer Watchlist des Kontos steht.

  IsTitleOnWatchlistProvider call(MediaRef media) =>
      IsTitleOnWatchlistProvider._(argument: media, from: this);

  @override
  String toString() => r'isTitleOnWatchlistProvider';
}
