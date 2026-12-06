// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_search_outcome.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiSearchHit {

 DiscoverTitle get title;/// Kurzer Grund der KI, leer wenn keiner geliefert wurde.
 String get reason;
/// Create a copy of AiSearchHit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiSearchHitCopyWith<AiSearchHit> get copyWith => _$AiSearchHitCopyWithImpl<AiSearchHit>(this as AiSearchHit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiSearchHit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiSearchHit&&const DeepCollectionEquality().equals(other.title, _this.title)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as AiSearchHit;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.title),_this.reason);
}

@override
String toString() {
  final _this = this as AiSearchHit;
  return 'AiSearchHit(title: ${_this.title}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $AiSearchHitCopyWith<$Res>  {
  factory $AiSearchHitCopyWith(AiSearchHit value, $Res Function(AiSearchHit) _then) = _$AiSearchHitCopyWithImpl;
@useResult
$Res call({
 DiscoverTitle title, String reason
});




}
/// @nodoc
class _$AiSearchHitCopyWithImpl<$Res>
    implements $AiSearchHitCopyWith<$Res> {
  _$AiSearchHitCopyWithImpl(this._self, this._then);

  final AiSearchHit _self;
  final $Res Function(AiSearchHit) _then;

/// Create a copy of AiSearchHit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = freezed,Object? reason = null,}) {
  return _then(AiSearchHit(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as DiscoverTitle,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AiSearchHit].
extension AiSearchHitPatterns on AiSearchHit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiSearchHit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiSearchHit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiSearchHit value)  $default,){
final _that = this;
switch (_that) {
case _AiSearchHit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiSearchHit value)?  $default,){
final _that = this;
switch (_that) {
case _AiSearchHit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DiscoverTitle title,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiSearchHit() when $default != null:
return $default(_that.title,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DiscoverTitle title,  String reason)  $default,) {final _that = this;
switch (_that) {
case _AiSearchHit():
return $default(_that.title,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DiscoverTitle title,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _AiSearchHit() when $default != null:
return $default(_that.title,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _AiSearchHit implements AiSearchHit {
  const _AiSearchHit({required this.title, this.reason = ''});
  

@override final  DiscoverTitle title;
/// Kurzer Grund der KI, leer wenn keiner geliefert wurde.
@override@JsonKey() final  String reason;

/// Create a copy of AiSearchHit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiSearchHitCopyWith<_AiSearchHit> get copyWith => __$AiSearchHitCopyWithImpl<_AiSearchHit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiSearchHit&&const DeepCollectionEquality().equals(other.title, title)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(title),reason);
}

@override
String toString() {
    return 'AiSearchHit(title: $title, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$AiSearchHitCopyWith<$Res> implements $AiSearchHitCopyWith<$Res> {
  factory _$AiSearchHitCopyWith(_AiSearchHit value, $Res Function(_AiSearchHit) _then) = __$AiSearchHitCopyWithImpl;
@override @useResult
$Res call({
 DiscoverTitle title, String reason
});




}
/// @nodoc
class __$AiSearchHitCopyWithImpl<$Res>
    implements _$AiSearchHitCopyWith<$Res> {
  __$AiSearchHitCopyWithImpl(this._self, this._then);

  final _AiSearchHit _self;
  final $Res Function(_AiSearchHit) _then;

/// Create a copy of AiSearchHit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = freezed,Object? reason = null,}) {
  return _then(_AiSearchHit(
title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as DiscoverTitle,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AiSearchOutcome {

 List<AiInterpretation> get interpretation; List<AiSearchHit> get hits;/// Von der KI genannte Personen, von TMDB bestätigt.
 List<DiscoverPerson> get people;
/// Create a copy of AiSearchOutcome
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiSearchOutcomeCopyWith<AiSearchOutcome> get copyWith => _$AiSearchOutcomeCopyWithImpl<AiSearchOutcome>(this as AiSearchOutcome, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiSearchOutcome;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiSearchOutcome&&const DeepCollectionEquality().equals(other.interpretation, _this.interpretation)&&const DeepCollectionEquality().equals(other.hits, _this.hits)&&const DeepCollectionEquality().equals(other.people, _this.people));
}


@override
int get hashCode {
  final _this = this as AiSearchOutcome;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.interpretation),const DeepCollectionEquality().hash(_this.hits),const DeepCollectionEquality().hash(_this.people));
}

@override
String toString() {
  final _this = this as AiSearchOutcome;
  return 'AiSearchOutcome(interpretation: ${_this.interpretation}, hits: ${_this.hits}, people: ${_this.people})';
}


}

/// @nodoc
abstract mixin class $AiSearchOutcomeCopyWith<$Res>  {
  factory $AiSearchOutcomeCopyWith(AiSearchOutcome value, $Res Function(AiSearchOutcome) _then) = _$AiSearchOutcomeCopyWithImpl;
@useResult
$Res call({
 List<AiInterpretation> interpretation, List<AiSearchHit> hits, List<DiscoverPerson> people
});




}
/// @nodoc
class _$AiSearchOutcomeCopyWithImpl<$Res>
    implements $AiSearchOutcomeCopyWith<$Res> {
  _$AiSearchOutcomeCopyWithImpl(this._self, this._then);

  final AiSearchOutcome _self;
  final $Res Function(AiSearchOutcome) _then;

/// Create a copy of AiSearchOutcome
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? interpretation = null,Object? hits = null,Object? people = null,}) {
  return _then(AiSearchOutcome(
interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as List<AiInterpretation>,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as List<AiSearchHit>,people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<DiscoverPerson>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiSearchOutcome].
extension AiSearchOutcomePatterns on AiSearchOutcome {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiSearchOutcome value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiSearchOutcome() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiSearchOutcome value)  $default,){
final _that = this;
switch (_that) {
case _AiSearchOutcome():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiSearchOutcome value)?  $default,){
final _that = this;
switch (_that) {
case _AiSearchOutcome() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AiInterpretation> interpretation,  List<AiSearchHit> hits,  List<DiscoverPerson> people)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiSearchOutcome() when $default != null:
return $default(_that.interpretation,_that.hits,_that.people);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AiInterpretation> interpretation,  List<AiSearchHit> hits,  List<DiscoverPerson> people)  $default,) {final _that = this;
switch (_that) {
case _AiSearchOutcome():
return $default(_that.interpretation,_that.hits,_that.people);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AiInterpretation> interpretation,  List<AiSearchHit> hits,  List<DiscoverPerson> people)?  $default,) {final _that = this;
switch (_that) {
case _AiSearchOutcome() when $default != null:
return $default(_that.interpretation,_that.hits,_that.people);case _:
  return null;

}
}

}

/// @nodoc


class _AiSearchOutcome implements AiSearchOutcome {
  const _AiSearchOutcome({ List<AiInterpretation> interpretation = const <AiInterpretation>[],  List<AiSearchHit> hits = const <AiSearchHit>[],  List<DiscoverPerson> people = const <DiscoverPerson>[]}): _interpretation = interpretation,_hits = hits,_people = people;
  

 final  List<AiInterpretation> _interpretation;
@override@JsonKey() List<AiInterpretation> get interpretation {
  if (_interpretation is EqualUnmodifiableListView) return _interpretation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interpretation);
}

 final  List<AiSearchHit> _hits;
@override@JsonKey() List<AiSearchHit> get hits {
  if (_hits is EqualUnmodifiableListView) return _hits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hits);
}

/// Von der KI genannte Personen, von TMDB bestätigt.
 final  List<DiscoverPerson> _people;
/// Von der KI genannte Personen, von TMDB bestätigt.
@override@JsonKey() List<DiscoverPerson> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}


/// Create a copy of AiSearchOutcome
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiSearchOutcomeCopyWith<_AiSearchOutcome> get copyWith => __$AiSearchOutcomeCopyWithImpl<_AiSearchOutcome>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiSearchOutcome&&const DeepCollectionEquality().equals(other.interpretation, _interpretation)&&const DeepCollectionEquality().equals(other.hits, _hits)&&const DeepCollectionEquality().equals(other.people, _people));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_interpretation),const DeepCollectionEquality().hash(_hits),const DeepCollectionEquality().hash(_people));
}

