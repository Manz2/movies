// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Failure {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Failure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure()';
}


}

/// @nodoc
class $FailureCopyWith<$Res>  {
$FailureCopyWith(Failure _, $Res Function(Failure) __);
}


/// Adds pattern-matching-related methods to [Failure].
extension FailurePatterns on Failure {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NetworkFailure value)?  network,TResult Function( TmdbFailure value)?  tmdb,TResult Function( NotFoundFailure value)?  notFound,TResult Function( PermissionFailure value)?  permission,TResult Function( AuthFailure value)?  auth,TResult Function( AiFailure value)?  ai,TResult Function( UnexpectedFailure value)?  unexpected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TmdbFailure() when tmdb != null:
return tmdb(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case PermissionFailure() when permission != null:
return permission(_that);case AuthFailure() when auth != null:
return auth(_that);case AiFailure() when ai != null:
return ai(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NetworkFailure value)  network,required TResult Function( TmdbFailure value)  tmdb,required TResult Function( NotFoundFailure value)  notFound,required TResult Function( PermissionFailure value)  permission,required TResult Function( AuthFailure value)  auth,required TResult Function( AiFailure value)  ai,required TResult Function( UnexpectedFailure value)  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure():
return network(_that);case TmdbFailure():
return tmdb(_that);case NotFoundFailure():
return notFound(_that);case PermissionFailure():
return permission(_that);case AuthFailure():
return auth(_that);case AiFailure():
return ai(_that);case UnexpectedFailure():
return unexpected(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NetworkFailure value)?  network,TResult? Function( TmdbFailure value)?  tmdb,TResult? Function( NotFoundFailure value)?  notFound,TResult? Function( PermissionFailure value)?  permission,TResult? Function( AuthFailure value)?  auth,TResult? Function( AiFailure value)?  ai,TResult? Function( UnexpectedFailure value)?  unexpected,}){
final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network(_that);case TmdbFailure() when tmdb != null:
return tmdb(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case PermissionFailure() when permission != null:
return permission(_that);case AuthFailure() when auth != null:
return auth(_that);case AiFailure() when ai != null:
return ai(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  network,TResult Function( int? statusCode)?  tmdb,TResult Function()?  notFound,TResult Function()?  permission,TResult Function( String code)?  auth,TResult Function( AiFailureReason reason)?  ai,TResult Function( Object error,  StackTrace stackTrace)?  unexpected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network();case TmdbFailure() when tmdb != null:
return tmdb(_that.statusCode);case NotFoundFailure() when notFound != null:
return notFound();case PermissionFailure() when permission != null:
return permission();case AuthFailure() when auth != null:
return auth(_that.code);case AiFailure() when ai != null:
return ai(_that.reason);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.error,_that.stackTrace);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  network,required TResult Function( int? statusCode)  tmdb,required TResult Function()  notFound,required TResult Function()  permission,required TResult Function( String code)  auth,required TResult Function( AiFailureReason reason)  ai,required TResult Function( Object error,  StackTrace stackTrace)  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure():
return network();case TmdbFailure():
return tmdb(_that.statusCode);case NotFoundFailure():
return notFound();case PermissionFailure():
return permission();case AuthFailure():
return auth(_that.code);case AiFailure():
return ai(_that.reason);case UnexpectedFailure():
return unexpected(_that.error,_that.stackTrace);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  network,TResult? Function( int? statusCode)?  tmdb,TResult? Function()?  notFound,TResult? Function()?  permission,TResult? Function( String code)?  auth,TResult? Function( AiFailureReason reason)?  ai,TResult? Function( Object error,  StackTrace stackTrace)?  unexpected,}) {final _that = this;
switch (_that) {
case NetworkFailure() when network != null:
return network();case TmdbFailure() when tmdb != null:
return tmdb(_that.statusCode);case NotFoundFailure() when notFound != null:
return notFound();case PermissionFailure() when permission != null:
return permission();case AuthFailure() when auth != null:
return auth(_that.code);case AiFailure() when ai != null:
return ai(_that.reason);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class NetworkFailure implements Failure {
  const NetworkFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.network()';
}


}




/// @nodoc


class TmdbFailure implements Failure {
  const TmdbFailure(this.statusCode);
  

 final  int? statusCode;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TmdbFailureCopyWith<TmdbFailure> get copyWith => _$TmdbFailureCopyWithImpl<TmdbFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TmdbFailure&&(identical(other.statusCode, statusCode) || other.statusCode == statusCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,statusCode);
}

@override
String toString() {
    return 'Failure.tmdb(statusCode: $statusCode)';
}


}

