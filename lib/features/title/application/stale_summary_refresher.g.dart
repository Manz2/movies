// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stale_summary_refresher.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Frischt einmal pro App-Start und Konto veraltete TMDB-Auszüge im Hintergrund
/// auf (TMDB-Nutzungsbedingungen: höchstens 6 Monate).
///
/// Wartet auf die erste nicht leere Bibliothek, wählt höchstens
/// [staleRefreshLimit] Einträge und lädt sie über [titleDetailsProvider].
/// Spätere Änderungen der Bibliothek starten keinen neuen Lauf.
///
/// Geschrieben wird per `updateSummary`: Bewertung und `addedAt` bleiben
/// unberührt, und ein inzwischen gelöschter Eintrag entsteht nicht neu.

@ProviderFor(staleSummaryRefresher)
final staleSummaryRefresherProvider = StaleSummaryRefresherProvider._();

/// Frischt einmal pro App-Start und Konto veraltete TMDB-Auszüge im Hintergrund
/// auf (TMDB-Nutzungsbedingungen: höchstens 6 Monate).
///
/// Wartet auf die erste nicht leere Bibliothek, wählt höchstens
/// [staleRefreshLimit] Einträge und lädt sie über [titleDetailsProvider].
/// Spätere Änderungen der Bibliothek starten keinen neuen Lauf.
///
/// Geschrieben wird per `updateSummary`: Bewertung und `addedAt` bleiben
/// unberührt, und ein inzwischen gelöschter Eintrag entsteht nicht neu.

final class StaleSummaryRefresherProvider
    extends $FunctionalProvider<AsyncValue<void>, void, FutureOr<void>>
    with $FutureModifier<void>, $FutureProvider<void> {
  /// Frischt einmal pro App-Start und Konto veraltete TMDB-Auszüge im Hintergrund
  /// auf (TMDB-Nutzungsbedingungen: höchstens 6 Monate).
  ///
  /// Wartet auf die erste nicht leere Bibliothek, wählt höchstens
  /// [staleRefreshLimit] Einträge und lädt sie über [titleDetailsProvider].
  /// Spätere Änderungen der Bibliothek starten keinen neuen Lauf.
  ///
  /// Geschrieben wird per `updateSummary`: Bewertung und `addedAt` bleiben
  /// unberührt, und ein inzwischen gelöschter Eintrag entsteht nicht neu.
  StaleSummaryRefresherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'staleSummaryRefresherProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$staleSummaryRefresherHash();

  @$internal
  @override
  $FutureProviderElement<void> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<void> create(Ref ref) {
    return staleSummaryRefresher(ref);
  }
}

String _$staleSummaryRefresherHash() =>
    r'c0e06632082cfaa4d0999e39e74cbbbb7ad1a053';
