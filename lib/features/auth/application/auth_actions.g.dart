// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Login and registration both change the Firebase session. Keep their guard
/// alive when either form leaves the navigation stack.

@ProviderFor(AuthSessionSubmission)
final authSessionSubmissionProvider = AuthSessionSubmissionProvider._();

/// Login and registration both change the Firebase session. Keep their guard
/// alive when either form leaves the navigation stack.
final class AuthSessionSubmissionProvider
    extends $NotifierProvider<AuthSessionSubmission, bool> {
  /// Login and registration both change the Firebase session. Keep their guard
  /// alive when either form leaves the navigation stack.
  AuthSessionSubmissionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authSessionSubmissionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authSessionSubmissionHash();

  @$internal
  @override
  AuthSessionSubmission create() => AuthSessionSubmission();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$authSessionSubmissionHash() =>
    r'539be0182bbfebc54b6201de74789aeb7b532ece';

/// Login and registration both change the Firebase session. Keep their guard
/// alive when either form leaves the navigation stack.

abstract class _$AuthSessionSubmission extends $Notifier<bool> {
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

@ProviderFor(AuthFormActions)
final authFormActionsProvider = AuthFormActionsFamily._();

final class AuthFormActionsProvider
    extends $AsyncNotifierProvider<AuthFormActions, bool> {
  AuthFormActionsProvider._({
    required AuthFormActionsFamily super.from,
    required AuthFormKind super.argument,
  }) : super(
         retry: null,
         name: r'authFormActionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$authFormActionsHash();

  @override
  String toString() {
    return r'authFormActionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AuthFormActions create() => AuthFormActions();

  @override
  bool operator ==(Object other) {
    return other is AuthFormActionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$authFormActionsHash() => r'c0a5acd6639ba57d75b69d6dd612c3bf179d9ce6';

final class AuthFormActionsFamily extends $Family
    with
        $ClassFamilyOverride<
          AuthFormActions,
          AsyncValue<bool>,
          bool,
          FutureOr<bool>,
          AuthFormKind
        > {
  AuthFormActionsFamily._()
    : super(
        retry: null,
        name: r'authFormActionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  AuthFormActionsProvider call(AuthFormKind kind) =>
      AuthFormActionsProvider._(argument: kind, from: this);

  @override
  String toString() => r'authFormActionsProvider';
}

abstract class _$AuthFormActions extends $AsyncNotifier<bool> {
  late final _$args = ref.$arg as AuthFormKind;
  AuthFormKind get kind => _$args;

  FutureOr<bool> build(AuthFormKind kind);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<bool>, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<bool>, bool>,
              AsyncValue<bool>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

@ProviderFor(VerificationActions)
final verificationActionsProvider = VerificationActionsFamily._();

final class VerificationActionsProvider
    extends $AsyncNotifierProvider<VerificationActions, VerificationFeedback?> {
  VerificationActionsProvider._({
    required VerificationActionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'verificationActionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$verificationActionsHash();

  @override
  String toString() {
    return r'verificationActionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  VerificationActions create() => VerificationActions();

  @override
  bool operator ==(Object other) {
    return other is VerificationActionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$verificationActionsHash() =>
    r'73e708e48d467d90fd0c6e8412095958274ba193';

final class VerificationActionsFamily extends $Family
    with
        $ClassFamilyOverride<
          VerificationActions,
          AsyncValue<VerificationFeedback?>,
          VerificationFeedback?,
          FutureOr<VerificationFeedback?>,
          String
        > {
  VerificationActionsFamily._()
    : super(
        retry: null,
        name: r'verificationActionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  VerificationActionsProvider call(String uid) =>
      VerificationActionsProvider._(argument: uid, from: this);

  @override
  String toString() => r'verificationActionsProvider';
}

abstract class _$VerificationActions
    extends $AsyncNotifier<VerificationFeedback?> {
  late final _$args = ref.$arg as String;
  String get uid => _$args;

  FutureOr<VerificationFeedback?> build(String uid);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<VerificationFeedback?>, VerificationFeedback?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<VerificationFeedback?>,
                VerificationFeedback?
              >,
              AsyncValue<VerificationFeedback?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
