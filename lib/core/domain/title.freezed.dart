// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'title.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TitleSummary {

 String get title; String? get posterPath; int? get year; int? get runtimeMinutes; List<int> get genreIds; String? get fsk; double get voteAverage; String? get imdbId;/// Zeitpunkt des TMDB-Abrufs; Grundlage der 6-Monats-Regel.
 DateTime? get tmdbFetchedAt;
/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<TitleSummary> get copyWith => _$TitleSummaryCopyWithImpl<TitleSummary>(this as TitleSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleSummary&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.posterPath, _this.posterPath) || other.posterPath == _this.posterPath)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.runtimeMinutes, _this.runtimeMinutes) || other.runtimeMinutes == _this.runtimeMinutes)&&const DeepCollectionEquality().equals(other.genreIds, _this.genreIds)&&(identical(other.fsk, _this.fsk) || other.fsk == _this.fsk)&&(identical(other.voteAverage, _this.voteAverage) || other.voteAverage == _this.voteAverage)&&(identical(other.imdbId, _this.imdbId) || other.imdbId == _this.imdbId)&&(identical(other.tmdbFetchedAt, _this.tmdbFetchedAt) || other.tmdbFetchedAt == _this.tmdbFetchedAt));
}


@override
int get hashCode {
  final _this = this as TitleSummary;
  return Object.hash(runtimeType,_this.title,_this.posterPath,_this.year,_this.runtimeMinutes,const DeepCollectionEquality().hash(_this.genreIds),_this.fsk,_this.voteAverage,_this.imdbId,_this.tmdbFetchedAt);
}

@override
String toString() {
  final _this = this as TitleSummary;
  return 'TitleSummary(title: ${_this.title}, posterPath: ${_this.posterPath}, year: ${_this.year}, runtimeMinutes: ${_this.runtimeMinutes}, genreIds: ${_this.genreIds}, fsk: ${_this.fsk}, voteAverage: ${_this.voteAverage}, imdbId: ${_this.imdbId}, tmdbFetchedAt: ${_this.tmdbFetchedAt})';
}


}

/// @nodoc
abstract mixin class $TitleSummaryCopyWith<$Res>  {
  factory $TitleSummaryCopyWith(TitleSummary value, $Res Function(TitleSummary) _then) = _$TitleSummaryCopyWithImpl;
@useResult
$Res call({
 String title, String? posterPath, int? year, int? runtimeMinutes, List<int> genreIds, String? fsk, double voteAverage, String? imdbId, DateTime? tmdbFetchedAt
});




}
/// @nodoc
class _$TitleSummaryCopyWithImpl<$Res>
    implements $TitleSummaryCopyWith<$Res> {
  _$TitleSummaryCopyWithImpl(this._self, this._then);

  final TitleSummary _self;
  final $Res Function(TitleSummary) _then;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? posterPath = freezed,Object? year = freezed,Object? runtimeMinutes = freezed,Object? genreIds = null,Object? fsk = freezed,Object? voteAverage = null,Object? imdbId = freezed,Object? tmdbFetchedAt = freezed,}) {
  return _then(TitleSummary(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,posterPath: freezed == posterPath ? _self.posterPath : posterPath // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,runtimeMinutes: freezed == runtimeMinutes ? _self.runtimeMinutes : runtimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,genreIds: null == genreIds ? _self.genreIds : genreIds // ignore: cast_nullable_to_non_nullable
as List<int>,fsk: freezed == fsk ? _self.fsk : fsk // ignore: cast_nullable_to_non_nullable
as String?,voteAverage: null == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double,imdbId: freezed == imdbId ? _self.imdbId : imdbId // ignore: cast_nullable_to_non_nullable
as String?,tmdbFetchedAt: freezed == tmdbFetchedAt ? _self.tmdbFetchedAt : tmdbFetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TitleSummary].
extension TitleSummaryPatterns on TitleSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleSummary value)  $default,){
final _that = this;
switch (_that) {
case _TitleSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TitleSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? posterPath,  int? year,  int? runtimeMinutes,  List<int> genreIds,  String? fsk,  double voteAverage,  String? imdbId,  DateTime? tmdbFetchedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleSummary() when $default != null:
return $default(_that.title,_that.posterPath,_that.year,_that.runtimeMinutes,_that.genreIds,_that.fsk,_that.voteAverage,_that.imdbId,_that.tmdbFetchedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? posterPath,  int? year,  int? runtimeMinutes,  List<int> genreIds,  String? fsk,  double voteAverage,  String? imdbId,  DateTime? tmdbFetchedAt)  $default,) {final _that = this;
switch (_that) {
case _TitleSummary():
return $default(_that.title,_that.posterPath,_that.year,_that.runtimeMinutes,_that.genreIds,_that.fsk,_that.voteAverage,_that.imdbId,_that.tmdbFetchedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? posterPath,  int? year,  int? runtimeMinutes,  List<int> genreIds,  String? fsk,  double voteAverage,  String? imdbId,  DateTime? tmdbFetchedAt)?  $default,) {final _that = this;
switch (_that) {
case _TitleSummary() when $default != null:
return $default(_that.title,_that.posterPath,_that.year,_that.runtimeMinutes,_that.genreIds,_that.fsk,_that.voteAverage,_that.imdbId,_that.tmdbFetchedAt);case _:
  return null;

}
}

}

/// @nodoc


class _TitleSummary implements TitleSummary {
  const _TitleSummary({required this.title, this.posterPath, this.year, this.runtimeMinutes,  List<int> genreIds = const <int>[], this.fsk, this.voteAverage = 0, this.imdbId, this.tmdbFetchedAt}): _genreIds = genreIds;
  

@override final  String title;
@override final  String? posterPath;
@override final  int? year;
@override final  int? runtimeMinutes;
 final  List<int> _genreIds;
@override@JsonKey() List<int> get genreIds {
  if (_genreIds is EqualUnmodifiableListView) return _genreIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genreIds);
}

@override final  String? fsk;
@override@JsonKey() final  double voteAverage;
@override final  String? imdbId;
/// Zeitpunkt des TMDB-Abrufs; Grundlage der 6-Monats-Regel.
@override final  DateTime? tmdbFetchedAt;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleSummaryCopyWith<_TitleSummary> get copyWith => __$TitleSummaryCopyWithImpl<_TitleSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleSummary&&(identical(other.title, title) || other.title == title)&&(identical(other.posterPath, posterPath) || other.posterPath == posterPath)&&(identical(other.year, year) || other.year == year)&&(identical(other.runtimeMinutes, runtimeMinutes) || other.runtimeMinutes == runtimeMinutes)&&const DeepCollectionEquality().equals(other.genreIds, _genreIds)&&(identical(other.fsk, fsk) || other.fsk == fsk)&&(identical(other.voteAverage, voteAverage) || other.voteAverage == voteAverage)&&(identical(other.imdbId, imdbId) || other.imdbId == imdbId)&&(identical(other.tmdbFetchedAt, tmdbFetchedAt) || other.tmdbFetchedAt == tmdbFetchedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,posterPath,year,runtimeMinutes,const DeepCollectionEquality().hash(_genreIds),fsk,voteAverage,imdbId,tmdbFetchedAt);
}

