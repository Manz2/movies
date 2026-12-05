// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
///
/// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
/// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
/// erfasst. Beim Abmelden oder UID-Wechsel wird jedes offene Undo verworfen.

@ProviderFor(LibraryActions)
final libraryActionsProvider = LibraryActionsProvider._();

/// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
///
/// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
/// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
/// erfasst. Beim Abmelden oder UID-Wechsel wird jedes offene Undo verworfen.
final class LibraryActionsProvider
    extends $NotifierProvider<LibraryActions, LibraryActionsState> {
  /// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
  ///
  /// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
  /// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
  /// erfasst. Beim Abmelden oder UID-Wechsel wird jedes offene Undo verworfen.
  LibraryActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryActionsHash();

  @$internal
  @override
  LibraryActions create() => LibraryActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LibraryActionsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LibraryActionsState>(value),
    );
  }
}

String _$libraryActionsHash() => r'fc31bc462507c94e90f719b70954af2215c13fa0';

/// Schreibaktionen der Bibliothek (Löschen mit Undo, Default-Sortierung, Retry).
///
/// Direkte Firestore-Schreibvorgänge nutzen die Offline-Queue ohne Transaktion
/// und blockieren die UI nicht. Spätere Fehler werden asynchron als [Failure]
/// erfasst. Beim Abmelden oder UID-Wechsel wird jedes offene Undo verworfen.

abstract class _$LibraryActions extends $Notifier<LibraryActionsState> {
  LibraryActionsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<LibraryActionsState, LibraryActionsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<LibraryActionsState, LibraryActionsState>,
              LibraryActionsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
