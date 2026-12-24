// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_search_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// „Nur nach Titel suchen“: schaltet die KI für die aktuelle Suche ab.
///
/// Wird zurückgesetzt, sobald die Suche geleert wird.

@ProviderFor(AiTitleOnly)
final aiTitleOnlyProvider = AiTitleOnlyProvider._();

/// „Nur nach Titel suchen“: schaltet die KI für die aktuelle Suche ab.
///
/// Wird zurückgesetzt, sobald die Suche geleert wird.
final class AiTitleOnlyProvider extends $NotifierProvider<AiTitleOnly, bool> {
  /// „Nur nach Titel suchen“: schaltet die KI für die aktuelle Suche ab.
  ///
  /// Wird zurückgesetzt, sobald die Suche geleert wird.
  AiTitleOnlyProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiTitleOnlyProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiTitleOnlyHash();

  @$internal
  @override
  AiTitleOnly create() => AiTitleOnly();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$aiTitleOnlyHash() => r'695187a99dfddf61d05f7872dda0a2d535c13d3c';

/// „Nur nach Titel suchen“: schaltet die KI für die aktuelle Suche ab.
///
/// Wird zurückgesetzt, sobald die Suche geleert wird.

abstract class _$AiTitleOnly extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Zuletzt gelieferte KI-Treffer, solange die Suche nicht geleert wird.
///
/// Wer den Suchbegriff ändert, sieht so weiter die alten Treffer (abgedunkelt),
/// bis die neue Antwort da ist, statt dass das Ergebnis komplett neu lädt.
/// Hängt an [currentUidProvider], damit nach einem Kontowechsel nichts bleibt.

@ProviderFor(AiLastOutcome)
final aiLastOutcomeProvider = AiLastOutcomeProvider._();

/// Zuletzt gelieferte KI-Treffer, solange die Suche nicht geleert wird.
///
/// Wer den Suchbegriff ändert, sieht so weiter die alten Treffer (abgedunkelt),
/// bis die neue Antwort da ist, statt dass das Ergebnis komplett neu lädt.
/// Hängt an [currentUidProvider], damit nach einem Kontowechsel nichts bleibt.
final class AiLastOutcomeProvider
    extends $NotifierProvider<AiLastOutcome, AiSearchOutcome?> {
  /// Zuletzt gelieferte KI-Treffer, solange die Suche nicht geleert wird.
  ///
  /// Wer den Suchbegriff ändert, sieht so weiter die alten Treffer (abgedunkelt),
  /// bis die neue Antwort da ist, statt dass das Ergebnis komplett neu lädt.
  /// Hängt an [currentUidProvider], damit nach einem Kontowechsel nichts bleibt.
  AiLastOutcomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiLastOutcomeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiLastOutcomeHash();

  @$internal
  @override
  AiLastOutcome create() => AiLastOutcome();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AiSearchOutcome? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AiSearchOutcome?>(value),
    );
  }
}

String _$aiLastOutcomeHash() => r'243b034aef69dee79feea3abdab0b90690ee5ef3';

/// Zuletzt gelieferte KI-Treffer, solange die Suche nicht geleert wird.
///
/// Wer den Suchbegriff ändert, sieht so weiter die alten Treffer (abgedunkelt),
/// bis die neue Antwort da ist, statt dass das Ergebnis komplett neu lädt.
/// Hängt an [currentUidProvider], damit nach einem Kontowechsel nichts bleibt.

abstract class _$AiLastOutcome extends $Notifier<AiSearchOutcome?> {
  AiSearchOutcome? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AiSearchOutcome?, AiSearchOutcome?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AiSearchOutcome?, AiSearchOutcome?>,
              AiSearchOutcome?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
///
/// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
/// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
/// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
/// ein Wechsel des Nutzers baut es neu auf.

@ProviderFor(aiSearch)
final aiSearchProvider = AiSearchFamily._();

/// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
///
/// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
/// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
/// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
/// ein Wechsel des Nutzers baut es neu auf.

final class AiSearchProvider
    extends
        $FunctionalProvider<
          AsyncValue<AiSearchOutcome?>,
          AiSearchOutcome?,
          FutureOr<AiSearchOutcome?>
        >
    with $FutureModifier<AiSearchOutcome?>, $FutureProvider<AiSearchOutcome?> {
  /// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
  ///
  /// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
  /// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
  /// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
  /// ein Wechsel des Nutzers baut es neu auf.
  AiSearchProvider._({
    required AiSearchFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'aiSearchProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$aiSearchHash();

  @override
  String toString() {
    return r'aiSearchProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<AiSearchOutcome?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AiSearchOutcome?> create(Ref ref) {
    final argument = this.argument as String;
    return aiSearch(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AiSearchProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$aiSearchHash() => r'7cca578c4fd70baf6d189f8045f3cb5ad4a18132';

/// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
///
/// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
/// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
/// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
/// ein Wechsel des Nutzers baut es neu auf.

final class AiSearchFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<AiSearchOutcome?>, String> {
  AiSearchFamily._()
    : super(
        retry: _noRetry,
        name: r'aiSearchProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// KI-Suche für [query]; `null`, wenn sie nicht anspringt.
  ///
  /// Sie läuft nur, wenn der Begriff mindestens [aiSearchMinQueryLength]
  /// Zeichen hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche
  /// weder Titel noch Personen liefert. Das Ergebnis bleibt je Begriff erhalten;
  /// ein Wechsel des Nutzers baut es neu auf.

  AiSearchProvider call(String query) =>
      AiSearchProvider._(argument: query, from: this);

  @override
  String toString() => r'aiSearchProvider';
}

/// Ob die KI für die aktuelle Suche zuständig ist.
///
/// Das gilt, wenn der Begriff mindestens [aiSearchMinQueryLength] Zeichen
/// hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche weder
/// Titel noch Personen fand. Bis die Titelsuche geantwortet hat oder wenn sie
/// scheitert, bleibt die KI aus.

@ProviderFor(aiSearchActive)
final aiSearchActiveProvider = AiSearchActiveProvider._();

/// Ob die KI für die aktuelle Suche zuständig ist.
///
/// Das gilt, wenn der Begriff mindestens [aiSearchMinQueryLength] Zeichen
/// hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche weder
/// Titel noch Personen fand. Bis die Titelsuche geantwortet hat oder wenn sie
/// scheitert, bleibt die KI aus.

final class AiSearchActiveProvider extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Ob die KI für die aktuelle Suche zuständig ist.
  ///
  /// Das gilt, wenn der Begriff mindestens [aiSearchMinQueryLength] Zeichen
  /// hat, „Nur nach Titel suchen“ nicht gewählt ist und die Titelsuche weder
  /// Titel noch Personen fand. Bis die Titelsuche geantwortet hat oder wenn sie
  /// scheitert, bleibt die KI aus.
  AiSearchActiveProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'aiSearchActiveProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$aiSearchActiveHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return aiSearchActive(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$aiSearchActiveHash() => r'16be3eab00379f60b8862c0cdfb9994d443bf47b';