@override
String toString() {
    return 'TitleSummary(title: $title, posterPath: $posterPath, year: $year, runtimeMinutes: $runtimeMinutes, genreIds: $genreIds, fsk: $fsk, voteAverage: $voteAverage, imdbId: $imdbId, tmdbFetchedAt: $tmdbFetchedAt)';
}


}

/// @nodoc
abstract mixin class _$TitleSummaryCopyWith<$Res> implements $TitleSummaryCopyWith<$Res> {
  factory _$TitleSummaryCopyWith(_TitleSummary value, $Res Function(_TitleSummary) _then) = __$TitleSummaryCopyWithImpl;
@override @useResult
$Res call({
 String title, String? posterPath, int? year, int? runtimeMinutes, List<int> genreIds, String? fsk, double voteAverage, String? imdbId, DateTime? tmdbFetchedAt
});




}
/// @nodoc
class __$TitleSummaryCopyWithImpl<$Res>
    implements _$TitleSummaryCopyWith<$Res> {
  __$TitleSummaryCopyWithImpl(this._self, this._then);

  final _TitleSummary _self;
  final $Res Function(_TitleSummary) _then;

/// Create a copy of TitleSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? posterPath = freezed,Object? year = freezed,Object? runtimeMinutes = freezed,Object? genreIds = null,Object? fsk = freezed,Object? voteAverage = null,Object? imdbId = freezed,Object? tmdbFetchedAt = freezed,}) {
  return _then(_TitleSummary(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,posterPath: freezed == posterPath ? _self.posterPath : posterPath // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,runtimeMinutes: freezed == runtimeMinutes ? _self.runtimeMinutes : runtimeMinutes // ignore: cast_nullable_to_non_nullable
as int?,genreIds: null == genreIds ? _self._genreIds : genreIds // ignore: cast_nullable_to_non_nullable
as List<int>,fsk: freezed == fsk ? _self.fsk : fsk // ignore: cast_nullable_to_non_nullable
as String?,voteAverage: null == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double,imdbId: freezed == imdbId ? _self.imdbId : imdbId // ignore: cast_nullable_to_non_nullable
as String?,tmdbFetchedAt: freezed == tmdbFetchedAt ? _self.tmdbFetchedAt : tmdbFetchedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$TitleDetails {

 MediaRef get ref; TitleSummary get summary; String get overview; String? get backdropPath;/// Szenenbilder (Querformat) für die Galerie, in Anzeigereihenfolge.
 List<String> get galleryPaths; int? get numberOfSeasons;/// Frühester deutscher Kinostart (TMDB `release_dates`, Typ 2 oder 3),
/// auch in der Vergangenheit; die Detailseite zeigt ihn nur, solange er
/// bevorsteht.
 DateTime? get germanTheatricalRelease; List<CastMember> get cast; PersonCredit? get director; List<String> get youtubeTrailerKeys; WatchProviders get providers; List<RecommendedTitle> get recommendations;
/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TitleDetailsCopyWith<TitleDetails> get copyWith => _$TitleDetailsCopyWithImpl<TitleDetails>(this as TitleDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TitleDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TitleDetails&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.overview, _this.overview) || other.overview == _this.overview)&&(identical(other.backdropPath, _this.backdropPath) || other.backdropPath == _this.backdropPath)&&const DeepCollectionEquality().equals(other.galleryPaths, _this.galleryPaths)&&(identical(other.numberOfSeasons, _this.numberOfSeasons) || other.numberOfSeasons == _this.numberOfSeasons)&&(identical(other.germanTheatricalRelease, _this.germanTheatricalRelease) || other.germanTheatricalRelease == _this.germanTheatricalRelease)&&const DeepCollectionEquality().equals(other.cast, _this.cast)&&(identical(other.director, _this.director) || other.director == _this.director)&&const DeepCollectionEquality().equals(other.youtubeTrailerKeys, _this.youtubeTrailerKeys)&&(identical(other.providers, _this.providers) || other.providers == _this.providers)&&const DeepCollectionEquality().equals(other.recommendations, _this.recommendations));
}


@override
int get hashCode {
  final _this = this as TitleDetails;
  return Object.hash(runtimeType,_this.ref,_this.summary,_this.overview,_this.backdropPath,const DeepCollectionEquality().hash(_this.galleryPaths),_this.numberOfSeasons,_this.germanTheatricalRelease,const DeepCollectionEquality().hash(_this.cast),_this.director,const DeepCollectionEquality().hash(_this.youtubeTrailerKeys),_this.providers,const DeepCollectionEquality().hash(_this.recommendations));
}

@override
String toString() {
  final _this = this as TitleDetails;
  return 'TitleDetails(ref: ${_this.ref}, summary: ${_this.summary}, overview: ${_this.overview}, backdropPath: ${_this.backdropPath}, galleryPaths: ${_this.galleryPaths}, numberOfSeasons: ${_this.numberOfSeasons}, germanTheatricalRelease: ${_this.germanTheatricalRelease}, cast: ${_this.cast}, director: ${_this.director}, youtubeTrailerKeys: ${_this.youtubeTrailerKeys}, providers: ${_this.providers}, recommendations: ${_this.recommendations})';
}


}

