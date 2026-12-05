// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'watchlist_actions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WatchlistItemKey {

 String get watchlistId; MediaRef get ref;
/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchlistItemKeyCopyWith<WatchlistItemKey> get copyWith => _$WatchlistItemKeyCopyWithImpl<WatchlistItemKey>(this as WatchlistItemKey, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchlistItemKey;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchlistItemKey&&(identical(other.watchlistId, _this.watchlistId) || other.watchlistId == _this.watchlistId)&&(identical(other.ref, _this.ref) || other.ref == _this.ref));
}


@override
int get hashCode {
  final _this = this as WatchlistItemKey;
  return Object.hash(runtimeType,_this.watchlistId,_this.ref);
}

@override
String toString() {
  final _this = this as WatchlistItemKey;
  return 'WatchlistItemKey(watchlistId: ${_this.watchlistId}, ref: ${_this.ref})';
}


}

/// @nodoc
abstract mixin class $WatchlistItemKeyCopyWith<$Res>  {
  factory $WatchlistItemKeyCopyWith(WatchlistItemKey value, $Res Function(WatchlistItemKey) _then) = _$WatchlistItemKeyCopyWithImpl;
@useResult
$Res call({
 String watchlistId, MediaRef ref
});


$MediaRefCopyWith<$Res> get ref;

}
/// @nodoc
class _$WatchlistItemKeyCopyWithImpl<$Res>
    implements $WatchlistItemKeyCopyWith<$Res> {
  _$WatchlistItemKeyCopyWithImpl(this._self, this._then);

  final WatchlistItemKey _self;
  final $Res Function(WatchlistItemKey) _then;

/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? watchlistId = null,Object? ref = null,}) {
  return _then(WatchlistItemKey(
watchlistId: null == watchlistId ? _self.watchlistId : watchlistId // ignore: cast_nullable_to_non_nullable
as String,ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,
  ));
}
/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}
}


/// Adds pattern-matching-related methods to [WatchlistItemKey].
extension WatchlistItemKeyPatterns on WatchlistItemKey {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchlistItemKey value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchlistItemKey() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchlistItemKey value)  $default,){
final _that = this;
switch (_that) {
case _WatchlistItemKey():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchlistItemKey value)?  $default,){
final _that = this;
switch (_that) {
case _WatchlistItemKey() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String watchlistId,  MediaRef ref)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchlistItemKey() when $default != null:
return $default(_that.watchlistId,_that.ref);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String watchlistId,  MediaRef ref)  $default,) {final _that = this;
switch (_that) {
case _WatchlistItemKey():
return $default(_that.watchlistId,_that.ref);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String watchlistId,  MediaRef ref)?  $default,) {final _that = this;
switch (_that) {
case _WatchlistItemKey() when $default != null:
return $default(_that.watchlistId,_that.ref);case _:
  return null;

}
}

}

/// @nodoc


class _WatchlistItemKey implements WatchlistItemKey {
  const _WatchlistItemKey({required this.watchlistId, required this.ref});
  

@override final  String watchlistId;
@override final  MediaRef ref;

/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchlistItemKeyCopyWith<_WatchlistItemKey> get copyWith => __$WatchlistItemKeyCopyWithImpl<_WatchlistItemKey>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchlistItemKey&&(identical(other.watchlistId, watchlistId) || other.watchlistId == watchlistId)&&(identical(other.ref, ref) || other.ref == ref));
}


@override
int get hashCode {
    return Object.hash(runtimeType,watchlistId,ref);
}

@override
String toString() {
    return 'WatchlistItemKey(watchlistId: $watchlistId, ref: $ref)';
}


}

/// @nodoc
abstract mixin class _$WatchlistItemKeyCopyWith<$Res> implements $WatchlistItemKeyCopyWith<$Res> {
  factory _$WatchlistItemKeyCopyWith(_WatchlistItemKey value, $Res Function(_WatchlistItemKey) _then) = __$WatchlistItemKeyCopyWithImpl;
@override @useResult
$Res call({
 String watchlistId, MediaRef ref
});


@override $MediaRefCopyWith<$Res> get ref;

}
/// @nodoc
class __$WatchlistItemKeyCopyWithImpl<$Res>
    implements _$WatchlistItemKeyCopyWith<$Res> {
  __$WatchlistItemKeyCopyWithImpl(this._self, this._then);

  final _WatchlistItemKey _self;
  final $Res Function(_WatchlistItemKey) _then;

/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? watchlistId = null,Object? ref = null,}) {
  return _then(_WatchlistItemKey(
watchlistId: null == watchlistId ? _self.watchlistId : watchlistId // ignore: cast_nullable_to_non_nullable
as String,ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,
  ));
}

