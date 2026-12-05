// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_actions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingLibraryUndo {

 String get uid; LibraryEntry get entry; int get id;
/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingLibraryUndoCopyWith<PendingLibraryUndo> get copyWith => _$PendingLibraryUndoCopyWithImpl<PendingLibraryUndo>(this as PendingLibraryUndo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingLibraryUndo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingLibraryUndo&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.entry, _this.entry) || other.entry == _this.entry)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as PendingLibraryUndo;
  return Object.hash(runtimeType,_this.uid,_this.entry,_this.id);
}

@override
String toString() {
  final _this = this as PendingLibraryUndo;
  return 'PendingLibraryUndo(uid: ${_this.uid}, entry: ${_this.entry}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $PendingLibraryUndoCopyWith<$Res>  {
  factory $PendingLibraryUndoCopyWith(PendingLibraryUndo value, $Res Function(PendingLibraryUndo) _then) = _$PendingLibraryUndoCopyWithImpl;
@useResult
$Res call({
 String uid, LibraryEntry entry, int id
});


$LibraryEntryCopyWith<$Res> get entry;

}
/// @nodoc
class _$PendingLibraryUndoCopyWithImpl<$Res>
    implements $PendingLibraryUndoCopyWith<$Res> {
  _$PendingLibraryUndoCopyWithImpl(this._self, this._then);

  final PendingLibraryUndo _self;
  final $Res Function(PendingLibraryUndo) _then;

/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? entry = null,Object? id = null,}) {
  return _then(PendingLibraryUndo(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as LibraryEntry,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryEntryCopyWith<$Res> get entry {
  
  return $LibraryEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}


/// Adds pattern-matching-related methods to [PendingLibraryUndo].
extension PendingLibraryUndoPatterns on PendingLibraryUndo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingLibraryUndo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingLibraryUndo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingLibraryUndo value)  $default,){
final _that = this;
switch (_that) {
case _PendingLibraryUndo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingLibraryUndo value)?  $default,){
final _that = this;
switch (_that) {
case _PendingLibraryUndo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  LibraryEntry entry,  int id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingLibraryUndo() when $default != null:
return $default(_that.uid,_that.entry,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  LibraryEntry entry,  int id)  $default,) {final _that = this;
switch (_that) {
case _PendingLibraryUndo():
return $default(_that.uid,_that.entry,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  LibraryEntry entry,  int id)?  $default,) {final _that = this;
switch (_that) {
case _PendingLibraryUndo() when $default != null:
return $default(_that.uid,_that.entry,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _PendingLibraryUndo implements PendingLibraryUndo {
  const _PendingLibraryUndo({required this.uid, required this.entry, required this.id});
  

@override final  String uid;
@override final  LibraryEntry entry;
@override final  int id;

/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingLibraryUndoCopyWith<_PendingLibraryUndo> get copyWith => __$PendingLibraryUndoCopyWithImpl<_PendingLibraryUndo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingLibraryUndo&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.entry, entry) || other.entry == entry)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,entry,id);
}

@override
String toString() {
    return 'PendingLibraryUndo(uid: $uid, entry: $entry, id: $id)';
}


}

/// @nodoc
abstract mixin class _$PendingLibraryUndoCopyWith<$Res> implements $PendingLibraryUndoCopyWith<$Res> {
  factory _$PendingLibraryUndoCopyWith(_PendingLibraryUndo value, $Res Function(_PendingLibraryUndo) _then) = __$PendingLibraryUndoCopyWithImpl;
@override @useResult
$Res call({
 String uid, LibraryEntry entry, int id
});


@override $LibraryEntryCopyWith<$Res> get entry;

}
/// @nodoc
class __$PendingLibraryUndoCopyWithImpl<$Res>
    implements _$PendingLibraryUndoCopyWith<$Res> {
  __$PendingLibraryUndoCopyWithImpl(this._self, this._then);

  final _PendingLibraryUndo _self;
  final $Res Function(_PendingLibraryUndo) _then;

/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? entry = null,Object? id = null,}) {
  return _then(_PendingLibraryUndo(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,entry: null == entry ? _self.entry : entry // ignore: cast_nullable_to_non_nullable
as LibraryEntry,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PendingLibraryUndo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryEntryCopyWith<$Res> get entry {
  
  return $LibraryEntryCopyWith<$Res>(_self.entry, (value) {
    return _then(_self.copyWith(entry: value));
  });
}
}

/// @nodoc
mixin _$LibraryCommandError {

 Failure get failure; int get id;
/// Create a copy of LibraryCommandError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryCommandErrorCopyWith<LibraryCommandError> get copyWith => _$LibraryCommandErrorCopyWithImpl<LibraryCommandError>(this as LibraryCommandError, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryCommandError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryCommandError&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as LibraryCommandError;
  return Object.hash(runtimeType,_this.failure,_this.id);
}

@override
String toString() {
  final _this = this as LibraryCommandError;
  return 'LibraryCommandError(failure: ${_this.failure}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $LibraryCommandErrorCopyWith<$Res>  {
  factory $LibraryCommandErrorCopyWith(LibraryCommandError value, $Res Function(LibraryCommandError) _then) = _$LibraryCommandErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure, int id
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$LibraryCommandErrorCopyWithImpl<$Res>
    implements $LibraryCommandErrorCopyWith<$Res> {
  _$LibraryCommandErrorCopyWithImpl(this._self, this._then);

  final LibraryCommandError _self;
  final $Res Function(LibraryCommandError) _then;

/// Create a copy of LibraryCommandError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failure = null,Object? id = null,}) {
  return _then(LibraryCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of LibraryCommandError
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryCommandError].
extension LibraryCommandErrorPatterns on LibraryCommandError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryCommandError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryCommandError() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryCommandError value)  $default,){
final _that = this;
switch (_that) {
case _LibraryCommandError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryCommandError value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryCommandError() when $default != null:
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
case _LibraryCommandError() when $default != null:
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
case _LibraryCommandError():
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
case _LibraryCommandError() when $default != null:
return $default(_that.failure,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryCommandError implements LibraryCommandError {
  const _LibraryCommandError({required this.failure, required this.id});
  

@override final  Failure failure;
@override final  int id;

/// Create a copy of LibraryCommandError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryCommandErrorCopyWith<_LibraryCommandError> get copyWith => __$LibraryCommandErrorCopyWithImpl<_LibraryCommandError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryCommandError&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,id);
}

@override
String toString() {
    return 'LibraryCommandError(failure: $failure, id: $id)';
}


}

/// @nodoc
abstract mixin class _$LibraryCommandErrorCopyWith<$Res> implements $LibraryCommandErrorCopyWith<$Res> {
  factory _$LibraryCommandErrorCopyWith(_LibraryCommandError value, $Res Function(_LibraryCommandError) _then) = __$LibraryCommandErrorCopyWithImpl;
@override @useResult
$Res call({
 Failure failure, int id
});


@override $FailureCopyWith<$Res> get failure;

}
/// @nodoc
class __$LibraryCommandErrorCopyWithImpl<$Res>
    implements _$LibraryCommandErrorCopyWith<$Res> {
  __$LibraryCommandErrorCopyWithImpl(this._self, this._then);

  final _LibraryCommandError _self;
  final $Res Function(_LibraryCommandError) _then;

/// Create a copy of LibraryCommandError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? id = null,}) {
  return _then(_LibraryCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of LibraryCommandError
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
mixin _$LibraryActionsState {

 PendingLibraryUndo? get pendingUndo; LibraryCommandError? get lastError; Set<MediaRef> get pendingDeletionRefs;
/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryActionsStateCopyWith<LibraryActionsState> get copyWith => _$LibraryActionsStateCopyWithImpl<LibraryActionsState>(this as LibraryActionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryActionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryActionsState&&(identical(other.pendingUndo, _this.pendingUndo) || other.pendingUndo == _this.pendingUndo)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&const DeepCollectionEquality().equals(other.pendingDeletionRefs, _this.pendingDeletionRefs));
}


@override
int get hashCode {
  final _this = this as LibraryActionsState;
  return Object.hash(runtimeType,_this.pendingUndo,_this.lastError,const DeepCollectionEquality().hash(_this.pendingDeletionRefs));
}

@override
String toString() {
  final _this = this as LibraryActionsState;
  return 'LibraryActionsState(pendingUndo: ${_this.pendingUndo}, lastError: ${_this.lastError}, pendingDeletionRefs: ${_this.pendingDeletionRefs})';
}


}

/// @nodoc
abstract mixin class $LibraryActionsStateCopyWith<$Res>  {
  factory $LibraryActionsStateCopyWith(LibraryActionsState value, $Res Function(LibraryActionsState) _then) = _$LibraryActionsStateCopyWithImpl;
@useResult
$Res call({
 PendingLibraryUndo? pendingUndo, LibraryCommandError? lastError, Set<MediaRef> pendingDeletionRefs
});


$PendingLibraryUndoCopyWith<$Res>? get pendingUndo;$LibraryCommandErrorCopyWith<$Res>? get lastError;

}
/// @nodoc
class _$LibraryActionsStateCopyWithImpl<$Res>
    implements $LibraryActionsStateCopyWith<$Res> {
  _$LibraryActionsStateCopyWithImpl(this._self, this._then);

  final LibraryActionsState _self;
  final $Res Function(LibraryActionsState) _then;

/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pendingUndo = freezed,Object? lastError = freezed,Object? pendingDeletionRefs = null,}) {
  return _then(LibraryActionsState(
pendingUndo: freezed == pendingUndo ? _self.pendingUndo : pendingUndo // ignore: cast_nullable_to_non_nullable
as PendingLibraryUndo?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as LibraryCommandError?,pendingDeletionRefs: null == pendingDeletionRefs ? _self.pendingDeletionRefs : pendingDeletionRefs // ignore: cast_nullable_to_non_nullable
as Set<MediaRef>,
  ));
}
/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingLibraryUndoCopyWith<$Res>? get pendingUndo {
    if (_self.pendingUndo == null) {
    return null;
  }

  return $PendingLibraryUndoCopyWith<$Res>(_self.pendingUndo!, (value) {
    return _then(_self.copyWith(pendingUndo: value));
  });
}/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $LibraryCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryActionsState].
extension LibraryActionsStatePatterns on LibraryActionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryActionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryActionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryActionsState value)  $default,){
final _that = this;
switch (_that) {
case _LibraryActionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryActionsState value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryActionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PendingLibraryUndo? pendingUndo,  LibraryCommandError? lastError,  Set<MediaRef> pendingDeletionRefs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryActionsState() when $default != null:
return $default(_that.pendingUndo,_that.lastError,_that.pendingDeletionRefs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PendingLibraryUndo? pendingUndo,  LibraryCommandError? lastError,  Set<MediaRef> pendingDeletionRefs)  $default,) {final _that = this;
switch (_that) {
case _LibraryActionsState():
return $default(_that.pendingUndo,_that.lastError,_that.pendingDeletionRefs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PendingLibraryUndo? pendingUndo,  LibraryCommandError? lastError,  Set<MediaRef> pendingDeletionRefs)?  $default,) {final _that = this;
switch (_that) {
case _LibraryActionsState() when $default != null:
return $default(_that.pendingUndo,_that.lastError,_that.pendingDeletionRefs);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryActionsState implements LibraryActionsState {
  const _LibraryActionsState({this.pendingUndo, this.lastError,  Set<MediaRef> pendingDeletionRefs = const <MediaRef>{}}): _pendingDeletionRefs = pendingDeletionRefs;
  

@override final  PendingLibraryUndo? pendingUndo;
@override final  LibraryCommandError? lastError;
 final  Set<MediaRef> _pendingDeletionRefs;
@override@JsonKey() Set<MediaRef> get pendingDeletionRefs {
  if (_pendingDeletionRefs is EqualUnmodifiableSetView) return _pendingDeletionRefs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingDeletionRefs);
}


/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryActionsStateCopyWith<_LibraryActionsState> get copyWith => __$LibraryActionsStateCopyWithImpl<_LibraryActionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryActionsState&&(identical(other.pendingUndo, pendingUndo) || other.pendingUndo == pendingUndo)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&const DeepCollectionEquality().equals(other.pendingDeletionRefs, _pendingDeletionRefs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pendingUndo,lastError,const DeepCollectionEquality().hash(_pendingDeletionRefs));
}

@override
String toString() {
    return 'LibraryActionsState(pendingUndo: $pendingUndo, lastError: $lastError, pendingDeletionRefs: $pendingDeletionRefs)';
}


}

/// @nodoc
abstract mixin class _$LibraryActionsStateCopyWith<$Res> implements $LibraryActionsStateCopyWith<$Res> {
  factory _$LibraryActionsStateCopyWith(_LibraryActionsState value, $Res Function(_LibraryActionsState) _then) = __$LibraryActionsStateCopyWithImpl;
@override @useResult
$Res call({
 PendingLibraryUndo? pendingUndo, LibraryCommandError? lastError, Set<MediaRef> pendingDeletionRefs
});


@override $PendingLibraryUndoCopyWith<$Res>? get pendingUndo;@override $LibraryCommandErrorCopyWith<$Res>? get lastError;

}
/// @nodoc
class __$LibraryActionsStateCopyWithImpl<$Res>
    implements _$LibraryActionsStateCopyWith<$Res> {
  __$LibraryActionsStateCopyWithImpl(this._self, this._then);

  final _LibraryActionsState _self;
  final $Res Function(_LibraryActionsState) _then;

/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pendingUndo = freezed,Object? lastError = freezed,Object? pendingDeletionRefs = null,}) {
  return _then(_LibraryActionsState(
pendingUndo: freezed == pendingUndo ? _self.pendingUndo : pendingUndo // ignore: cast_nullable_to_non_nullable
as PendingLibraryUndo?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as LibraryCommandError?,pendingDeletionRefs: null == pendingDeletionRefs ? _self._pendingDeletionRefs : pendingDeletionRefs // ignore: cast_nullable_to_non_nullable
as Set<MediaRef>,
  ));
}

/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingLibraryUndoCopyWith<$Res>? get pendingUndo {
    if (_self.pendingUndo == null) {
    return null;
  }

  return $PendingLibraryUndoCopyWith<$Res>(_self.pendingUndo!, (value) {
    return _then(_self.copyWith(pendingUndo: value));
  });
}/// Create a copy of LibraryActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $LibraryCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}
}

// dart format on
