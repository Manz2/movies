// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryFilter {

 String get searchQuery; MediaType? get mediaType; Set<String> get fskRatings; int? get minRuntimeMinutes; int? get maxRuntimeMinutes; double get minPrivateRating; Set<int> get genreIds; Set<ReleasePeriod> get releasePeriods; SortOption? get sortBy; bool? get ascending;
/// Create a copy of LibraryFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryFilterCopyWith<LibraryFilter> get copyWith => _$LibraryFilterCopyWithImpl<LibraryFilter>(this as LibraryFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryFilter&&(identical(other.searchQuery, _this.searchQuery) || other.searchQuery == _this.searchQuery)&&(identical(other.mediaType, _this.mediaType) || other.mediaType == _this.mediaType)&&const DeepCollectionEquality().equals(other.fskRatings, _this.fskRatings)&&(identical(other.minRuntimeMinutes, _this.minRuntimeMinutes) || other.minRuntimeMinutes == _this.minRuntimeMinutes)&&(identical(other.maxRuntimeMinutes, _this.maxRuntimeMinutes) || other.maxRuntimeMinutes == _this.maxRuntimeMinutes)&&(identical(other.minPrivateRating, _this.minPrivateRating) || other.minPrivateRating == _this.minPrivateRating)&&const DeepCollectionEquality().equals(other.genreIds, _this.genreIds)&&const DeepCollectionEquality().equals(other.releasePeriods, _this.releasePeriods)&&(identical(other.sortBy, _this.sortBy) || other.sortBy == _this.sortBy)&&(identical(other.ascending, _this.ascending) || other.ascending == _this.ascending));
}


@override
int get hashCode {
  final _this = this as LibraryFilter;
  return Object.hash(runtimeType,_this.searchQuery,_this.mediaType,const DeepCollectionEquality().hash(_this.fskRatings),_this.minRuntimeMinutes,_this.maxRuntimeMinutes,_this.minPrivateRating,const DeepCollectionEquality().hash(_this.genreIds),const DeepCollectionEquality().hash(_this.releasePeriods),_this.sortBy,_this.ascending);
}

@override
String toString() {
  final _this = this as LibraryFilter;
  return 'LibraryFilter(searchQuery: ${_this.searchQuery}, mediaType: ${_this.mediaType}, fskRatings: ${_this.fskRatings}, minRuntimeMinutes: ${_this.minRuntimeMinutes}, maxRuntimeMinutes: ${_this.maxRuntimeMinutes}, minPrivateRating: ${_this.minPrivateRating}, genreIds: ${_this.genreIds}, releasePeriods: ${_this.releasePeriods}, sortBy: ${_this.sortBy}, ascending: ${_this.ascending})';
}


}