@override
String toString() {
    return 'AiSearchOutcome(interpretation: $interpretation, hits: $hits, people: $people)';
}


}

/// @nodoc
abstract mixin class _$AiSearchOutcomeCopyWith<$Res> implements $AiSearchOutcomeCopyWith<$Res> {
  factory _$AiSearchOutcomeCopyWith(_AiSearchOutcome value, $Res Function(_AiSearchOutcome) _then) = __$AiSearchOutcomeCopyWithImpl;
@override @useResult
$Res call({
 List<AiInterpretation> interpretation, List<AiSearchHit> hits, List<DiscoverPerson> people
});




}
/// @nodoc
class __$AiSearchOutcomeCopyWithImpl<$Res>
    implements _$AiSearchOutcomeCopyWith<$Res> {
  __$AiSearchOutcomeCopyWithImpl(this._self, this._then);

  final _AiSearchOutcome _self;
  final $Res Function(_AiSearchOutcome) _then;

/// Create a copy of AiSearchOutcome
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? interpretation = null,Object? hits = null,Object? people = null,}) {
  return _then(_AiSearchOutcome(
interpretation: null == interpretation ? _self._interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as List<AiInterpretation>,hits: null == hits ? _self._hits : hits // ignore: cast_nullable_to_non_nullable
as List<AiSearchHit>,people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<DiscoverPerson>,
  ));
}


}

// dart format on