/// @nodoc
abstract mixin class $TitleDetailsCopyWith<$Res>  {
  factory $TitleDetailsCopyWith(TitleDetails value, $Res Function(TitleDetails) _then) = _$TitleDetailsCopyWithImpl;
@useResult
$Res call({
 MediaRef ref, TitleSummary summary, String overview, String? backdropPath, List<String> galleryPaths, int? numberOfSeasons, DateTime? germanTheatricalRelease, List<CastMember> cast, PersonCredit? director, List<String> youtubeTrailerKeys, WatchProviders providers, List<RecommendedTitle> recommendations
});


$MediaRefCopyWith<$Res> get ref;$TitleSummaryCopyWith<$Res> get summary;$PersonCreditCopyWith<$Res>? get director;$WatchProvidersCopyWith<$Res> get providers;

}
/// @nodoc
class _$TitleDetailsCopyWithImpl<$Res>
    implements $TitleDetailsCopyWith<$Res> {
  _$TitleDetailsCopyWithImpl(this._self, this._then);

  final TitleDetails _self;
  final $Res Function(TitleDetails) _then;

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? summary = null,Object? overview = null,Object? backdropPath = freezed,Object? galleryPaths = null,Object? numberOfSeasons = freezed,Object? germanTheatricalRelease = freezed,Object? cast = null,Object? director = freezed,Object? youtubeTrailerKeys = null,Object? providers = null,Object? recommendations = null,}) {
  return _then(TitleDetails(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,overview: null == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String,backdropPath: freezed == backdropPath ? _self.backdropPath : backdropPath // ignore: cast_nullable_to_non_nullable
as String?,galleryPaths: null == galleryPaths ? _self.galleryPaths : galleryPaths // ignore: cast_nullable_to_non_nullable
as List<String>,numberOfSeasons: freezed == numberOfSeasons ? _self.numberOfSeasons : numberOfSeasons // ignore: cast_nullable_to_non_nullable
as int?,germanTheatricalRelease: freezed == germanTheatricalRelease ? _self.germanTheatricalRelease : germanTheatricalRelease // ignore: cast_nullable_to_non_nullable
as DateTime?,cast: null == cast ? _self.cast : cast // ignore: cast_nullable_to_non_nullable
as List<CastMember>,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as PersonCredit?,youtubeTrailerKeys: null == youtubeTrailerKeys ? _self.youtubeTrailerKeys : youtubeTrailerKeys // ignore: cast_nullable_to_non_nullable
as List<String>,providers: null == providers ? _self.providers : providers // ignore: cast_nullable_to_non_nullable
as WatchProviders,recommendations: null == recommendations ? _self.recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<RecommendedTitle>,
  ));
}
/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonCreditCopyWith<$Res>? get director {
    if (_self.director == null) {
    return null;
  }

  return $PersonCreditCopyWith<$Res>(_self.director!, (value) {
    return _then(_self.copyWith(director: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchProvidersCopyWith<$Res> get providers {
  
  return $WatchProvidersCopyWith<$Res>(_self.providers, (value) {
    return _then(_self.copyWith(providers: value));
  });
}
}


/// Adds pattern-matching-related methods to [TitleDetails].
extension TitleDetailsPatterns on TitleDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TitleDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TitleDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TitleDetails value)  $default,){
final _that = this;
switch (_that) {
case _TitleDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TitleDetails value)?  $default,){
final _that = this;
switch (_that) {
case _TitleDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MediaRef ref,  TitleSummary summary,  String overview,  String? backdropPath,  List<String> galleryPaths,  int? numberOfSeasons,  DateTime? germanTheatricalRelease,  List<CastMember> cast,  PersonCredit? director,  List<String> youtubeTrailerKeys,  WatchProviders providers,  List<RecommendedTitle> recommendations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TitleDetails() when $default != null:
return $default(_that.ref,_that.summary,_that.overview,_that.backdropPath,_that.galleryPaths,_that.numberOfSeasons,_that.germanTheatricalRelease,_that.cast,_that.director,_that.youtubeTrailerKeys,_that.providers,_that.recommendations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MediaRef ref,  TitleSummary summary,  String overview,  String? backdropPath,  List<String> galleryPaths,  int? numberOfSeasons,  DateTime? germanTheatricalRelease,  List<CastMember> cast,  PersonCredit? director,  List<String> youtubeTrailerKeys,  WatchProviders providers,  List<RecommendedTitle> recommendations)  $default,) {final _that = this;
switch (_that) {
case _TitleDetails():
return $default(_that.ref,_that.summary,_that.overview,_that.backdropPath,_that.galleryPaths,_that.numberOfSeasons,_that.germanTheatricalRelease,_that.cast,_that.director,_that.youtubeTrailerKeys,_that.providers,_that.recommendations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MediaRef ref,  TitleSummary summary,  String overview,  String? backdropPath,  List<String> galleryPaths,  int? numberOfSeasons,  DateTime? germanTheatricalRelease,  List<CastMember> cast,  PersonCredit? director,  List<String> youtubeTrailerKeys,  WatchProviders providers,  List<RecommendedTitle> recommendations)?  $default,) {final _that = this;
switch (_that) {
case _TitleDetails() when $default != null:
return $default(_that.ref,_that.summary,_that.overview,_that.backdropPath,_that.galleryPaths,_that.numberOfSeasons,_that.germanTheatricalRelease,_that.cast,_that.director,_that.youtubeTrailerKeys,_that.providers,_that.recommendations);case _:
  return null;

}
}

}

/// @nodoc


class _TitleDetails implements TitleDetails {
  const _TitleDetails({required this.ref, required this.summary, this.overview = '', this.backdropPath,  List<String> galleryPaths = const <String>[], this.numberOfSeasons, this.germanTheatricalRelease,  List<CastMember> cast = const <CastMember>[], this.director,  List<String> youtubeTrailerKeys = const <String>[], this.providers = const WatchProviders(),  List<RecommendedTitle> recommendations = const <RecommendedTitle>[]}): _galleryPaths = galleryPaths,_cast = cast,_youtubeTrailerKeys = youtubeTrailerKeys,_recommendations = recommendations;
  

@override final  MediaRef ref;
@override final  TitleSummary summary;
@override@JsonKey() final  String overview;
@override final  String? backdropPath;
/// Szenenbilder (Querformat) für die Galerie, in Anzeigereihenfolge.
 final  List<String> _galleryPaths;
/// Szenenbilder (Querformat) für die Galerie, in Anzeigereihenfolge.
@override@JsonKey() List<String> get galleryPaths {
  if (_galleryPaths is EqualUnmodifiableListView) return _galleryPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_galleryPaths);
}

@override final  int? numberOfSeasons;
/// Frühester deutscher Kinostart (TMDB `release_dates`, Typ 2 oder 3),
/// auch in der Vergangenheit; die Detailseite zeigt ihn nur, solange er
/// bevorsteht.
@override final  DateTime? germanTheatricalRelease;
 final  List<CastMember> _cast;
@override@JsonKey() List<CastMember> get cast {
  if (_cast is EqualUnmodifiableListView) return _cast;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cast);
}

@override final  PersonCredit? director;
 final  List<String> _youtubeTrailerKeys;
@override@JsonKey() List<String> get youtubeTrailerKeys {
  if (_youtubeTrailerKeys is EqualUnmodifiableListView) return _youtubeTrailerKeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_youtubeTrailerKeys);
}

@override@JsonKey() final  WatchProviders providers;
 final  List<RecommendedTitle> _recommendations;
@override@JsonKey() List<RecommendedTitle> get recommendations {
  if (_recommendations is EqualUnmodifiableListView) return _recommendations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recommendations);
}


