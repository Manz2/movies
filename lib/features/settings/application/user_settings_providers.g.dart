// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(userSettingsRepository)
final userSettingsRepositoryProvider = UserSettingsRepositoryProvider._();

final class UserSettingsRepositoryProvider
    extends
        $FunctionalProvider<
          UserSettingsRepository?,
          UserSettingsRepository?,
          UserSettingsRepository?
        >
    with $Provider<UserSettingsRepository?> {
  UserSettingsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userSettingsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userSettingsRepositoryHash();

  @$internal
  @override
  $ProviderElement<UserSettingsRepository?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  UserSettingsRepository? create(Ref ref) {
    return userSettingsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UserSettingsRepository? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UserSettingsRepository?>(value),
    );
  }
}

String _$userSettingsRepositoryHash() =>
    r'20c50dce93792a9d768c00f449dc61cd7fca3f56';

@ProviderFor(userSettings)
final userSettingsProvider = UserSettingsProvider._();

final class UserSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserSettings>,
          AsyncValue<UserSettings>,
          AsyncValue<UserSettings>
        >
    with $Provider<AsyncValue<UserSettings>> {
  UserSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userSettingsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userSettingsHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<UserSettings>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<UserSettings> create(Ref ref) {
    return userSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<UserSettings> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<UserSettings>>(value),
    );
  }
}

String _$userSettingsHash() => r'24deeccab04b1ea708815157041a8df88fb3f1b8';

@ProviderFor(_userSettingsForUid)
final _userSettingsForUidProvider = _UserSettingsForUidFamily._();

final class _UserSettingsForUidProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserSettings>,
          UserSettings,
          Stream<UserSettings>
        >
    with $FutureModifier<UserSettings>, $StreamProvider<UserSettings> {
  _UserSettingsForUidProvider._({
    required _UserSettingsForUidFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'_userSettingsForUidProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$_userSettingsForUidHash();

  @override
  String toString() {
    return r'_userSettingsForUidProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<UserSettings> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<UserSettings> create(Ref ref) {
    final argument = this.argument as String;
    return _userSettingsForUid(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is _UserSettingsForUidProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$_userSettingsForUidHash() =>
    r'377bf91cb25b18eccd8de2d1664d8b6c8ee87208';

final class _UserSettingsForUidFamily extends $Family
    with $FunctionalFamilyOverride<Stream<UserSettings>, String> {
  _UserSettingsForUidFamily._()
    : super(
        retry: null,
        name: r'_userSettingsForUidProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  _UserSettingsForUidProvider call(String uid) =>
      _UserSettingsForUidProvider._(argument: uid, from: this);

  @override
  String toString() => r'_userSettingsForUidProvider';
}
