// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(alertRepository)
final alertRepositoryProvider = AlertRepositoryProvider._();

final class AlertRepositoryProvider
    extends
        $FunctionalProvider<
          AlertRepository?,
          AlertRepository?,
          AlertRepository?
        >
    with $Provider<AlertRepository?> {
  AlertRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertRepositoryHash();

  @$internal
  @override
  $ProviderElement<AlertRepository?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AlertRepository? create(Ref ref) {
    return alertRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AlertRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AlertRepository?>(value),
    );
  }
}

String _$alertRepositoryHash() => r'97c84a2194f1ec1c0b94e1715d20ef61cd43caa7';

@ProviderFor(alerts)
final alertsProvider = AlertsProvider._();

final class AlertsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Alert>>,
          AsyncValue<List<Alert>>,
          AsyncValue<List<Alert>>
        >
    with $Provider<AsyncValue<List<Alert>>> {
  AlertsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'alertsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alertsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<List<Alert>>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<List<Alert>> create(Ref ref) {
    return alerts(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<List<Alert>> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<List<Alert>>>(value),
    );
  }
}

String _$alertsHash() => r'11671ce1bf13bbfd9c0373ac363f719e3e22b083';

@ProviderFor(_alertsForUid)
final _alertsForUidProvider = _AlertsForUidFamily._();

final class _AlertsForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Alert>>,
          List<Alert>,
          Stream<List<Alert>>
        >
    with $FutureModifier<List<Alert>>, $StreamProvider<List<Alert>> {
  _AlertsForUidProvider._({
    required _AlertsForUidFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_alertsForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_alertsForUidHash();

  @override
  String toString() {
    return r'_alertsForUidProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Alert>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Alert>> create(Ref ref) {
    final argument = this.argument as String;
    return _alertsForUid(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _AlertsForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_alertsForUidHash() => r'b3888b33ffcc586a25179a602e897b0cfa4f61f4';

final class _AlertsForUidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Alert>>, String> {
  _AlertsForUidFamily._()
    : super(
        retry: null,
        name: r'_alertsForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _AlertsForUidProvider call(String uid) =>
      _AlertsForUidProvider._(argument: uid, from: this);

  @override
  String toString() => r'_alertsForUidProvider';
}