/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TitleDetailsCopyWith<_TitleDetails> get copyWith => __$TitleDetailsCopyWithImpl<_TitleDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TitleDetails&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.backdropPath, backdropPath) || other.backdropPath == backdropPath)&&const DeepCollectionEquality().equals(other.galleryPaths, _galleryPaths)&&(identical(other.numberOfSeasons, numberOfSeasons) || other.numberOfSeasons == numberOfSeasons)&&(identical(other.germanTheatricalRelease, germanTheatricalRelease) || other.germanTheatricalRelease == germanTheatricalRelease)&&const DeepCollectionEquality().equals(other.cast, _cast)&&(identical(other.director, director) || other.director == director)&&const DeepCollectionEquality().equals(other.youtubeTrailerKeys, _youtubeTrailerKeys)&&(identical(other.providers, providers) || other.providers == providers)&&const DeepCollectionEquality().equals(other.recommendations, _recommendations));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,summary,overview,backdropPath,const DeepCollectionEquality().hash(_galleryPaths),numberOfSeasons,germanTheatricalRelease,const DeepCollectionEquality().hash(_cast),director,const DeepCollectionEquality().hash(_youtubeTrailerKeys),providers,const DeepCollectionEquality().hash(_recommendations));
}

@override
String toString() {
    return 'TitleDetails(ref: $ref, summary: $summary, overview: $overview, backdropPath: $backdropPath, galleryPaths: $galleryPaths, numberOfSeasons: $numberOfSeasons, germanTheatricalRelease: $germanTheatricalRelease, cast: $cast, director: $director, youtubeTrailerKeys: $youtubeTrailerKeys, providers: $providers, recommendations: $recommendations)';
}


}

