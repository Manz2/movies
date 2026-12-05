// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'title_actions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TitleCommandError {

 Failure get failure; int get id;
/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleCommandErrorCopyWith<TitleCommandError> get copyWith => _$TitleCommandErrorCopyWithImpl<TitleCommandError>(this as TitleCommandError, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleCommandError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleCommandError&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as TitleCommandError;
  return Object.hash(runtimeType,_this.failure,_this.id);
}

@override
String toString() {
  final _this = this as TitleCommandError;
  return 'TitleCommandError(failure: ${_this.failure}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $TitleCommandErrorCopyWith<$Res>  {
  factory $TitleCommandErrorCopyWith(TitleCommandError value, $Res Function(TitleCommandError) _then) = _$TitleCommandErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure, int id
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$TitleCommandErrorCopyWithImpl<$Res>
    implements $TitleCommandErrorCopyWith<$Res> {
  _$TitleCommandErrorCopyWithImpl(this._self, this._then);

  final TitleCommandError _self;
  final $Res Function(TitleCommandError) _then;

/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failure = null,Object? id = null,}) {
  return _then(TitleCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [TitleCommandError].
extension TitleCommandErrorPatterns on TitleCommandError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleCommandError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleCommandError() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleCommandError value)  $default,){
final _that = this;
switch (_that) {
case _TitleCommandError():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleCommandError value)?  $default,){
final _that = this;
switch (_that) {
case _TitleCommandError() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Failure failure,  int id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleCommandError() when $default != null:
return $default(_that.failure,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Failure failure,  int id)  $default,) {final _that = this;
switch (_that) {
case _TitleCommandError():
return $default(_that.failure,_that.id);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Failure failure,  int id)?  $default,) {final _that = this;
switch (_that) {
case _TitleCommandError() when $default != null:
return $default(_that.failure,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _TitleCommandError implements TitleCommandError {
  const _TitleCommandError({required this.failure, required this.id});
  

@override final  Failure failure;
@override final  int id;

/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleCommandErrorCopyWith<_TitleCommandError> get copyWith => __$TitleCommandErrorCopyWithImpl<_TitleCommandError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleCommandError&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,id);
}

@override
String toString() {
    return 'TitleCommandError(failure: $failure, id: $id)';
}


}

/// @nodoc
abstract mixin class _$TitleCommandErrorCopyWith<$Res> implements $TitleCommandErrorCopyWith<$Res> {
  factory _$TitleCommandErrorCopyWith(_TitleCommandError value, $Res Function(_TitleCommandError) _then) = __$TitleCommandErrorCopyWithImpl;
@override @useResult
$Res call({
 Failure failure, int id
});


@override $FailureCopyWith<$Res> get failure;

}
/// @nodoc
class __$TitleCommandErrorCopyWithImpl<$Res>
    implements _$TitleCommandErrorCopyWith<$Res> {
  __$TitleCommandErrorCopyWithImpl(this._self, this._then);

  final _TitleCommandError _self;
  final $Res Function(_TitleCommandError) _then;

/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? id = null,}) {
  return _then(_TitleCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of TitleCommandError
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc
mixin _$TitleActionFeedback {

 TitleActionFeedbackKind get kind; int get id;
/// Create a copy of TitleActionFeedback
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleActionFeedbackCopyWith<TitleActionFeedback> get copyWith => _$TitleActionFeedbackCopyWithImpl<TitleActionFeedback>(this as TitleActionFeedback, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleActionFeedback;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleActionFeedback&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as TitleActionFeedback;
  return Object.hash(runtimeType,_this.kind,_this.id);
}

@override
String toString() {
  final _this = this as TitleActionFeedback;
  return 'TitleActionFeedback(kind: ${_this.kind}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $TitleActionFeedbackCopyWith<$Res>  {
  factory $TitleActionFeedbackCopyWith(TitleActionFeedback value, $Res Function(TitleActionFeedback) _then) = _$TitleActionFeedbackCopyWithImpl;
@useResult
$Res call({
 TitleActionFeedbackKind kind, int id
});




}
/// @nodoc
class _$TitleActionFeedbackCopyWithImpl<$Res>
    implements $TitleActionFeedbackCopyWith<$Res> {
  _$TitleActionFeedbackCopyWithImpl(this._self, this._then);

  final TitleActionFeedback _self;
  final $Res Function(TitleActionFeedback) _then;

/// Create a copy of TitleActionFeedback
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? id = null,}) {
  return _then(TitleActionFeedback(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TitleActionFeedbackKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TitleActionFeedback].
extension TitleActionFeedbackPatterns on TitleActionFeedback {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleActionFeedback value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleActionFeedback() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleActionFeedback value)  $default,){
final _that = this;
switch (_that) {
case _TitleActionFeedback():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleActionFeedback value)?  $default,){
final _that = this;
switch (_that) {
case _TitleActionFeedback() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TitleActionFeedbackKind kind,  int id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleActionFeedback() when $default != null:
return $default(_that.kind,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TitleActionFeedbackKind kind,  int id)  $default,) {final _that = this;
switch (_that) {
case _TitleActionFeedback():
return $default(_that.kind,_that.id);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TitleActionFeedbackKind kind,  int id)?  $default,) {final _that = this;
switch (_that) {
case _TitleActionFeedback() when $default != null:
return $default(_that.kind,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _TitleActionFeedback implements TitleActionFeedback {
  const _TitleActionFeedback({required this.kind, required this.id});
  

@override final  TitleActionFeedbackKind kind;
@override final  int id;

/// Create a copy of TitleActionFeedback
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleActionFeedbackCopyWith<_TitleActionFeedback> get copyWith => __$TitleActionFeedbackCopyWithImpl<_TitleActionFeedback>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleActionFeedback&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,id);
}

@override
String toString() {
    return 'TitleActionFeedback(kind: $kind, id: $id)';
}


}

/// @nodoc
abstract mixin class _$TitleActionFeedbackCopyWith<$Res> implements $TitleActionFeedbackCopyWith<$Res> {
  factory _$TitleActionFeedbackCopyWith(_TitleActionFeedback value, $Res Function(_TitleActionFeedback) _then) = __$TitleActionFeedbackCopyWithImpl;
@override @useResult
$Res call({
 TitleActionFeedbackKind kind, int id
});




}
/// @nodoc
class __$TitleActionFeedbackCopyWithImpl<$Res>
    implements _$TitleActionFeedbackCopyWith<$Res> {
  __$TitleActionFeedbackCopyWithImpl(this._self, this._then);

  final _TitleActionFeedback _self;
  final $Res Function(_TitleActionFeedback) _then;

/// Create a copy of TitleActionFeedback
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? id = null,}) {
  return _then(_TitleActionFeedback(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as TitleActionFeedbackKind,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$TitleActionsState {

 TitleCommandError? get lastError; TitleActionFeedback? get lastFeedback; bool get isTogglingAlert; bool get isCreatingWatchlist; Map<MediaRef, double> get pendingRatings;
/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleActionsStateCopyWith<TitleActionsState> get copyWith => _$TitleActionsStateCopyWithImpl<TitleActionsState>(this as TitleActionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleActionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleActionsState&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.lastFeedback, _this.lastFeedback) || other.lastFeedback == _this.lastFeedback)&&(identical(other.isTogglingAlert, _this.isTogglingAlert) || other.isTogglingAlert == _this.isTogglingAlert)&&(identical(other.isCreatingWatchlist, _this.isCreatingWatchlist) || other.isCreatingWatchlist == _this.isCreatingWatchlist)&&const DeepCollectionEquality().equals(other.pendingRatings, _this.pendingRatings));
}


@override
int get hashCode {
  final _this = this as TitleActionsState;
  return Object.hash(runtimeType,_this.lastError,_this.lastFeedback,_this.isTogglingAlert,_this.isCreatingWatchlist,const DeepCollectionEquality().hash(_this.pendingRatings));
}

@override
String toString() {
  final _this = this as TitleActionsState;
  return 'TitleActionsState(lastError: ${_this.lastError}, lastFeedback: ${_this.lastFeedback}, isTogglingAlert: ${_this.isTogglingAlert}, isCreatingWatchlist: ${_this.isCreatingWatchlist}, pendingRatings: ${_this.pendingRatings})';
}


}

/// @nodoc
abstract mixin class $TitleActionsStateCopyWith<$Res>  {
  factory $TitleActionsStateCopyWith(TitleActionsState value, $Res Function(TitleActionsState) _then) = _$TitleActionsStateCopyWithImpl;
@useResult
$Res call({
 TitleCommandError? lastError, TitleActionFeedback? lastFeedback, bool isTogglingAlert, bool isCreatingWatchlist, Map<MediaRef, double> pendingRatings
});


$TitleCommandErrorCopyWith<$Res>? get lastError;$TitleActionFeedbackCopyWith<$Res>? get lastFeedback;

}
/// @nodoc
class _$TitleActionsStateCopyWithImpl<$Res>
    implements $TitleActionsStateCopyWith<$Res> {
  _$TitleActionsStateCopyWithImpl(this._self, this._then);

  final TitleActionsState _self;
  final $Res Function(TitleActionsState) _then;

/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lastError = freezed,Object? lastFeedback = freezed,Object? isTogglingAlert = null,Object? isCreatingWatchlist = null,Object? pendingRatings = null,}) {
  return _then(TitleActionsState(
lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as TitleCommandError?,lastFeedback: freezed == lastFeedback ? _self.lastFeedback : lastFeedback // ignore: cast_nullable_to_non_nullable
as TitleActionFeedback?,isTogglingAlert: null == isTogglingAlert ? _self.isTogglingAlert : isTogglingAlert // ignore: cast_nullable_to_non_nullable
as bool,isCreatingWatchlist: null == isCreatingWatchlist ? _self.isCreatingWatchlist : isCreatingWatchlist // ignore: cast_nullable_to_non_nullable
as bool,pendingRatings: null == pendingRatings ? _self.pendingRatings : pendingRatings // ignore: cast_nullable_to_non_nullable
as Map<MediaRef, double>,
  ));
}
/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $TitleCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleActionFeedbackCopyWith<$Res>? get lastFeedback {
    if (_self.lastFeedback == null) {
    return null;
  }

  return $TitleActionFeedbackCopyWith<$Res>(_self.lastFeedback!, (value) {
    return _then(_self.copyWith(lastFeedback: value));
  });
}
}


/// Adds pattern-matching-related methods to [TitleActionsState].
extension TitleActionsStatePatterns on TitleActionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleActionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleActionsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleActionsState value)  $default,){
final _that = this;
switch (_that) {
case _TitleActionsState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleActionsState value)?  $default,){
final _that = this;
switch (_that) {
case _TitleActionsState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TitleCommandError? lastError,  TitleActionFeedback? lastFeedback,  bool isTogglingAlert,  bool isCreatingWatchlist,  Map<MediaRef, double> pendingRatings)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleActionsState() when $default != null:
return $default(_that.lastError,_that.lastFeedback,_that.isTogglingAlert,_that.isCreatingWatchlist,_that.pendingRatings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TitleCommandError? lastError,  TitleActionFeedback? lastFeedback,  bool isTogglingAlert,  bool isCreatingWatchlist,  Map<MediaRef, double> pendingRatings)  $default,) {final _that = this;
switch (_that) {
case _TitleActionsState():
return $default(_that.lastError,_that.lastFeedback,_that.isTogglingAlert,_that.isCreatingWatchlist,_that.pendingRatings);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TitleCommandError? lastError,  TitleActionFeedback? lastFeedback,  bool isTogglingAlert,  bool isCreatingWatchlist,  Map<MediaRef, double> pendingRatings)?  $default,) {final _that = this;
switch (_that) {
case _TitleActionsState() when $default != null:
return $default(_that.lastError,_that.lastFeedback,_that.isTogglingAlert,_that.isCreatingWatchlist,_that.pendingRatings);case _:
  return null;

}
}

}