/// Create a copy of WatchlistItemKey
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}
}

/// @nodoc
mixin _$PendingWatchlistItemUndo {

 String get uid; String get watchlistId; WatchlistItem get item; int get id;
/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingWatchlistItemUndoCopyWith<PendingWatchlistItemUndo> get copyWith => _$PendingWatchlistItemUndoCopyWithImpl<PendingWatchlistItemUndo>(this as PendingWatchlistItemUndo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingWatchlistItemUndo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingWatchlistItemUndo&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.watchlistId, _this.watchlistId) || other.watchlistId == _this.watchlistId)&&(identical(other.item, _this.item) || other.item == _this.item)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as PendingWatchlistItemUndo;
  return Object.hash(runtimeType,_this.uid,_this.watchlistId,_this.item,_this.id);
}

@override
String toString() {
  final _this = this as PendingWatchlistItemUndo;
  return 'PendingWatchlistItemUndo(uid: ${_this.uid}, watchlistId: ${_this.watchlistId}, item: ${_this.item}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $PendingWatchlistItemUndoCopyWith<$Res>  {
  factory $PendingWatchlistItemUndoCopyWith(PendingWatchlistItemUndo value, $Res Function(PendingWatchlistItemUndo) _then) = _$PendingWatchlistItemUndoCopyWithImpl;
@useResult
$Res call({
 String uid, String watchlistId, WatchlistItem item, int id
});


$WatchlistItemCopyWith<$Res> get item;

}
/// @nodoc
class _$PendingWatchlistItemUndoCopyWithImpl<$Res>
    implements $PendingWatchlistItemUndoCopyWith<$Res> {
  _$PendingWatchlistItemUndoCopyWithImpl(this._self, this._then);

  final PendingWatchlistItemUndo _self;
  final $Res Function(PendingWatchlistItemUndo) _then;

/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? watchlistId = null,Object? item = null,Object? id = null,}) {
  return _then(PendingWatchlistItemUndo(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,watchlistId: null == watchlistId ? _self.watchlistId : watchlistId // ignore: cast_nullable_to_non_nullable
as String,item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as WatchlistItem,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchlistItemCopyWith<$Res> get item {
  
  return $WatchlistItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}


/// Adds pattern-matching-related methods to [PendingWatchlistItemUndo].
extension PendingWatchlistItemUndoPatterns on PendingWatchlistItemUndo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingWatchlistItemUndo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingWatchlistItemUndo value)  $default,){
final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingWatchlistItemUndo value)?  $default,){
final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String watchlistId,  WatchlistItem item,  int id)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo() when $default != null:
return $default(_that.uid,_that.watchlistId,_that.item,_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String watchlistId,  WatchlistItem item,  int id)  $default,) {final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo():
return $default(_that.uid,_that.watchlistId,_that.item,_that.id);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String watchlistId,  WatchlistItem item,  int id)?  $default,) {final _that = this;
switch (_that) {
case _PendingWatchlistItemUndo() when $default != null:
return $default(_that.uid,_that.watchlistId,_that.item,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _PendingWatchlistItemUndo implements PendingWatchlistItemUndo {
  const _PendingWatchlistItemUndo({required this.uid, required this.watchlistId, required this.item, required this.id});
  

@override final  String uid;
@override final  String watchlistId;
@override final  WatchlistItem item;
@override final  int id;

/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingWatchlistItemUndoCopyWith<_PendingWatchlistItemUndo> get copyWith => __$PendingWatchlistItemUndoCopyWithImpl<_PendingWatchlistItemUndo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingWatchlistItemUndo&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.watchlistId, watchlistId) || other.watchlistId == watchlistId)&&(identical(other.item, item) || other.item == item)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,uid,watchlistId,item,id);
}

