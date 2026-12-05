// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_filmography.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonFilmographyItem {

 PersonFilmographyEntry get credit; bool get inLibrary;
/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonFilmographyItemCopyWith<PersonFilmographyItem> get copyWith => _$PersonFilmographyItemCopyWithImpl<PersonFilmographyItem>(this as PersonFilmographyItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonFilmographyItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonFilmographyItem&&(identical(other.credit, _this.credit) || other.credit == _this.credit)&&(identical(other.inLibrary, _this.inLibrary) || other.inLibrary == _this.inLibrary));
}


@override
int get hashCode {
  final _this = this as PersonFilmographyItem;
  return Object.hash(runtimeType,_this.credit,_this.inLibrary);
}

@override
String toString() {
  final _this = this as PersonFilmographyItem;
  return 'PersonFilmographyItem(credit: ${_this.credit}, inLibrary: ${_this.inLibrary})';
}


}

/// @nodoc
abstract mixin class $PersonFilmographyItemCopyWith<$Res>  {
  factory $PersonFilmographyItemCopyWith(PersonFilmographyItem value, $Res Function(PersonFilmographyItem) _then) = _$PersonFilmographyItemCopyWithImpl;
@useResult
$Res call({
 PersonFilmographyEntry credit, bool inLibrary
});


$PersonFilmographyEntryCopyWith<$Res> get credit;

}
/// @nodoc
class _$PersonFilmographyItemCopyWithImpl<$Res>
    implements $PersonFilmographyItemCopyWith<$Res> {
  _$PersonFilmographyItemCopyWithImpl(this._self, this._then);

  final PersonFilmographyItem _self;
  final $Res Function(PersonFilmographyItem) _then;

/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? credit = null,Object? inLibrary = null,}) {
  return _then(PersonFilmographyItem(
credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as PersonFilmographyEntry,inLibrary: null == inLibrary ? _self.inLibrary : inLibrary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonFilmographyEntryCopyWith<$Res> get credit {
  
  return $PersonFilmographyEntryCopyWith<$Res>(_self.credit, (value) {
    return _then(_self.copyWith(credit: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonFilmographyItem].
extension PersonFilmographyItemPatterns on PersonFilmographyItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonFilmographyItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonFilmographyItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonFilmographyItem value)  $default,){
final _that = this;
switch (_that) {
case _PersonFilmographyItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonFilmographyItem value)?  $default,){
final _that = this;
switch (_that) {
case _PersonFilmographyItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PersonFilmographyEntry credit,  bool inLibrary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonFilmographyItem() when $default != null:
return $default(_that.credit,_that.inLibrary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PersonFilmographyEntry credit,  bool inLibrary)  $default,) {final _that = this;
switch (_that) {
case _PersonFilmographyItem():
return $default(_that.credit,_that.inLibrary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PersonFilmographyEntry credit,  bool inLibrary)?  $default,) {final _that = this;
switch (_that) {
case _PersonFilmographyItem() when $default != null:
return $default(_that.credit,_that.inLibrary);case _:
  return null;

}
}

}

/// @nodoc


class _PersonFilmographyItem implements PersonFilmographyItem {
  const _PersonFilmographyItem({required this.credit, required this.inLibrary});
  

@override final  PersonFilmographyEntry credit;
@override final  bool inLibrary;

/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonFilmographyItemCopyWith<_PersonFilmographyItem> get copyWith => __$PersonFilmographyItemCopyWithImpl<_PersonFilmographyItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonFilmographyItem&&(identical(other.credit, credit) || other.credit == credit)&&(identical(other.inLibrary, inLibrary) || other.inLibrary == inLibrary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,credit,inLibrary);
}

@override
String toString() {
    return 'PersonFilmographyItem(credit: $credit, inLibrary: $inLibrary)';
}


}

/// @nodoc
abstract mixin class _$PersonFilmographyItemCopyWith<$Res> implements $PersonFilmographyItemCopyWith<$Res> {
  factory _$PersonFilmographyItemCopyWith(_PersonFilmographyItem value, $Res Function(_PersonFilmographyItem) _then) = __$PersonFilmographyItemCopyWithImpl;
@override @useResult
$Res call({
 PersonFilmographyEntry credit, bool inLibrary
});


@override $PersonFilmographyEntryCopyWith<$Res> get credit;

}
/// @nodoc
class __$PersonFilmographyItemCopyWithImpl<$Res>
    implements _$PersonFilmographyItemCopyWith<$Res> {
  __$PersonFilmographyItemCopyWithImpl(this._self, this._then);

  final _PersonFilmographyItem _self;
  final $Res Function(_PersonFilmographyItem) _then;

/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? credit = null,Object? inLibrary = null,}) {
  return _then(_PersonFilmographyItem(
credit: null == credit ? _self.credit : credit // ignore: cast_nullable_to_non_nullable
as PersonFilmographyEntry,inLibrary: null == inLibrary ? _self.inLibrary : inLibrary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PersonFilmographyItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonFilmographyEntryCopyWith<$Res> get credit {
  
  return $PersonFilmographyEntryCopyWith<$Res>(_self.credit, (value) {
    return _then(_self.copyWith(credit: value));
  });
}
}

// dart format on