/// @nodoc
abstract mixin class _$TitleDetailsCopyWith<$Res> implements $TitleDetailsCopyWith<$Res> {
  factory _$TitleDetailsCopyWith(_TitleDetails value, $Res Function(_TitleDetails) _then) = __$TitleDetailsCopyWithImpl;
@override @useResult
$Res call({
 MediaRef ref, TitleSummary summary, String overview, String? backdropPath, List<String> galleryPaths, int? numberOfSeasons, DateTime? germanTheatricalRelease, List<CastMember> cast, PersonCredit? director, List<String> youtubeTrailerKeys, WatchProviders providers, List<RecommendedTitle> recommendations
});


@override $MediaRefCopyWith<$Res> get ref;@override $TitleSummaryCopyWith<$Res> get summary;@override $PersonCreditCopyWith<$Res>? get director;@override $WatchProvidersCopyWith<$Res> get providers;

}
/// @nodoc
class __$TitleDetailsCopyWithImpl<$Res>
    implements _$TitleDetailsCopyWith<$Res> {
  __$TitleDetailsCopyWithImpl(this._self, this._then);

  final _TitleDetails _self;
  final $Res Function(_TitleDetails) _then;

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? summary = null,Object? overview = null,Object? backdropPath = freezed,Object? galleryPaths = null,Object? numberOfSeasons = freezed,Object? germanTheatricalRelease = freezed,Object? cast = null,Object? director = freezed,Object? youtubeTrailerKeys = null,Object? providers = null,Object? recommendations = null,}) {
  return _then(_TitleDetails(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,overview: null == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String,backdropPath: freezed == backdropPath ? _self.backdropPath : backdropPath // ignore: cast_nullable_to_non_nullable
as String?,galleryPaths: null == galleryPaths ? _self._galleryPaths : galleryPaths // ignore: cast_nullable_to_non_nullable
as List<String>,numberOfSeasons: freezed == numberOfSeasons ? _self.numberOfSeasons : numberOfSeasons // ignore: cast_nullable_to_non_nullable
as int?,germanTheatricalRelease: freezed == germanTheatricalRelease ? _self.germanTheatricalRelease : germanTheatricalRelease // ignore: cast_nullable_to_non_nullable
as DateTime?,cast: null == cast ? _self._cast : cast // ignore: cast_nullable_to_non_nullable
as List<CastMember>,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as PersonCredit?,youtubeTrailerKeys: null == youtubeTrailerKeys ? _self._youtubeTrailerKeys : youtubeTrailerKeys // ignore: cast_nullable_to_non_nullable
as List<String>,providers: null == providers ? _self.providers : providers // ignore: cast_nullable_to_non_nullable
as WatchProviders,recommendations: null == recommendations ? _self._recommendations : recommendations // ignore: cast_nullable_to_non_nullable
as List<RecommendedTitle>,
  ));
}

/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PersonCreditCopyWith<$Res>? get director {
    if (_self.director == null) {
    return null;
  }

  return $PersonCreditCopyWith<$Res>(_self.director!, (value) {
    return _then(_self.copyWith(director: value));
  });
}/// Create a copy of TitleDetails
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WatchProvidersCopyWith<$Res> get providers {
  
  return $WatchProvidersCopyWith<$Res>(_self.providers, (value) {
    return _then(_self.copyWith(providers: value));
  });
}
}

/// @nodoc
mixin _$CastMember {

 int get personId; String get name; String? get character; String? get profilePath;
/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CastMemberCopyWith<CastMember> get copyWith => _$CastMemberCopyWithImpl<CastMember>(this as CastMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CastMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CastMember&&(identical(other.personId, _this.personId) || other.personId == _this.personId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.character, _this.character) || other.character == _this.character)&&(identical(other.profilePath, _this.profilePath) || other.profilePath == _this.profilePath));
}


@override
int get hashCode {
  final _this = this as CastMember;
  return Object.hash(runtimeType,_this.personId,_this.name,_this.character,_this.profilePath);
}

@override
String toString() {
  final _this = this as CastMember;
  return 'CastMember(personId: ${_this.personId}, name: ${_this.name}, character: ${_this.character}, profilePath: ${_this.profilePath})';
}


}

/// @nodoc
abstract mixin class $CastMemberCopyWith<$Res>  {
  factory $CastMemberCopyWith(CastMember value, $Res Function(CastMember) _then) = _$CastMemberCopyWithImpl;
@useResult
$Res call({
 int personId, String name, String? character, String? profilePath
});




}
/// @nodoc
class _$CastMemberCopyWithImpl<$Res>
    implements $CastMemberCopyWith<$Res> {
  _$CastMemberCopyWithImpl(this._self, this._then);

  final CastMember _self;
  final $Res Function(CastMember) _then;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? personId = null,Object? name = null,Object? character = freezed,Object? profilePath = freezed,}) {
  return _then(CastMember(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as String?,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CastMember].
extension CastMemberPatterns on CastMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CastMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CastMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CastMember value)  $default,){
final _that = this;
switch (_that) {
case _CastMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CastMember value)?  $default,){
final _that = this;
switch (_that) {
case _CastMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int personId,  String name,  String? character,  String? profilePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CastMember() when $default != null:
return $default(_that.personId,_that.name,_that.character,_that.profilePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int personId,  String name,  String? character,  String? profilePath)  $default,) {final _that = this;
switch (_that) {
case _CastMember():
return $default(_that.personId,_that.name,_that.character,_that.profilePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int personId,  String name,  String? character,  String? profilePath)?  $default,) {final _that = this;
switch (_that) {
case _CastMember() when $default != null:
return $default(_that.personId,_that.name,_that.character,_that.profilePath);case _:
  return null;

}
}

}

/// @nodoc


class _CastMember implements CastMember {
  const _CastMember({required this.personId, required this.name, this.character, this.profilePath});
  

@override final  int personId;
@override final  String name;
@override final  String? character;
@override final  String? profilePath;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CastMemberCopyWith<_CastMember> get copyWith => __$CastMemberCopyWithImpl<_CastMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CastMember&&(identical(other.personId, personId) || other.personId == personId)&&(identical(other.name, name) || other.name == name)&&(identical(other.character, character) || other.character == character)&&(identical(other.profilePath, profilePath) || other.profilePath == profilePath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,personId,name,character,profilePath);
}

@override
String toString() {
    return 'CastMember(personId: $personId, name: $name, character: $character, profilePath: $profilePath)';
}


}