/// @nodoc
abstract mixin class $LibraryFilterCopyWith<$Res>  {
  factory $LibraryFilterCopyWith(LibraryFilter value, $Res Function(LibraryFilter) _then) = _$LibraryFilterCopyWithImpl;
@useResult
$Res call({
 String searchQuery, MediaType? mediaType, Set<String> fskRatings, int? minRuntimeMinutes, int? maxRuntimeMinutes, double minPrivateRating, Set<int> genreIds, Set<ReleasePeriod> releasePeriods, SortOption? sortBy, bool? ascending
});




}
/// @nodoc
class _$LibraryFilterCopyWithImpl<$Res>
    implements $LibraryFilterCopyWith<$Res> {
  _$LibraryFilterCopyWithImpl(this._self, this._then);

  final LibraryFilter _self;
  final $Res Function(LibraryFilter) _then;

/// Create a copy of LibraryFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? searchQuery = null,Object? mediaType = freezed,Object? fskRatings = null,Object? minRuntimeMinutes = freezed,Object? maxRuntimeMinutes = freezed,Object? minPrivateRating = null,Object? genreIds = null,Object? releasePeriods = null,Object? sortBy = freezed,Object? ascending = freezed,}) {
  return _then(LibraryFilter(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,mediaType: freezed == mediaType ? _self.mediaType : mediaType // ignore: cast_nullable_to_non_nullable
as MediaType?,fskRatings: null == fskRatings ? _self.fskRatings : fskRatings // ignore: cast_nullable_to_non_nullable
as Set<String>,minRuntimeMinutes: freezed == minRuntimeMinutes ? _self.minRuntimeMinutes : minRuntimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,maxRuntimeMinutes: freezed == maxRuntimeMinutes ? _self.maxRuntimeMinutes : maxRuntimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,minPrivateRating: null == minPrivateRating ? _self.minPrivateRating : minPrivateRating // ignore: cast_nullable_to_non_nullable
as double,genreIds: null == genreIds ? _self.genreIds : genreIds // ignore: cast_nullable_to_non_nullable
as Set<int>,releasePeriods: null == releasePeriods ? _self.releasePeriods : releasePeriods // ignore: cast_nullable_to_non_nullable
as Set<ReleasePeriod>,sortBy: freezed == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as SortOption?,ascending: freezed == ascending ? _self.ascending : ascending // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [LibraryFilter].
extension LibraryFilterPatterns on LibraryFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryFilter value)  $default,){
final _that = this;
switch (_that) {
case _LibraryFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryFilter value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String searchQuery,  MediaType? mediaType,  Set<String> fskRatings,  int? minRuntimeMinutes,  int? maxRuntimeMinutes,  double minPrivateRating,  Set<int> genreIds,  Set<ReleasePeriod> releasePeriods,  SortOption? sortBy,  bool? ascending)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryFilter() when $default != null:
return $default(_that.searchQuery,_that.mediaType,_that.fskRatings,_that.minRuntimeMinutes,_that.maxRuntimeMinutes,_that.minPrivateRating,_that.genreIds,_that.releasePeriods,_that.sortBy,_that.ascending);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String searchQuery,  MediaType? mediaType,  Set<String> fskRatings,  int? minRuntimeMinutes,  int? maxRuntimeMinutes,  double minPrivateRating,  Set<int> genreIds,  Set<ReleasePeriod> releasePeriods,  SortOption? sortBy,  bool? ascending)  $default,) {final _that = this;
switch (_that) {
case _LibraryFilter():
return $default(_that.searchQuery,_that.mediaType,_that.fskRatings,_that.minRuntimeMinutes,_that.maxRuntimeMinutes,_that.minPrivateRating,_that.genreIds,_that.releasePeriods,_that.sortBy,_that.ascending);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String searchQuery,  MediaType? mediaType,  Set<String> fskRatings,  int? minRuntimeMinutes,  int? maxRuntimeMinutes,  double minPrivateRating,  Set<int> genreIds,  Set<ReleasePeriod> releasePeriods,  SortOption? sortBy,  bool? ascending)?  $default,) {final _that = this;
switch (_that) {
case _LibraryFilter() when $default != null:
return $default(_that.searchQuery,_that.mediaType,_that.fskRatings,_that.minRuntimeMinutes,_that.maxRuntimeMinutes,_that.minPrivateRating,_that.genreIds,_that.releasePeriods,_that.sortBy,_that.ascending);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryFilter extends LibraryFilter {
  const _LibraryFilter({this.searchQuery = '', this.mediaType,  Set<String> fskRatings = const <String>{}, this.minRuntimeMinutes, this.maxRuntimeMinutes, this.minPrivateRating = 0,  Set<int> genreIds = const <int>{},  Set<ReleasePeriod> releasePeriods = const <ReleasePeriod>{}, this.sortBy, this.ascending}): _fskRatings = fskRatings,_genreIds = genreIds,_releasePeriods = releasePeriods,super._();
  

@override@JsonKey() final  String searchQuery;
@override final  MediaType? mediaType;
 final  Set<String> _fskRatings;
@override@JsonKey() Set<String> get fskRatings {
  if (_fskRatings is EqualUnmodifiableSetView) return _fskRatings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_fskRatings);
}

@override final  int? minRuntimeMinutes;
@override final  int? maxRuntimeMinutes;
@override@JsonKey() final  double minPrivateRating;
 final  Set<int> _genreIds;
@override@JsonKey() Set<int> get genreIds {
  if (_genreIds is EqualUnmodifiableSetView) return _genreIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_genreIds);
}

 final  Set<ReleasePeriod> _releasePeriods;
@override@JsonKey() Set<ReleasePeriod> get releasePeriods {
  if (_releasePeriods is EqualUnmodifiableSetView) return _releasePeriods;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_releasePeriods);
}

@override final  SortOption? sortBy;
@override final  bool? ascending;

