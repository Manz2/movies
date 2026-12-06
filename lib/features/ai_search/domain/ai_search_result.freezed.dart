// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ai_search_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AiSuggestion {

 String get title; int? get year; MediaType get type; String get reason;
/// Create a copy of AiSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiSuggestionCopyWith<AiSuggestion> get copyWith => _$AiSuggestionCopyWithImpl<AiSuggestion>(this as AiSuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiSuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiSuggestion&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.reason, _this.reason) || other.reason == _this.reason));
}


@override
int get hashCode {
  final _this = this as AiSuggestion;
  return Object.hash(runtimeType,_this.title,_this.year,_this.type,_this.reason);
}

@override
String toString() {
  final _this = this as AiSuggestion;
  return 'AiSuggestion(title: ${_this.title}, year: ${_this.year}, type: ${_this.type}, reason: ${_this.reason})';
}


}

/// @nodoc
abstract mixin class $AiSuggestionCopyWith<$Res>  {
  factory $AiSuggestionCopyWith(AiSuggestion value, $Res Function(AiSuggestion) _then) = _$AiSuggestionCopyWithImpl;
@useResult
$Res call({
 String title, int? year, MediaType type, String reason
});




}
/// @nodoc
class _$AiSuggestionCopyWithImpl<$Res>
    implements $AiSuggestionCopyWith<$Res> {
  _$AiSuggestionCopyWithImpl(this._self, this._then);

  final AiSuggestion _self;
  final $Res Function(AiSuggestion) _then;

/// Create a copy of AiSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? year = freezed,Object? type = null,Object? reason = null,}) {
  return _then(AiSuggestion(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MediaType,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AiSuggestion].
extension AiSuggestionPatterns on AiSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _AiSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _AiSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  int? year,  MediaType type,  String reason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiSuggestion() when $default != null:
return $default(_that.title,_that.year,_that.type,_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  int? year,  MediaType type,  String reason)  $default,) {final _that = this;
switch (_that) {
case _AiSuggestion():
return $default(_that.title,_that.year,_that.type,_that.reason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  int? year,  MediaType type,  String reason)?  $default,) {final _that = this;
switch (_that) {
case _AiSuggestion() when $default != null:
return $default(_that.title,_that.year,_that.type,_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class _AiSuggestion implements AiSuggestion {
  const _AiSuggestion({required this.title, this.year, required this.type, this.reason = ''});
  

@override final  String title;
@override final  int? year;
@override final  MediaType type;
@override@JsonKey() final  String reason;

/// Create a copy of AiSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiSuggestionCopyWith<_AiSuggestion> get copyWith => __$AiSuggestionCopyWithImpl<_AiSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiSuggestion&&(identical(other.title, title) || other.title == title)&&(identical(other.year, year) || other.year == year)&&(identical(other.type, type) || other.type == type)&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,year,type,reason);
}

@override
String toString() {
    return 'AiSuggestion(title: $title, year: $year, type: $type, reason: $reason)';
}


}

/// @nodoc
abstract mixin class _$AiSuggestionCopyWith<$Res> implements $AiSuggestionCopyWith<$Res> {
  factory _$AiSuggestionCopyWith(_AiSuggestion value, $Res Function(_AiSuggestion) _then) = __$AiSuggestionCopyWithImpl;
@override @useResult
$Res call({
 String title, int? year, MediaType type, String reason
});




}
/// @nodoc
class __$AiSuggestionCopyWithImpl<$Res>
    implements _$AiSuggestionCopyWith<$Res> {
  __$AiSuggestionCopyWithImpl(this._self, this._then);

  final _AiSuggestion _self;
  final $Res Function(_AiSuggestion) _then;

/// Create a copy of AiSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? year = freezed,Object? type = null,Object? reason = null,}) {
  return _then(_AiSuggestion(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as MediaType,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AiInterpretation {

 AiInterpretationKind get kind; String get label;
/// Create a copy of AiInterpretation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiInterpretationCopyWith<AiInterpretation> get copyWith => _$AiInterpretationCopyWithImpl<AiInterpretation>(this as AiInterpretation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiInterpretation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiInterpretation&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as AiInterpretation;
  return Object.hash(runtimeType,_this.kind,_this.label);
}

@override
String toString() {
  final _this = this as AiInterpretation;
  return 'AiInterpretation(kind: ${_this.kind}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $AiInterpretationCopyWith<$Res>  {
  factory $AiInterpretationCopyWith(AiInterpretation value, $Res Function(AiInterpretation) _then) = _$AiInterpretationCopyWithImpl;
@useResult
$Res call({
 AiInterpretationKind kind, String label
});




}
/// @nodoc
class _$AiInterpretationCopyWithImpl<$Res>
    implements $AiInterpretationCopyWith<$Res> {
  _$AiInterpretationCopyWithImpl(this._self, this._then);

  final AiInterpretation _self;
  final $Res Function(AiInterpretation) _then;

/// Create a copy of AiInterpretation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? label = null,}) {
  return _then(AiInterpretation(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AiInterpretationKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AiInterpretation].
extension AiInterpretationPatterns on AiInterpretation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiInterpretation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiInterpretation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiInterpretation value)  $default,){
final _that = this;
switch (_that) {
case _AiInterpretation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiInterpretation value)?  $default,){
final _that = this;
switch (_that) {
case _AiInterpretation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AiInterpretationKind kind,  String label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiInterpretation() when $default != null:
return $default(_that.kind,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AiInterpretationKind kind,  String label)  $default,) {final _that = this;
switch (_that) {
case _AiInterpretation():
return $default(_that.kind,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AiInterpretationKind kind,  String label)?  $default,) {final _that = this;
switch (_that) {
case _AiInterpretation() when $default != null:
return $default(_that.kind,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _AiInterpretation implements AiInterpretation {
  const _AiInterpretation({required this.kind, required this.label});
  

@override final  AiInterpretationKind kind;
@override final  String label;

/// Create a copy of AiInterpretation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiInterpretationCopyWith<_AiInterpretation> get copyWith => __$AiInterpretationCopyWithImpl<_AiInterpretation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiInterpretation&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,label);
}

@override
String toString() {
    return 'AiInterpretation(kind: $kind, label: $label)';
}


}

/// @nodoc
abstract mixin class _$AiInterpretationCopyWith<$Res> implements $AiInterpretationCopyWith<$Res> {
  factory _$AiInterpretationCopyWith(_AiInterpretation value, $Res Function(_AiInterpretation) _then) = __$AiInterpretationCopyWithImpl;
@override @useResult
$Res call({
 AiInterpretationKind kind, String label
});




}
/// @nodoc
class __$AiInterpretationCopyWithImpl<$Res>
    implements _$AiInterpretationCopyWith<$Res> {
  __$AiInterpretationCopyWithImpl(this._self, this._then);

  final _AiInterpretation _self;
  final $Res Function(_AiInterpretation) _then;

/// Create a copy of AiInterpretation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? label = null,}) {
  return _then(_AiInterpretation(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AiInterpretationKind,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$AiSearchResult {

 List<AiInterpretation> get interpretation; List<AiSuggestion> get suggestions;
/// Create a copy of AiSearchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AiSearchResultCopyWith<AiSearchResult> get copyWith => _$AiSearchResultCopyWithImpl<AiSearchResult>(this as AiSearchResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AiSearchResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AiSearchResult&&const DeepCollectionEquality().equals(other.interpretation, _this.interpretation)&&const DeepCollectionEquality().equals(other.suggestions, _this.suggestions));
}


@override
int get hashCode {
  final _this = this as AiSearchResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.interpretation),const DeepCollectionEquality().hash(_this.suggestions));
}

@override
String toString() {
  final _this = this as AiSearchResult;
  return 'AiSearchResult(interpretation: ${_this.interpretation}, suggestions: ${_this.suggestions})';
}


}

/// @nodoc
abstract mixin class $AiSearchResultCopyWith<$Res>  {
  factory $AiSearchResultCopyWith(AiSearchResult value, $Res Function(AiSearchResult) _then) = _$AiSearchResultCopyWithImpl;
@useResult
$Res call({
 List<AiInterpretation> interpretation, List<AiSuggestion> suggestions
});




}
/// @nodoc
class _$AiSearchResultCopyWithImpl<$Res>
    implements $AiSearchResultCopyWith<$Res> {
  _$AiSearchResultCopyWithImpl(this._self, this._then);

  final AiSearchResult _self;
  final $Res Function(AiSearchResult) _then;

/// Create a copy of AiSearchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? interpretation = null,Object? suggestions = null,}) {
  return _then(AiSearchResult(
interpretation: null == interpretation ? _self.interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as List<AiInterpretation>,suggestions: null == suggestions ? _self.suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<AiSuggestion>,
  ));
}

}


/// Adds pattern-matching-related methods to [AiSearchResult].
extension AiSearchResultPatterns on AiSearchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AiSearchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AiSearchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AiSearchResult value)  $default,){
final _that = this;
switch (_that) {
case _AiSearchResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AiSearchResult value)?  $default,){
final _that = this;
switch (_that) {
case _AiSearchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AiInterpretation> interpretation,  List<AiSuggestion> suggestions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AiSearchResult() when $default != null:
return $default(_that.interpretation,_that.suggestions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AiInterpretation> interpretation,  List<AiSuggestion> suggestions)  $default,) {final _that = this;
switch (_that) {
case _AiSearchResult():
return $default(_that.interpretation,_that.suggestions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AiInterpretation> interpretation,  List<AiSuggestion> suggestions)?  $default,) {final _that = this;
switch (_that) {
case _AiSearchResult() when $default != null:
return $default(_that.interpretation,_that.suggestions);case _:
  return null;

}
}

}

/// @nodoc


class _AiSearchResult implements AiSearchResult {
  const _AiSearchResult({ List<AiInterpretation> interpretation = const <AiInterpretation>[],  List<AiSuggestion> suggestions = const <AiSuggestion>[]}): _interpretation = interpretation,_suggestions = suggestions;
  

 final  List<AiInterpretation> _interpretation;
@override@JsonKey() List<AiInterpretation> get interpretation {
  if (_interpretation is EqualUnmodifiableListView) return _interpretation;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interpretation);
}

 final  List<AiSuggestion> _suggestions;
@override@JsonKey() List<AiSuggestion> get suggestions {
  if (_suggestions is EqualUnmodifiableListView) return _suggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestions);
}


/// Create a copy of AiSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AiSearchResultCopyWith<_AiSearchResult> get copyWith => __$AiSearchResultCopyWithImpl<_AiSearchResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AiSearchResult&&const DeepCollectionEquality().equals(other.interpretation, _interpretation)&&const DeepCollectionEquality().equals(other.suggestions, _suggestions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_interpretation),const DeepCollectionEquality().hash(_suggestions));
}

@override
String toString() {
    return 'AiSearchResult(interpretation: $interpretation, suggestions: $suggestions)';
}


}

/// @nodoc
abstract mixin class _$AiSearchResultCopyWith<$Res> implements $AiSearchResultCopyWith<$Res> {
  factory _$AiSearchResultCopyWith(_AiSearchResult value, $Res Function(_AiSearchResult) _then) = __$AiSearchResultCopyWithImpl;
@override @useResult
$Res call({
 List<AiInterpretation> interpretation, List<AiSuggestion> suggestions
});




}
/// @nodoc
class __$AiSearchResultCopyWithImpl<$Res>
    implements _$AiSearchResultCopyWith<$Res> {
  __$AiSearchResultCopyWithImpl(this._self, this._then);

  final _AiSearchResult _self;
  final $Res Function(_AiSearchResult) _then;

/// Create a copy of AiSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? interpretation = null,Object? suggestions = null,}) {
  return _then(_AiSearchResult(
interpretation: null == interpretation ? _self._interpretation : interpretation // ignore: cast_nullable_to_non_nullable
as List<AiInterpretation>,suggestions: null == suggestions ? _self._suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<AiSuggestion>,
  ));
}


}

// dart format on