/// @nodoc
abstract mixin class _$CastMemberCopyWith<$Res> implements $CastMemberCopyWith<$Res> {
  factory _$CastMemberCopyWith(_CastMember value, $Res Function(_CastMember) _then) = __$CastMemberCopyWithImpl;
@override @useResult
$Res call({
 int personId, String name, String? character, String? profilePath
});




}
/// @nodoc
class __$CastMemberCopyWithImpl<$Res>
    implements _$CastMemberCopyWith<$Res> {
  __$CastMemberCopyWithImpl(this._self, this._then);

  final _CastMember _self;
  final $Res Function(_CastMember) _then;

/// Create a copy of CastMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? personId = null,Object? name = null,Object? character = freezed,Object? profilePath = freezed,}) {
  return _then(_CastMember(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,character: freezed == character ? _self.character : character // ignore: cast_nullable_to_non_nullable
as String?,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$PersonCredit {

 int get personId; String get name; String? get profilePath;
/// Create a copy of PersonCredit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonCreditCopyWith<PersonCredit> get copyWith => _$PersonCreditCopyWithImpl<PersonCredit>(this as PersonCredit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonCredit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonCredit&&(identical(other.personId, _this.personId) || other.personId == _this.personId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.profilePath, _this.profilePath) || other.profilePath == _this.profilePath));
}


@override
int get hashCode {
  final _this = this as PersonCredit;
  return Object.hash(runtimeType,_this.personId,_this.name,_this.profilePath);
}

@override
String toString() {
  final _this = this as PersonCredit;
  return 'PersonCredit(personId: ${_this.personId}, name: ${_this.name}, profilePath: ${_this.profilePath})';
}


}

/// @nodoc
abstract mixin class $PersonCreditCopyWith<$Res>  {
  factory $PersonCreditCopyWith(PersonCredit value, $Res Function(PersonCredit) _then) = _$PersonCreditCopyWithImpl;
@useResult
$Res call({
 int personId, String name, String? profilePath
});




}
/// @nodoc
class _$PersonCreditCopyWithImpl<$Res>
    implements $PersonCreditCopyWith<$Res> {
  _$PersonCreditCopyWithImpl(this._self, this._then);

  final PersonCredit _self;
  final $Res Function(PersonCredit) _then;

/// Create a copy of PersonCredit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? personId = null,Object? name = null,Object? profilePath = freezed,}) {
  return _then(PersonCredit(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonCredit].
extension PersonCreditPatterns on PersonCredit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonCredit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonCredit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonCredit value)  $default,){
final _that = this;
switch (_that) {
case _PersonCredit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonCredit value)?  $default,){
final _that = this;
switch (_that) {
case _PersonCredit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int personId,  String name,  String? profilePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonCredit() when $default != null:
return $default(_that.personId,_that.name,_that.profilePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int personId,  String name,  String? profilePath)  $default,) {final _that = this;
switch (_that) {
case _PersonCredit():
return $default(_that.personId,_that.name,_that.profilePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int personId,  String name,  String? profilePath)?  $default,) {final _that = this;
switch (_that) {
case _PersonCredit() when $default != null:
return $default(_that.personId,_that.name,_that.profilePath);case _:
  return null;

}
}

}

/// @nodoc


class _PersonCredit implements PersonCredit {
  const _PersonCredit({required this.personId, required this.name, this.profilePath});
  

@override final  int personId;
@override final  String name;
@override final  String? profilePath;

/// Create a copy of PersonCredit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonCreditCopyWith<_PersonCredit> get copyWith => __$PersonCreditCopyWithImpl<_PersonCredit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonCredit&&(identical(other.personId, personId) || other.personId == personId)&&(identical(other.name, name) || other.name == name)&&(identical(other.profilePath, profilePath) || other.profilePath == profilePath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,personId,name,profilePath);
}

@override
String toString() {
    return 'PersonCredit(personId: $personId, name: $name, profilePath: $profilePath)';
}


}

/// @nodoc
abstract mixin class _$PersonCreditCopyWith<$Res> implements $PersonCreditCopyWith<$Res> {
  factory _$PersonCreditCopyWith(_PersonCredit value, $Res Function(_PersonCredit) _then) = __$PersonCreditCopyWithImpl;
@override @useResult
$Res call({
 int personId, String name, String? profilePath
});




}
/// @nodoc
class __$PersonCreditCopyWithImpl<$Res>
    implements _$PersonCreditCopyWith<$Res> {
  __$PersonCreditCopyWithImpl(this._self, this._then);

  final _PersonCredit _self;
  final $Res Function(_PersonCredit) _then;

/// Create a copy of PersonCredit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? personId = null,Object? name = null,Object? profilePath = freezed,}) {
  return _then(_PersonCredit(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$WatchProviders {

/// TMDB-Watch-Seite; Ziel beim Tap auf einen Anbieter.
 String? get link; List<WatchProvider> get flatrate; List<WatchProvider> get rent; List<WatchProvider> get buy;
/// Create a copy of WatchProviders
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchProvidersCopyWith<WatchProviders> get copyWith => _$WatchProvidersCopyWithImpl<WatchProviders>(this as WatchProviders, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchProviders;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchProviders&&(identical(other.link, _this.link) || other.link == _this.link)&&const DeepCollectionEquality().equals(other.flatrate, _this.flatrate)&&const DeepCollectionEquality().equals(other.rent, _this.rent)&&const DeepCollectionEquality().equals(other.buy, _this.buy));
}


@override
int get hashCode {
  final _this = this as WatchProviders;
  return Object.hash(runtimeType,_this.link,const DeepCollectionEquality().hash(_this.flatrate),const DeepCollectionEquality().hash(_this.rent),const DeepCollectionEquality().hash(_this.buy));
}

@override
String toString() {
  final _this = this as WatchProviders;
  return 'WatchProviders(link: ${_this.link}, flatrate: ${_this.flatrate}, rent: ${_this.rent}, buy: ${_this.buy})';
}


}

/// @nodoc
abstract mixin class $WatchProvidersCopyWith<$Res>  {
  factory $WatchProvidersCopyWith(WatchProviders value, $Res Function(WatchProviders) _then) = _$WatchProvidersCopyWithImpl;
@useResult
$Res call({
 String? link, List<WatchProvider> flatrate, List<WatchProvider> rent, List<WatchProvider> buy
});




}
/// @nodoc
class _$WatchProvidersCopyWithImpl<$Res>
    implements $WatchProvidersCopyWith<$Res> {
  _$WatchProvidersCopyWithImpl(this._self, this._then);

  final WatchProviders _self;
  final $Res Function(WatchProviders) _then;

/// Create a copy of WatchProviders
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? link = freezed,Object? flatrate = null,Object? rent = null,Object? buy = null,}) {
  return _then(WatchProviders(
link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,flatrate: null == flatrate ? _self.flatrate : flatrate // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,rent: null == rent ? _self.rent : rent // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,buy: null == buy ? _self.buy : buy // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchProviders].
extension WatchProvidersPatterns on WatchProviders {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchProviders value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchProviders() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchProviders value)  $default,){
final _that = this;
switch (_that) {
case _WatchProviders():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchProviders value)?  $default,){
final _that = this;
switch (_that) {
case _WatchProviders() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? link,  List<WatchProvider> flatrate,  List<WatchProvider> rent,  List<WatchProvider> buy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchProviders() when $default != null:
return $default(_that.link,_that.flatrate,_that.rent,_that.buy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? link,  List<WatchProvider> flatrate,  List<WatchProvider> rent,  List<WatchProvider> buy)  $default,) {final _that = this;
switch (_that) {
case _WatchProviders():
return $default(_that.link,_that.flatrate,_that.rent,_that.buy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? link,  List<WatchProvider> flatrate,  List<WatchProvider> rent,  List<WatchProvider> buy)?  $default,) {final _that = this;
switch (_that) {
case _WatchProviders() when $default != null:
return $default(_that.link,_that.flatrate,_that.rent,_that.buy);case _:
  return null;

}
}

}

/// @nodoc


class _WatchProviders extends WatchProviders {
  const _WatchProviders({this.link,  List<WatchProvider> flatrate = const <WatchProvider>[],  List<WatchProvider> rent = const <WatchProvider>[],  List<WatchProvider> buy = const <WatchProvider>[]}): _flatrate = flatrate,_rent = rent,_buy = buy,super._();
  

/// TMDB-Watch-Seite; Ziel beim Tap auf einen Anbieter.
@override final  String? link;
 final  List<WatchProvider> _flatrate;
@override@JsonKey() List<WatchProvider> get flatrate {
  if (_flatrate is EqualUnmodifiableListView) return _flatrate;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_flatrate);
}

 final  List<WatchProvider> _rent;
@override@JsonKey() List<WatchProvider> get rent {
  if (_rent is EqualUnmodifiableListView) return _rent;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rent);
}

 final  List<WatchProvider> _buy;
@override@JsonKey() List<WatchProvider> get buy {
  if (_buy is EqualUnmodifiableListView) return _buy;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_buy);
}


/// Create a copy of WatchProviders
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchProvidersCopyWith<_WatchProviders> get copyWith => __$WatchProvidersCopyWithImpl<_WatchProviders>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchProviders&&(identical(other.link, link) || other.link == link)&&const DeepCollectionEquality().equals(other.flatrate, _flatrate)&&const DeepCollectionEquality().equals(other.rent, _rent)&&const DeepCollectionEquality().equals(other.buy, _buy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,link,const DeepCollectionEquality().hash(_flatrate),const DeepCollectionEquality().hash(_rent),const DeepCollectionEquality().hash(_buy));
}

@override
String toString() {
    return 'WatchProviders(link: $link, flatrate: $flatrate, rent: $rent, buy: $buy)';
}


}

/// @nodoc
abstract mixin class _$WatchProvidersCopyWith<$Res> implements $WatchProvidersCopyWith<$Res> {
  factory _$WatchProvidersCopyWith(_WatchProviders value, $Res Function(_WatchProviders) _then) = __$WatchProvidersCopyWithImpl;
@override @useResult
$Res call({
 String? link, List<WatchProvider> flatrate, List<WatchProvider> rent, List<WatchProvider> buy
});




}
/// @nodoc
class __$WatchProvidersCopyWithImpl<$Res>
    implements _$WatchProvidersCopyWith<$Res> {
  __$WatchProvidersCopyWithImpl(this._self, this._then);

  final _WatchProviders _self;
  final $Res Function(_WatchProviders) _then;

/// Create a copy of WatchProviders
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? link = freezed,Object? flatrate = null,Object? rent = null,Object? buy = null,}) {
  return _then(_WatchProviders(
link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,flatrate: null == flatrate ? _self._flatrate : flatrate // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,rent: null == rent ? _self._rent : rent // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,buy: null == buy ? _self._buy : buy // ignore: cast_nullable_to_non_nullable
as List<WatchProvider>,
  ));
}


}