/// @nodoc
abstract mixin class $TmdbFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $TmdbFailureCopyWith(TmdbFailure value, $Res Function(TmdbFailure) _then) = _$TmdbFailureCopyWithImpl;
@useResult
$Res call({
 int? statusCode
});




}
/// @nodoc
class _$TmdbFailureCopyWithImpl<$Res>
    implements $TmdbFailureCopyWith<$Res> {
  _$TmdbFailureCopyWithImpl(this._self, this._then);

  final TmdbFailure _self;
  final $Res Function(TmdbFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? statusCode = freezed,}) {
  return _then(TmdbFailure(
freezed == statusCode ? _self.statusCode : statusCode // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class NotFoundFailure implements Failure {
  const NotFoundFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotFoundFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.notFound()';
}


}




/// @nodoc


class PermissionFailure implements Failure {
  const PermissionFailure();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PermissionFailure);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'Failure.permission()';
}


}




/// @nodoc


class AuthFailure implements Failure {
  const AuthFailure(this.code);
  

 final  String code;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthFailureCopyWith<AuthFailure> get copyWith => _$AuthFailureCopyWithImpl<AuthFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthFailure&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code);
}

@override
String toString() {
    return 'Failure.auth(code: $code)';
}


}

/// @nodoc
abstract mixin class $AuthFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $AuthFailureCopyWith(AuthFailure value, $Res Function(AuthFailure) _then) = _$AuthFailureCopyWithImpl;
@useResult
$Res call({
 String code
});




}
/// @nodoc
class _$AuthFailureCopyWithImpl<$Res>
    implements $AuthFailureCopyWith<$Res> {
  _$AuthFailureCopyWithImpl(this._self, this._then);

  final AuthFailure _self;
  final $Res Function(AuthFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,}) {
  return _then(AuthFailure(
null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class AiFailure implements Failure {
  const AiFailure(this.reason);
  

 final  AiFailureReason reason;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiFailureCopyWith<AiFailure> get copyWith => _$AiFailureCopyWithImpl<AiFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AiFailure&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'Failure.ai(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $AiFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $AiFailureCopyWith(AiFailure value, $Res Function(AiFailure) _then) = _$AiFailureCopyWithImpl;
@useResult
$Res call({
 AiFailureReason reason
});




}
/// @nodoc
class _$AiFailureCopyWithImpl<$Res>
    implements $AiFailureCopyWith<$Res> {
  _$AiFailureCopyWithImpl(this._self, this._then);

  final AiFailure _self;
  final $Res Function(AiFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(AiFailure(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as AiFailureReason,
  ));
}


}

/// @nodoc


class UnexpectedFailure implements Failure {
  const UnexpectedFailure(this.error, this.stackTrace);
  

 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedFailureCopyWith<UnexpectedFailure> get copyWith => _$UnexpectedFailureCopyWithImpl<UnexpectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnexpectedFailure&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'Failure.unexpected(error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class $UnexpectedFailureCopyWith<$Res> implements $FailureCopyWith<$Res> {
  factory $UnexpectedFailureCopyWith(UnexpectedFailure value, $Res Function(UnexpectedFailure) _then) = _$UnexpectedFailureCopyWithImpl;
@useResult
$Res call({
 Object error, StackTrace stackTrace
});




}
/// @nodoc
class _$UnexpectedFailureCopyWithImpl<$Res>
    implements $UnexpectedFailureCopyWith<$Res> {
  _$UnexpectedFailureCopyWithImpl(this._self, this._then);

  final UnexpectedFailure _self;
  final $Res Function(UnexpectedFailure) _then;

/// Create a copy of Failure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,Object? stackTrace = null,}) {
  return _then(UnexpectedFailure(
null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

// dart format on
