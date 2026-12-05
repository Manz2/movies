// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryEntry {

 MediaRef get ref; double get privateRating; DateTime get addedAt; DateTime get updatedAt; TitleSummary get summary;
/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryEntryCopyWith<LibraryEntry> get copyWith => _$LibraryEntryCopyWithImpl<LibraryEntry>(this as LibraryEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryEntry&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&(identical(other.privateRating, _this.privateRating) || other.privateRating == _this.privateRating)&&(identical(other.addedAt, _this.addedAt) || other.addedAt == _this.addedAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}


@override
int get hashCode {
  final _this = this as LibraryEntry;
  return Object.hash(runtimeType,_this.ref,_this.privateRating,_this.addedAt,_this.updatedAt,_this.summary);
}

@override
String toString() {
  final _this = this as LibraryEntry;
  return 'LibraryEntry(ref: ${_this.ref}, privateRating: ${_this.privateRating}, addedAt: ${_this.addedAt}, updatedAt: ${_this.updatedAt}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $LibraryEntryCopyWith<$Res>  {
  factory $LibraryEntryCopyWith(LibraryEntry value, $Res Function(LibraryEntry) _then) = _$LibraryEntryCopyWithImpl;
@useResult
$Res call({
 MediaRef ref, double privateRating, DateTime addedAt, DateTime updatedAt, TitleSummary summary
});


$MediaRefCopyWith<$Res> get ref;$TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$LibraryEntryCopyWithImpl<$Res>
    implements $LibraryEntryCopyWith<$Res> {
  _$LibraryEntryCopyWithImpl(this._self, this._then);

  final LibraryEntry _self;
  final $Res Function(LibraryEntry) _then;

/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? privateRating = null,Object? addedAt = null,Object? updatedAt = null,Object? summary = null,}) {
  return _then(LibraryEntry(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,privateRating: null == privateRating ? _self.privateRating : privateRating // ignore: cast_nullable_to_non_nullable
as double,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,
  ));
}
/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryEntry].
extension LibraryEntryPatterns on LibraryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryEntry value)  $default,){
final _that = this;
switch (_that) {
case _LibraryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MediaRef ref,  double privateRating,  DateTime addedAt,  DateTime updatedAt,  TitleSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryEntry() when $default != null:
return $default(_that.ref,_that.privateRating,_that.addedAt,_that.updatedAt,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MediaRef ref,  double privateRating,  DateTime addedAt,  DateTime updatedAt,  TitleSummary summary)  $default,) {final _that = this;
switch (_that) {
case _LibraryEntry():
return $default(_that.ref,_that.privateRating,_that.addedAt,_that.updatedAt,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MediaRef ref,  double privateRating,  DateTime addedAt,  DateTime updatedAt,  TitleSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _LibraryEntry() when $default != null:
return $default(_that.ref,_that.privateRating,_that.addedAt,_that.updatedAt,_that.summary);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryEntry implements LibraryEntry {
  const _LibraryEntry({required this.ref, required this.privateRating, required this.addedAt, required this.updatedAt, required this.summary});
  

@override final  MediaRef ref;
@override final  double privateRating;
@override final  DateTime addedAt;
@override final  DateTime updatedAt;
@override final  TitleSummary summary;

/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryEntryCopyWith<_LibraryEntry> get copyWith => __$LibraryEntryCopyWithImpl<_LibraryEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryEntry&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.privateRating, privateRating) || other.privateRating == privateRating)&&(identical(other.addedAt, addedAt) || other.addedAt == addedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,privateRating,addedAt,updatedAt,summary);
}

@override
String toString() {
    return 'LibraryEntry(ref: $ref, privateRating: $privateRating, addedAt: $addedAt, updatedAt: $updatedAt, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$LibraryEntryCopyWith<$Res> implements $LibraryEntryCopyWith<$Res> {
  factory _$LibraryEntryCopyWith(_LibraryEntry value, $Res Function(_LibraryEntry) _then) = __$LibraryEntryCopyWithImpl;
@override @useResult
$Res call({
 MediaRef ref, double privateRating, DateTime addedAt, DateTime updatedAt, TitleSummary summary
});


@override $MediaRefCopyWith<$Res> get ref;@override $TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$LibraryEntryCopyWithImpl<$Res>
    implements _$LibraryEntryCopyWith<$Res> {
  __$LibraryEntryCopyWithImpl(this._self, this._then);

  final _LibraryEntry _self;
  final $Res Function(_LibraryEntry) _then;

/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? privateRating = null,Object? addedAt = null,Object? updatedAt = null,Object? summary = null,}) {
  return _then(_LibraryEntry(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,privateRating: null == privateRating ? _self.privateRating : privateRating // ignore: cast_nullable_to_non_nullable
as double,addedAt: null == addedAt ? _self.addedAt : addedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,
  ));
}

/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of LibraryEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