/// @nodoc


class _TitleActionsState implements TitleActionsState {
  const _TitleActionsState({this.lastError, this.lastFeedback, this.isTogglingAlert = false, this.isCreatingWatchlist = false,  Map<MediaRef, double> pendingRatings = const <MediaRef, double>{}}): _pendingRatings = pendingRatings;
  

@override final  TitleCommandError? lastError;
@override final  TitleActionFeedback? lastFeedback;
@override@JsonKey() final  bool isTogglingAlert;
@override@JsonKey() final  bool isCreatingWatchlist;
 final  Map<MediaRef, double> _pendingRatings;
@override@JsonKey() Map<MediaRef, double> get pendingRatings {
  if (_pendingRatings is EqualUnmodifiableMapView) return _pendingRatings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pendingRatings);
}


/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleActionsStateCopyWith<_TitleActionsState> get copyWith => __$TitleActionsStateCopyWithImpl<_TitleActionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleActionsState&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.lastFeedback, lastFeedback) || other.lastFeedback == lastFeedback)&&(identical(other.isTogglingAlert, isTogglingAlert) || other.isTogglingAlert == isTogglingAlert)&&(identical(other.isCreatingWatchlist, isCreatingWatchlist) || other.isCreatingWatchlist == isCreatingWatchlist)&&const DeepCollectionEquality().equals(other.pendingRatings, _pendingRatings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,lastError,lastFeedback,isTogglingAlert,isCreatingWatchlist,const DeepCollectionEquality().hash(_pendingRatings));
}