@override
String toString() {
    return 'PendingWatchlistItemUndo(uid: $uid, watchlistId: $watchlistId, item: $item, id: $id)';
}


}

/// @nodoc
abstract mixin class _$PendingWatchlistItemUndoCopyWith<$Res> implements $PendingWatchlistItemUndoCopyWith<$Res> {
  factory _$PendingWatchlistItemUndoCopyWith(_PendingWatchlistItemUndo value, $Res Function(_PendingWatchlistItemUndo) _then) = __$PendingWatchlistItemUndoCopyWithImpl;
@override @useResult
$Res call({
 String uid, String watchlistId, WatchlistItem item, int id
});


@override $WatchlistItemCopyWith<$Res> get item;

}
/// @nodoc
class __$PendingWatchlistItemUndoCopyWithImpl<$Res>
    implements _$PendingWatchlistItemUndoCopyWith<$Res> {
  __$PendingWatchlistItemUndoCopyWithImpl(this._self, this._then);

  final _PendingWatchlistItemUndo _self;
  final $Res Function(_PendingWatchlistItemUndo) _then;

/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? watchlistId = null,Object? item = null,Object? id = null,}) {
  return _then(_PendingWatchlistItemUndo(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,watchlistId: null == watchlistId ? _self.watchlistId : watchlistId // ignore: cast_nullable_to_non_nullable
as String,item: null == item ? _self.item : item // ignore: cast_nullable_to_non_nullable
as WatchlistItem,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of PendingWatchlistItemUndo
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchlistItemCopyWith<$Res> get item {
  
  return $WatchlistItemCopyWith<$Res>(_self.item, (value) {
    return _then(_self.copyWith(item: value));
  });
}
}

/// @nodoc
mixin _$WatchlistCommandError {

 Failure get failure; int get id;
/// Create a copy of WatchlistCommandError
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchlistCommandErrorCopyWith<WatchlistCommandError> get copyWith => _$WatchlistCommandErrorCopyWithImpl<WatchlistCommandError>(this as WatchlistCommandError, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchlistCommandError;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchlistCommandError&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.id, _this.id) || other.id == _this.id));
}


@override
int get hashCode {
  final _this = this as WatchlistCommandError;
  return Object.hash(runtimeType,_this.failure,_this.id);
}

@override
String toString() {
  final _this = this as WatchlistCommandError;
  return 'WatchlistCommandError(failure: ${_this.failure}, id: ${_this.id})';
}


}

/// @nodoc
abstract mixin class $WatchlistCommandErrorCopyWith<$Res>  {
  factory $WatchlistCommandErrorCopyWith(WatchlistCommandError value, $Res Function(WatchlistCommandError) _then) = _$WatchlistCommandErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure, int id
});


$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$WatchlistCommandErrorCopyWithImpl<$Res>
    implements $WatchlistCommandErrorCopyWith<$Res> {
  _$WatchlistCommandErrorCopyWithImpl(this._self, this._then);

  final WatchlistCommandError _self;
  final $Res Function(WatchlistCommandError) _then;

/// Create a copy of WatchlistCommandError
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failure = null,Object? id = null,}) {
  return _then(WatchlistCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of WatchlistCommandError
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [WatchlistCommandError].
extension WatchlistCommandErrorPatterns on WatchlistCommandError {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchlistCommandError value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchlistCommandError() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchlistCommandError value)  $default,){
final _that = this;
switch (_that) {
case _WatchlistCommandError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchlistCommandError value)?  $default,){
final _that = this;
switch (_that) {
case _WatchlistCommandError() when $default != null:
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
case _WatchlistCommandError() when $default != null:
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
case _WatchlistCommandError():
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
case _WatchlistCommandError() when $default != null:
return $default(_that.failure,_that.id);case _:
  return null;

}
}

}

/// @nodoc


class _WatchlistCommandError implements WatchlistCommandError {
  const _WatchlistCommandError({required this.failure, required this.id});
  

@override final  Failure failure;
@override final  int id;

/// Create a copy of WatchlistCommandError
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchlistCommandErrorCopyWith<_WatchlistCommandError> get copyWith => __$WatchlistCommandErrorCopyWithImpl<_WatchlistCommandError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchlistCommandError&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure,id);
}

