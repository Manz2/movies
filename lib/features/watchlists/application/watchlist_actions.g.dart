// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watchlist_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Sichtbare, deterministisch sortierte Watchlists des aktiven Kontos.
///
/// Blendet lokal gelöschte Listen bis zum nächsten Firestore-Snapshot aus.

@ProviderFor(visibleWatchlists)
final visibleWatchlistsProvider = VisibleWatchlistsProvider._();

/// Sichtbare, deterministisch sortierte Watchlists des aktiven Kontos.
///
/// Blendet lokal gelöschte Listen bis zum nächsten Firestore-Snapshot aus.

final class VisibleWatchlistsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Watchlist>>,
          AsyncValue<List<Watchlist>>,
          AsyncValue<List<Watchlist>>
        >
    with $Provider<AsyncValue<List<Watchlist>>> {
  /// Sichtbare, deterministisch sortierte Watchlists des aktiven Kontos.
  ///
  /// Blendet lokal gelöschte Listen bis zum nächsten Firestore-Snapshot aus.
  VisibleWatchlistsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleWatchlistsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleWatchlistsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Watchlist>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Watchlist>> create(Ref ref) {
    return visibleWatchlists(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Watchlist>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Watchlist>>>(value),
    );
  }
}

String _$visibleWatchlistsHash() => r'c24388acce285cb56d1fd1bb3312835eae4a8dc3';

/// Leitet die aktive Watchlist ab.
///
/// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
/// `/watchlists/:id`) → die auf diesem Gerät gemerkte Auswahl ([DeviceSettings.selectedWatchlistId]) →
/// erste vorhandene Watchlist.

@ProviderFor(activeWatchlist)
final activeWatchlistProvider = ActiveWatchlistFamily._();

/// Leitet die aktive Watchlist ab.
///
/// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
/// `/watchlists/:id`) → die auf diesem Gerät gemerkte Auswahl ([DeviceSettings.selectedWatchlistId]) →
/// erste vorhandene Watchlist.