/// @nodoc
mixin _$WatchProvider {

 int get id; String get name; String? get logoPath;
/// Create a copy of WatchProvider
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WatchProviderCopyWith<WatchProvider> get copyWith => _$WatchProviderCopyWithImpl<WatchProvider>(this as WatchProvider, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WatchProvider;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WatchProvider&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.logoPath, _this.logoPath) || other.logoPath == _this.logoPath));
}


@override
int get hashCode {
  final _this = this as WatchProvider;
  return Object.hash(runtimeType,_this.id,_this.name,_this.logoPath);
}

@override
String toString() {
  final _this = this as WatchProvider;
  return 'WatchProvider(id: ${_this.id}, name: ${_this.name}, logoPath: ${_this.logoPath})';
}


}

/// @nodoc
abstract mixin class $WatchProviderCopyWith<$Res>  {
  factory $WatchProviderCopyWith(WatchProvider value, $Res Function(WatchProvider) _then) = _$WatchProviderCopyWithImpl;
@useResult
$Res call({
 int id, String name, String? logoPath
});




}
/// @nodoc
class _$WatchProviderCopyWithImpl<$Res>
    implements $WatchProviderCopyWith<$Res> {
  _$WatchProviderCopyWithImpl(this._self, this._then);

  final WatchProvider _self;
  final $Res Function(WatchProvider) _then;

/// Create a copy of WatchProvider
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? logoPath = freezed,}) {
  return _then(WatchProvider(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WatchProvider].
extension WatchProviderPatterns on WatchProvider {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WatchProvider value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WatchProvider() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WatchProvider value)  $default,){
final _that = this;
switch (_that) {
case _WatchProvider():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WatchProvider value)?  $default,){
final _that = this;
switch (_that) {
case _WatchProvider() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String? logoPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WatchProvider() when $default != null:
return $default(_that.id,_that.name,_that.logoPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String? logoPath)  $default,) {final _that = this;
switch (_that) {
case _WatchProvider():
return $default(_that.id,_that.name,_that.logoPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String? logoPath)?  $default,) {final _that = this;
switch (_that) {
case _WatchProvider() when $default != null:
return $default(_that.id,_that.name,_that.logoPath);case _:
  return null;

}
}

}

/// @nodoc


class _WatchProvider implements WatchProvider {
  const _WatchProvider({required this.id, required this.name, this.logoPath});
  

@override final  int id;
@override final  String name;
@override final  String? logoPath;

/// Create a copy of WatchProvider
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WatchProviderCopyWith<_WatchProvider> get copyWith => __$WatchProviderCopyWithImpl<_WatchProvider>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WatchProvider&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.logoPath, logoPath) || other.logoPath == logoPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,logoPath);
}