@override
String toString() {
    return 'WatchlistCommandError(failure: $failure, id: $id)';
}


}

/// @nodoc
abstract mixin class _$WatchlistCommandErrorCopyWith<$Res> implements $WatchlistCommandErrorCopyWith<$Res> {
  factory _$WatchlistCommandErrorCopyWith(_WatchlistCommandError value, $Res Function(_WatchlistCommandError) _then) = __$WatchlistCommandErrorCopyWithImpl;
@override @useResult
$Res call({
 Failure failure, int id
});


@override $FailureCopyWith<$Res> get failure;

}
/// @nodoc
class __$WatchlistCommandErrorCopyWithImpl<$Res>
    implements _$WatchlistCommandErrorCopyWith<$Res> {
  __$WatchlistCommandErrorCopyWithImpl(this._self, this._then);

  final _WatchlistCommandError _self;
  final $Res Function(_WatchlistCommandError) _then;

/// Create a copy of WatchlistCommandError
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failure = null,Object? id = null,}) {
  return _then(_WatchlistCommandError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of WatchlistCommandError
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
mixin _$WatchlistActionsState {

 String? get selectedWatchlistId; PendingWatchlistItemUndo? get pendingUndo; WatchlistCommandError? get lastError; Set<String> get pendingDeletedWatchlistIds; Set<WatchlistItemKey> get pendingRemovedItems;
/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchlistActionsStateCopyWith<WatchlistActionsState> get copyWith => _$WatchlistActionsStateCopyWithImpl<WatchlistActionsState>(this as WatchlistActionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchlistActionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchlistActionsState&&(identical(other.selectedWatchlistId, _this.selectedWatchlistId) || other.selectedWatchlistId == _this.selectedWatchlistId)&&(identical(other.pendingUndo, _this.pendingUndo) || other.pendingUndo == _this.pendingUndo)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&const DeepCollectionEquality().equals(other.pendingDeletedWatchlistIds, _this.pendingDeletedWatchlistIds)&&const DeepCollectionEquality().equals(other.pendingRemovedItems, _this.pendingRemovedItems));
}


@override
int get hashCode {
  final _this = this as WatchlistActionsState;
  return Object.hash(runtimeType,_this.selectedWatchlistId,_this.pendingUndo,_this.lastError,const DeepCollectionEquality().hash(_this.pendingDeletedWatchlistIds),const DeepCollectionEquality().hash(_this.pendingRemovedItems));
}

@override
String toString() {
  final _this = this as WatchlistActionsState;
  return 'WatchlistActionsState(selectedWatchlistId: ${_this.selectedWatchlistId}, pendingUndo: ${_this.pendingUndo}, lastError: ${_this.lastError}, pendingDeletedWatchlistIds: ${_this.pendingDeletedWatchlistIds}, pendingRemovedItems: ${_this.pendingRemovedItems})';
}


}

/// @nodoc
abstract mixin class $WatchlistActionsStateCopyWith<$Res>  {
  factory $WatchlistActionsStateCopyWith(WatchlistActionsState value, $Res Function(WatchlistActionsState) _then) = _$WatchlistActionsStateCopyWithImpl;
@useResult
$Res call({
 String? selectedWatchlistId, PendingWatchlistItemUndo? pendingUndo, WatchlistCommandError? lastError, Set<String> pendingDeletedWatchlistIds, Set<WatchlistItemKey> pendingRemovedItems
});


$PendingWatchlistItemUndoCopyWith<$Res>? get pendingUndo;$WatchlistCommandErrorCopyWith<$Res>? get lastError;

}
/// @nodoc
class _$WatchlistActionsStateCopyWithImpl<$Res>
    implements $WatchlistActionsStateCopyWith<$Res> {
  _$WatchlistActionsStateCopyWithImpl(this._self, this._then);

  final WatchlistActionsState _self;
  final $Res Function(WatchlistActionsState) _then;

/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? selectedWatchlistId = freezed,Object? pendingUndo = freezed,Object? lastError = freezed,Object? pendingDeletedWatchlistIds = null,Object? pendingRemovedItems = null,}) {
  return _then(WatchlistActionsState(
selectedWatchlistId: freezed == selectedWatchlistId ? _self.selectedWatchlistId : selectedWatchlistId // ignore: cast_nullable_to_non_nullable
as String?,pendingUndo: freezed == pendingUndo ? _self.pendingUndo : pendingUndo // ignore: cast_nullable_to_non_nullable
as PendingWatchlistItemUndo?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as WatchlistCommandError?,pendingDeletedWatchlistIds: null == pendingDeletedWatchlistIds ? _self.pendingDeletedWatchlistIds : pendingDeletedWatchlistIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingRemovedItems: null == pendingRemovedItems ? _self.pendingRemovedItems : pendingRemovedItems // ignore: cast_nullable_to_non_nullable
as Set<WatchlistItemKey>,
  ));
}
/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingWatchlistItemUndoCopyWith<$Res>? get pendingUndo {
    if (_self.pendingUndo == null) {
    return null;
  }

  return $PendingWatchlistItemUndoCopyWith<$Res>(_self.pendingUndo!, (value) {
    return _then(_self.copyWith(pendingUndo: value));
  });
}/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchlistCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $WatchlistCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}
}