final class ActiveWatchlistProvider
    extends
        $FunctionalProvider<
          AsyncValue<Watchlist?>,
          AsyncValue<Watchlist?>,
          AsyncValue<Watchlist?>
        >
    with $Provider<AsyncValue<Watchlist?>> {
  /// Leitet die aktive Watchlist ab.
  ///
  /// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
  /// `/watchlists/:id`) → die auf diesem Gerät gemerkte Auswahl ([DeviceSettings.selectedWatchlistId]) →
  /// erste vorhandene Watchlist.
  ActiveWatchlistProvider._({
    required ActiveWatchlistFamily super.from,
    required String? super.argument,
  }) : super(
         retry: null,
         name: r'activeWatchlistProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activeWatchlistHash();

  @override
  String toString() {
    return r'activeWatchlistProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<Watchlist?>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<Watchlist?> create(Ref ref) {
    final argument = this.argument as String?;
    return activeWatchlist(ref, requestedId: argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<Watchlist?> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<Watchlist?>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ActiveWatchlistProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activeWatchlistHash() => r'7d30e14cb1309dd1d05e91916c56c7e36d4df3b9';

/// Leitet die aktive Watchlist ab.
///
/// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
/// `/watchlists/:id`) → die auf diesem Gerät gemerkte Auswahl ([DeviceSettings.selectedWatchlistId]) →
/// erste vorhandene Watchlist.

final class ActiveWatchlistFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<Watchlist?>, String?> {
  ActiveWatchlistFamily._()
    : super(
        retry: null,
        name: r'activeWatchlistProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Leitet die aktive Watchlist ab.
  ///
  /// Priorität: explizite lokale Auswahl → [requestedId] (z. B. Deep-Link
  /// `/watchlists/:id`) → die auf diesem Gerät gemerkte Auswahl ([DeviceSettings.selectedWatchlistId]) →
  /// erste vorhandene Watchlist.

  ActiveWatchlistProvider call({String? requestedId}) =>
      ActiveWatchlistProvider._(argument: requestedId, from: this);

  @override
  String toString() => r'activeWatchlistProvider';
}

/// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
///
/// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.

@ProviderFor(visibleWatchlistItems)
final visibleWatchlistItemsProvider = VisibleWatchlistItemsFamily._();

/// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
///
/// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.

final class VisibleWatchlistItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<WatchlistItem>>,
          AsyncValue<List<WatchlistItem>>,
          AsyncValue<List<WatchlistItem>>
        >
    with $Provider<AsyncValue<List<WatchlistItem>>> {
  /// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
  ///
  /// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.
  VisibleWatchlistItemsProvider._({
    required VisibleWatchlistItemsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'visibleWatchlistItemsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$visibleWatchlistItemsHash();

  @override
  String toString() {
    return r'visibleWatchlistItemsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AsyncValue<List<WatchlistItem>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<WatchlistItem>> create(Ref ref) {
    final argument = this.argument as String;
    return visibleWatchlistItems(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<WatchlistItem>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<WatchlistItem>>>(
        value,
      ),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is VisibleWatchlistItemsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$visibleWatchlistItemsHash() =>
    r'd3add85c58e17c6f2e1b1f088ad6a35bfbce90ec';

/// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
///
/// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.

final class VisibleWatchlistItemsFamily extends $Family
    with $FunctionalFamilyOverride<AsyncValue<List<WatchlistItem>>, String> {
  VisibleWatchlistItemsFamily._()
    : super(
        retry: null,
        name: r'visibleWatchlistItemsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Sichtbare Items einer Watchlist, sortiert nach `addedAt` (neueste zuerst).
  ///
  /// Blendet lokal weggewischte Items bis zum nächsten Snapshot aus.

  VisibleWatchlistItemsProvider call(String watchlistId) =>
      VisibleWatchlistItemsProvider._(argument: watchlistId, from: this);

  @override
  String toString() => r'visibleWatchlistItemsProvider';
}

/// Schreibaktionen für Watchlists (Auswahl, Anlegen, Umbenennen, Löschen,
/// Item-Entfernen mit UID-gebundenem Undo, Retry).
///
/// Alle Firestore-Schreibvorgänge blockieren weder UI noch Dialoge (ADR-0016).
/// Asynchrone Fehler werden als [Failure] gemeldet und nur angezeigt, solange
/// dieselbe UID aktiv ist.

@ProviderFor(WatchlistActions)
final watchlistActionsProvider = WatchlistActionsProvider._();

/// Schreibaktionen für Watchlists (Auswahl, Anlegen, Umbenennen, Löschen,
/// Item-Entfernen mit UID-gebundenem Undo, Retry).
///
/// Alle Firestore-Schreibvorgänge blockieren weder UI noch Dialoge (ADR-0016).
/// Asynchrone Fehler werden als [Failure] gemeldet und nur angezeigt, solange
/// dieselbe UID aktiv ist.
final class WatchlistActionsProvider
    extends $NotifierProvider<WatchlistActions, WatchlistActionsState> {
  /// Schreibaktionen für Watchlists (Auswahl, Anlegen, Umbenennen, Löschen,
  /// Item-Entfernen mit UID-gebundenem Undo, Retry).
  ///
  /// Alle Firestore-Schreibvorgänge blockieren weder UI noch Dialoge (ADR-0016).
  /// Asynchrone Fehler werden als [Failure] gemeldet und nur angezeigt, solange
  /// dieselbe UID aktiv ist.
  WatchlistActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'watchlistActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$watchlistActionsHash();

  @$internal
  @override
  WatchlistActions create() => WatchlistActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WatchlistActionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WatchlistActionsState>(value),
    );
  }
}

String _$watchlistActionsHash() => r'2acfb80a32f8b5baa555915ffc45df6bc265a332';

/// Schreibaktionen für Watchlists (Auswahl, Anlegen, Umbenennen, Löschen,
/// Item-Entfernen mit UID-gebundenem Undo, Retry).
///
/// Alle Firestore-Schreibvorgänge blockieren weder UI noch Dialoge (ADR-0016).
/// Asynchrone Fehler werden als [Failure] gemeldet und nur angezeigt, solange
/// dieselbe UID aktiv ist.

abstract class _$WatchlistActions extends $Notifier<WatchlistActionsState> {
  WatchlistActionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<WatchlistActionsState, WatchlistActionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<WatchlistActionsState, WatchlistActionsState>,
              WatchlistActionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