@override
String toString() {
    return 'WatchProvider(id: $id, name: $name, logoPath: $logoPath)';
}


}

/// @nodoc
abstract mixin class _$WatchProviderCopyWith<$Res> implements $WatchProviderCopyWith<$Res> {
  factory _$WatchProviderCopyWith(_WatchProvider value, $Res Function(_WatchProvider) _then) = __$WatchProviderCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String? logoPath
});




}
/// @nodoc
class __$WatchProviderCopyWithImpl<$Res>
    implements _$WatchProviderCopyWith<$Res> {
  __$WatchProviderCopyWithImpl(this._self, this._then);

  final _WatchProvider _self;
  final $Res Function(_WatchProvider) _then;

/// Create a copy of WatchProvider
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? logoPath = freezed,}) {
  return _then(_WatchProvider(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,logoPath: freezed == logoPath ? _self.logoPath : logoPath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$RecommendedTitle {

 MediaRef get ref; TitleSummary get summary;
/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecommendedTitleCopyWith<RecommendedTitle> get copyWith => _$RecommendedTitleCopyWithImpl<RecommendedTitle>(this as RecommendedTitle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecommendedTitle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecommendedTitle&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}


@override
int get hashCode {
  final _this = this as RecommendedTitle;
  return Object.hash(runtimeType,_this.ref,_this.summary);
}

@override
String toString() {
  final _this = this as RecommendedTitle;
  return 'RecommendedTitle(ref: ${_this.ref}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $RecommendedTitleCopyWith<$Res>  {
  factory $RecommendedTitleCopyWith(RecommendedTitle value, $Res Function(RecommendedTitle) _then) = _$RecommendedTitleCopyWithImpl;
@useResult
$Res call({
 MediaRef ref, TitleSummary summary
});


$MediaRefCopyWith<$Res> get ref;$TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$RecommendedTitleCopyWithImpl<$Res>
    implements $RecommendedTitleCopyWith<$Res> {
  _$RecommendedTitleCopyWithImpl(this._self, this._then);

  final RecommendedTitle _self;
  final $Res Function(RecommendedTitle) _then;

/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? summary = null,}) {
  return _then(RecommendedTitle(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,
  ));
}
/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TitleSummaryCopyWith<$Res> get summary {
  
  return $TitleSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecommendedTitle].
extension RecommendedTitlePatterns on RecommendedTitle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecommendedTitle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecommendedTitle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecommendedTitle value)  $default,){
final _that = this;
switch (_that) {
case _RecommendedTitle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecommendedTitle value)?  $default,){
final _that = this;
switch (_that) {
case _RecommendedTitle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MediaRef ref,  TitleSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecommendedTitle() when $default != null:
return $default(_that.ref,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MediaRef ref,  TitleSummary summary)  $default,) {final _that = this;
switch (_that) {
case _RecommendedTitle():
return $default(_that.ref,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MediaRef ref,  TitleSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _RecommendedTitle() when $default != null:
return $default(_that.ref,_that.summary);case _:
  return null;

}
}

}

/// @nodoc


class _RecommendedTitle implements RecommendedTitle {
  const _RecommendedTitle({required this.ref, required this.summary});
  

@override final  MediaRef ref;
@override final  TitleSummary summary;

/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecommendedTitleCopyWith<_RecommendedTitle> get copyWith => __$RecommendedTitleCopyWithImpl<_RecommendedTitle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecommendedTitle&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,summary);
}

@override
String toString() {
    return 'RecommendedTitle(ref: $ref, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$RecommendedTitleCopyWith<$Res> implements $RecommendedTitleCopyWith<$Res> {
  factory _$RecommendedTitleCopyWith(_RecommendedTitle value, $Res Function(_RecommendedTitle) _then) = __$RecommendedTitleCopyWithImpl;
@override @useResult
$Res call({
 MediaRef ref, TitleSummary summary
});


@override $MediaRefCopyWith<$Res> get ref;@override $TitleSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$RecommendedTitleCopyWithImpl<$Res>
    implements _$RecommendedTitleCopyWith<$Res> {
  __$RecommendedTitleCopyWithImpl(this._self, this._then);

  final _RecommendedTitle _self;
  final $Res Function(_RecommendedTitle) _then;

/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? summary = null,}) {
  return _then(_RecommendedTitle(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as TitleSummary,
  ));
}

/// Create a copy of RecommendedTitle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}/// Create a copy of RecommendedTitle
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