/// Adds pattern-matching-related methods to [WatchlistActionsState].
extension WatchlistActionsStatePatterns on WatchlistActionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchlistActionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchlistActionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchlistActionsState value)  $default,){
final _that = this;
switch (_that) {
case _WatchlistActionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchlistActionsState value)?  $default,){
final _that = this;
switch (_that) {
case _WatchlistActionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? selectedWatchlistId,  PendingWatchlistItemUndo? pendingUndo,  WatchlistCommandError? lastError,  Set<String> pendingDeletedWatchlistIds,  Set<WatchlistItemKey> pendingRemovedItems)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchlistActionsState() when $default != null:
return $default(_that.selectedWatchlistId,_that.pendingUndo,_that.lastError,_that.pendingDeletedWatchlistIds,_that.pendingRemovedItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? selectedWatchlistId,  PendingWatchlistItemUndo? pendingUndo,  WatchlistCommandError? lastError,  Set<String> pendingDeletedWatchlistIds,  Set<WatchlistItemKey> pendingRemovedItems)  $default,) {final _that = this;
switch (_that) {
case _WatchlistActionsState():
return $default(_that.selectedWatchlistId,_that.pendingUndo,_that.lastError,_that.pendingDeletedWatchlistIds,_that.pendingRemovedItems);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? selectedWatchlistId,  PendingWatchlistItemUndo? pendingUndo,  WatchlistCommandError? lastError,  Set<String> pendingDeletedWatchlistIds,  Set<WatchlistItemKey> pendingRemovedItems)?  $default,) {final _that = this;
switch (_that) {
case _WatchlistActionsState() when $default != null:
return $default(_that.selectedWatchlistId,_that.pendingUndo,_that.lastError,_that.pendingDeletedWatchlistIds,_that.pendingRemovedItems);case _:
  return null;

}
}

}

/// @nodoc


class _WatchlistActionsState implements WatchlistActionsState {
  const _WatchlistActionsState({this.selectedWatchlistId, this.pendingUndo, this.lastError,  Set<String> pendingDeletedWatchlistIds = const <String>{},  Set<WatchlistItemKey> pendingRemovedItems = const <WatchlistItemKey>{}}): _pendingDeletedWatchlistIds = pendingDeletedWatchlistIds,_pendingRemovedItems = pendingRemovedItems;
  

@override final  String? selectedWatchlistId;
@override final  PendingWatchlistItemUndo? pendingUndo;
@override final  WatchlistCommandError? lastError;
 final  Set<String> _pendingDeletedWatchlistIds;
@override@JsonKey() Set<String> get pendingDeletedWatchlistIds {
  if (_pendingDeletedWatchlistIds is EqualUnmodifiableSetView) return _pendingDeletedWatchlistIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingDeletedWatchlistIds);
}

 final  Set<WatchlistItemKey> _pendingRemovedItems;
@override@JsonKey() Set<WatchlistItemKey> get pendingRemovedItems {
  if (_pendingRemovedItems is EqualUnmodifiableSetView) return _pendingRemovedItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_pendingRemovedItems);
}


