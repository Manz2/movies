// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discover_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscoverResult {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverResult);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DiscoverResult()';
}


}

/// @nodoc
class $DiscoverResultCopyWith<$Res>  {
$DiscoverResultCopyWith(DiscoverResult _, $Res Function(DiscoverResult) __);
}


/// Adds pattern-matching-related methods to [DiscoverResult].
extension DiscoverResultPatterns on DiscoverResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DiscoverTitle value)?  title,TResult Function( DiscoverPerson value)?  person,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DiscoverTitle() when title != null:
return title(_that);case DiscoverPerson() when person != null:
return person(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DiscoverTitle value)  title,required TResult Function( DiscoverPerson value)  person,}){
final _that = this;
switch (_that) {
case DiscoverTitle():
return title(_that);case DiscoverPerson():
return person(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DiscoverTitle value)?  title,TResult? Function( DiscoverPerson value)?  person,}){
final _that = this;
switch (_that) {
case DiscoverTitle() when title != null:
return title(_that);case DiscoverPerson() when person != null:
return person(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( MediaRef ref,  TitleSummary summary)?  title,TResult Function( int personId,  String name,  String? profilePath,  String? knownForDepartment)?  person,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DiscoverTitle() when title != null:
return title(_that.ref,_that.summary);case DiscoverPerson() when person != null:
return person(_that.personId,_that.name,_that.profilePath,_that.knownForDepartment);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( MediaRef ref,  TitleSummary summary)  title,required TResult Function( int personId,  String name,  String? profilePath,  String? knownForDepartment)  person,}) {final _that = this;
switch (_that) {
case DiscoverTitle():
return title(_that.ref,_that.summary);case DiscoverPerson():
return person(_that.personId,_that.name,_that.profilePath,_that.knownForDepartment);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( MediaRef ref,  TitleSummary summary)?  title,TResult? Function( int personId,  String name,  String? profilePath,  String? knownForDepartment)?  person,}) {final _that = this;
switch (_that) {
case DiscoverTitle() when title != null:
return title(_that.ref,_that.summary);case DiscoverPerson() when person != null:
return person(_that.personId,_that.name,_that.profilePath,_that.knownForDepartment);case _:
  return null;

}
}

}

/// @nodoc


class DiscoverTitle implements DiscoverResult {
  const DiscoverTitle({required this.ref, required this.summary});
  

 final  MediaRef ref;
 final  TitleSummary summary;

/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverTitleCopyWith<DiscoverTitle> get copyWith => _$DiscoverTitleCopyWithImpl<DiscoverTitle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverTitle&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,summary);
}

@override
String toString() {
    return 'DiscoverResult.title(ref: $ref, summary: $summary)';
}


}

/// @nodoc
abstract mixin class $DiscoverTitleCopyWith<$Res> implements $DiscoverResultCopyWith<$Res> {
  factory $DiscoverTitleCopyWith(DiscoverTitle value, $Res Function(DiscoverTitle) _then) = _$DiscoverTitleCopyWithImpl;
@useResult
$Res call({
 MediaRef ref, TitleSummary summary
});


$MediaRefCopyWith<$Res> get ref;$TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$DiscoverTitleCopyWithImpl<$Res>
    implements $DiscoverTitleCopyWith<$Res> {
  _$DiscoverTitleCopyWithImpl(this._self, this._then);

  final DiscoverTitle _self;
  final $Res Function(DiscoverTitle) _then;

/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? summary = null,}) {
  return _then(DiscoverTitle(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,
  ));
}

/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

/// @nodoc


class DiscoverPerson implements DiscoverResult {
  const DiscoverPerson({required this.personId, required this.name, this.profilePath, this.knownForDepartment});
  

 final  int personId;
 final  String name;
 final  String? profilePath;
 final  String? knownForDepartment;

/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoverPersonCopyWith<DiscoverPerson> get copyWith => _$DiscoverPersonCopyWithImpl<DiscoverPerson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoverPerson&&(identical(other.personId, personId) || other.personId == personId)&&(identical(other.name, name) || other.name == name)&&(identical(other.profilePath, profilePath) || other.profilePath == profilePath)&&(identical(other.knownForDepartment, knownForDepartment) || other.knownForDepartment == knownForDepartment));
}


@override
int get hashCode {
    return Object.hash(runtimeType,personId,name,profilePath,knownForDepartment);
}

@override
String toString() {
    return 'DiscoverResult.person(personId: $personId, name: $name, profilePath: $profilePath, knownForDepartment: $knownForDepartment)';
}


}

/// @nodoc
abstract mixin class $DiscoverPersonCopyWith<$Res> implements $DiscoverResultCopyWith<$Res> {
  factory $DiscoverPersonCopyWith(DiscoverPerson value, $Res Function(DiscoverPerson) _then) = _$DiscoverPersonCopyWithImpl;
@useResult
$Res call({
 int personId, String name, String? profilePath, String? knownForDepartment
});




}
/// @nodoc
class _$DiscoverPersonCopyWithImpl<$Res>
    implements $DiscoverPersonCopyWith<$Res> {
  _$DiscoverPersonCopyWithImpl(this._self, this._then);

  final DiscoverPerson _self;
  final $Res Function(DiscoverPerson) _then;

/// Create a copy of DiscoverResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? personId = null,Object? name = null,Object? profilePath = freezed,Object? knownForDepartment = freezed,}) {
  return _then(DiscoverPerson(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,knownForDepartment: freezed == knownForDepartment ? _self.knownForDepartment : knownForDepartment // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