@override
String toString() {
    return 'TitleActionsState(lastError: $lastError, lastFeedback: $lastFeedback, isTogglingAlert: $isTogglingAlert, isCreatingWatchlist: $isCreatingWatchlist, pendingRatings: $pendingRatings)';
}


}

/// @nodoc
abstract mixin class _$TitleActionsStateCopyWith<$Res> implements $TitleActionsStateCopyWith<$Res> {
  factory _$TitleActionsStateCopyWith(_TitleActionsState value, $Res Function(_TitleActionsState) _then) = __$TitleActionsStateCopyWithImpl;
@override @useResult
$Res call({
 TitleCommandError? lastError, TitleActionFeedback? lastFeedback, bool isTogglingAlert, bool isCreatingWatchlist, Map<MediaRef, double> pendingRatings
});


@override $TitleCommandErrorCopyWith<$Res>? get lastError;@override $TitleActionFeedbackCopyWith<$Res>? get lastFeedback;

}
/// @nodoc
class __$TitleActionsStateCopyWithImpl<$Res>
    implements _$TitleActionsStateCopyWith<$Res> {
  __$TitleActionsStateCopyWithImpl(this._self, this._then);

  final _TitleActionsState _self;
  final $Res Function(_TitleActionsState) _then;

/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lastError = freezed,Object? lastFeedback = freezed,Object? isTogglingAlert = null,Object? isCreatingWatchlist = null,Object? pendingRatings = null,}) {
  return _then(_TitleActionsState(
lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as TitleCommandError?,lastFeedback: freezed == lastFeedback ? _self.lastFeedback : lastFeedback // ignore: cast_nullable_to_non_nullable
as TitleActionFeedback?,isTogglingAlert: null == isTogglingAlert ? _self.isTogglingAlert : isTogglingAlert // ignore: cast_nullable_to_non_nullable
as bool,isCreatingWatchlist: null == isCreatingWatchlist ? _self.isCreatingWatchlist : isCreatingWatchlist // ignore: cast_nullable_to_non_nullable
as bool,pendingRatings: null == pendingRatings ? _self._pendingRatings : pendingRatings // ignore: cast_nullable_to_non_nullable
as Map<MediaRef, double>,
  ));
}

/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $TitleCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}/// Create a copy of TitleActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleActionFeedbackCopyWith<$Res>? get lastFeedback {
    if (_self.lastFeedback == null) {
    return null;
  }

  return $TitleActionFeedbackCopyWith<$Res>(_self.lastFeedback!, (value) {
    return _then(_self.copyWith(lastFeedback: value));
  });
}
}

// dart format on