/// Create a copy of LibraryFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryFilterCopyWith<_LibraryFilter> get copyWith => __$LibraryFilterCopyWithImpl<_LibraryFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryFilter&&(identical(other.searchQuery, searchQuery) || other.searchQuery == searchQuery)&&(identical(other.mediaType, mediaType) || other.mediaType == mediaType)&&const DeepCollectionEquality().equals(other.fskRatings, _fskRatings)&&(identical(other.minRuntimeMinutes, minRuntimeMinutes) || other.minRuntimeMinutes == minRuntimeMinutes)&&(identical(other.maxRuntimeMinutes, maxRuntimeMinutes) || other.maxRuntimeMinutes == maxRuntimeMinutes)&&(identical(other.minPrivateRating, minPrivateRating) || other.minPrivateRating == minPrivateRating)&&const DeepCollectionEquality().equals(other.genreIds, _genreIds)&&const DeepCollectionEquality().equals(other.releasePeriods, _releasePeriods)&&(identical(other.sortBy, sortBy) || other.sortBy == sortBy)&&(identical(other.ascending, ascending) || other.ascending == ascending));
}


@override
int get hashCode {
    return Object.hash(runtimeType,searchQuery,mediaType,const DeepCollectionEquality().hash(_fskRatings),minRuntimeMinutes,maxRuntimeMinutes,minPrivateRating,const DeepCollectionEquality().hash(_genreIds),const DeepCollectionEquality().hash(_releasePeriods),sortBy,ascending);
}

@override
String toString() {
    return 'LibraryFilter(searchQuery: $searchQuery, mediaType: $mediaType, fskRatings: $fskRatings, minRuntimeMinutes: $minRuntimeMinutes, maxRuntimeMinutes: $maxRuntimeMinutes, minPrivateRating: $minPrivateRating, genreIds: $genreIds, releasePeriods: $releasePeriods, sortBy: $sortBy, ascending: $ascending)';
}


}

/// @nodoc
abstract mixin class _$LibraryFilterCopyWith<$Res> implements $LibraryFilterCopyWith<$Res> {
  factory _$LibraryFilterCopyWith(_LibraryFilter value, $Res Function(_LibraryFilter) _then) = __$LibraryFilterCopyWithImpl;
@override @useResult
$Res call({
 String searchQuery, MediaType? mediaType, Set<String> fskRatings, int? minRuntimeMinutes, int? maxRuntimeMinutes, double minPrivateRating, Set<int> genreIds, Set<ReleasePeriod> releasePeriods, SortOption? sortBy, bool? ascending
});




}
/// @nodoc
class __$LibraryFilterCopyWithImpl<$Res>
    implements _$LibraryFilterCopyWith<$Res> {
  __$LibraryFilterCopyWithImpl(this._self, this._then);

  final _LibraryFilter _self;
  final $Res Function(_LibraryFilter) _then;

/// Create a copy of LibraryFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? searchQuery = null,Object? mediaType = freezed,Object? fskRatings = null,Object? minRuntimeMinutes = freezed,Object? maxRuntimeMinutes = freezed,Object? minPrivateRating = null,Object? genreIds = null,Object? releasePeriods = null,Object? sortBy = freezed,Object? ascending = freezed,}) {
  return _then(_LibraryFilter(
searchQuery: null == searchQuery ? _self.searchQuery : searchQuery // ignore: cast_nullable_to_non_nullable
as String,mediaType: freezed == mediaType ? _self.mediaType : mediaType // ignore: cast_nullable_to_non_nullable
as MediaType?,fskRatings: null == fskRatings ? _self._fskRatings : fskRatings // ignore: cast_nullable_to_non_nullable
as Set<String>,minRuntimeMinutes: freezed == minRuntimeMinutes ? _self.minRuntimeMinutes : minRuntimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,maxRuntimeMinutes: freezed == maxRuntimeMinutes ? _self.maxRuntimeMinutes : maxRuntimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,minPrivateRating: null == minPrivateRating ? _self.minPrivateRating : minPrivateRating // ignore: cast_nullable_to_non_nullable
as double,genreIds: null == genreIds ? _self._genreIds : genreIds // ignore: cast_nullable_to_non_nullable
as Set<int>,releasePeriods: null == releasePeriods ? _self._releasePeriods : releasePeriods // ignore: cast_nullable_to_non_nullable
as Set<ReleasePeriod>,sortBy: freezed == sortBy ? _self.sortBy : sortBy // ignore: cast_nullable_to_non_nullable
as SortOption?,ascending: freezed == ascending ? _self.ascending : ascending // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