/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchlistActionsStateCopyWith<_WatchlistActionsState> get copyWith => __$WatchlistActionsStateCopyWithImpl<_WatchlistActionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchlistActionsState&&(identical(other.selectedWatchlistId, selectedWatchlistId) || other.selectedWatchlistId == selectedWatchlistId)&&(identical(other.pendingUndo, pendingUndo) || other.pendingUndo == pendingUndo)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&const DeepCollectionEquality().equals(other.pendingDeletedWatchlistIds, _pendingDeletedWatchlistIds)&&const DeepCollectionEquality().equals(other.pendingRemovedItems, _pendingRemovedItems));
}


@override
int get hashCode {
    return Object.hash(runtimeType,selectedWatchlistId,pendingUndo,lastError,const DeepCollectionEquality().hash(_pendingDeletedWatchlistIds),const DeepCollectionEquality().hash(_pendingRemovedItems));
}

@override
String toString() {
    return 'WatchlistActionsState(selectedWatchlistId: $selectedWatchlistId, pendingUndo: $pendingUndo, lastError: $lastError, pendingDeletedWatchlistIds: $pendingDeletedWatchlistIds, pendingRemovedItems: $pendingRemovedItems)';
}


}

/// @nodoc
abstract mixin class _$WatchlistActionsStateCopyWith<$Res> implements $WatchlistActionsStateCopyWith<$Res> {
  factory _$WatchlistActionsStateCopyWith(_WatchlistActionsState value, $Res Function(_WatchlistActionsState) _then) = __$WatchlistActionsStateCopyWithImpl;
@override @useResult
$Res call({
 String? selectedWatchlistId, PendingWatchlistItemUndo? pendingUndo, WatchlistCommandError? lastError, Set<String> pendingDeletedWatchlistIds, Set<WatchlistItemKey> pendingRemovedItems
});


@override $PendingWatchlistItemUndoCopyWith<$Res>? get pendingUndo;@override $WatchlistCommandErrorCopyWith<$Res>? get lastError;

}
/// @nodoc
class __$WatchlistActionsStateCopyWithImpl<$Res>
    implements _$WatchlistActionsStateCopyWith<$Res> {
  __$WatchlistActionsStateCopyWithImpl(this._self, this._then);

  final _WatchlistActionsState _self;
  final $Res Function(_WatchlistActionsState) _then;

/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? selectedWatchlistId = freezed,Object? pendingUndo = freezed,Object? lastError = freezed,Object? pendingDeletedWatchlistIds = null,Object? pendingRemovedItems = null,}) {
  return _then(_WatchlistActionsState(
selectedWatchlistId: freezed == selectedWatchlistId ? _self.selectedWatchlistId : selectedWatchlistId // ignore: cast_nullable_to_non_nullable
as String?,pendingUndo: freezed == pendingUndo ? _self.pendingUndo : pendingUndo // ignore: cast_nullable_to_non_nullable
as PendingWatchlistItemUndo?,lastError: freezed == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as WatchlistCommandError?,pendingDeletedWatchlistIds: null == pendingDeletedWatchlistIds ? _self._pendingDeletedWatchlistIds : pendingDeletedWatchlistIds // ignore: cast_nullable_to_non_nullable
as Set<String>,pendingRemovedItems: null == pendingRemovedItems ? _self._pendingRemovedItems : pendingRemovedItems // ignore: cast_nullable_to_non_nullable
as Set<WatchlistItemKey>,
  ));
}

/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingWatchlistItemUndoCopyWith<$Res>? get pendingUndo {
    if (_self.pendingUndo == null) {
    return null;
  }

  return $PendingWatchlistItemUndoCopyWith<$Res>(_self.pendingUndo!, (value) {
    return _then(_self.copyWith(pendingUndo: value));
  });
}/// Create a copy of WatchlistActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchlistCommandErrorCopyWith<$Res>? get lastError {
    if (_self.lastError == null) {
    return null;
  }

  return $WatchlistCommandErrorCopyWith<$Res>(_self.lastError!, (value) {
    return _then(_self.copyWith(lastError: value));
  });
}
}

// dart format on
