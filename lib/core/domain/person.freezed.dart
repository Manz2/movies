// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PersonDetails {

 int get personId; String get name; String? get profilePath;/// IMDb-ID der Person (`nm…`) für die Oscar-Daten.
 String? get imdbId;/// Porträts in der Reihenfolge von TMDB, höchstens 30.
 List<String> get photoPaths;/// Hintergrundbilder der bekanntesten Titel aus der Filmografie, ohne
/// zusätzlichen Request, nach Beliebtheit sortiert.
 List<String> get backdropPaths; String get biography; DateTime? get birthday; DateTime? get deathday; String? get knownForDepartment; List<PersonFilmographyEntry> get filmography;
/// Create a copy of PersonDetails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonDetailsCopyWith<PersonDetails> get copyWith => _$PersonDetailsCopyWithImpl<PersonDetails>(this as PersonDetails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonDetails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonDetails&&(identical(other.personId, _this.personId) || other.personId == _this.personId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.profilePath, _this.profilePath) || other.profilePath == _this.profilePath)&&(identical(other.imdbId, _this.imdbId) || other.imdbId == _this.imdbId)&&const DeepCollectionEquality().equals(other.photoPaths, _this.photoPaths)&&const DeepCollectionEquality().equals(other.backdropPaths, _this.backdropPaths)&&(identical(other.biography, _this.biography) || other.biography == _this.biography)&&(identical(other.birthday, _this.birthday) || other.birthday == _this.birthday)&&(identical(other.deathday, _this.deathday) || other.deathday == _this.deathday)&&(identical(other.knownForDepartment, _this.knownForDepartment) || other.knownForDepartment == _this.knownForDepartment)&&const DeepCollectionEquality().equals(other.filmography, _this.filmography));
}


@override
int get hashCode {
  final _this = this as PersonDetails;
  return Object.hash(runtimeType,_this.personId,_this.name,_this.profilePath,_this.imdbId,const DeepCollectionEquality().hash(_this.photoPaths),const DeepCollectionEquality().hash(_this.backdropPaths),_this.biography,_this.birthday,_this.deathday,_this.knownForDepartment,const DeepCollectionEquality().hash(_this.filmography));
}

@override
String toString() {
  final _this = this as PersonDetails;
  return 'PersonDetails(personId: ${_this.personId}, name: ${_this.name}, profilePath: ${_this.profilePath}, imdbId: ${_this.imdbId}, photoPaths: ${_this.photoPaths}, backdropPaths: ${_this.backdropPaths}, biography: ${_this.biography}, birthday: ${_this.birthday}, deathday: ${_this.deathday}, knownForDepartment: ${_this.knownForDepartment}, filmography: ${_this.filmography})';
}


}

/// @nodoc
abstract mixin class $PersonDetailsCopyWith<$Res>  {
  factory $PersonDetailsCopyWith(PersonDetails value, $Res Function(PersonDetails) _then) = _$PersonDetailsCopyWithImpl;
@useResult
$Res call({
 int personId, String name, String? profilePath, String? imdbId, List<String> photoPaths, List<String> backdropPaths, String biography, DateTime? birthday, DateTime? deathday, String? knownForDepartment, List<PersonFilmographyEntry> filmography
});




}
/// @nodoc
class _$PersonDetailsCopyWithImpl<$Res>
    implements $PersonDetailsCopyWith<$Res> {
  _$PersonDetailsCopyWithImpl(this._self, this._then);

  final PersonDetails _self;
  final $Res Function(PersonDetails) _then;

/// Create a copy of PersonDetails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? personId = null,Object? name = null,Object? profilePath = freezed,Object? imdbId = freezed,Object? photoPaths = null,Object? backdropPaths = null,Object? biography = null,Object? birthday = freezed,Object? deathday = freezed,Object? knownForDepartment = freezed,Object? filmography = null,}) {
  return _then(PersonDetails(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,imdbId: freezed == imdbId ? _self.imdbId : imdbId // ignore: cast_nullable_to_non_nullable
as String?,photoPaths: null == photoPaths ? _self.photoPaths : photoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,backdropPaths: null == backdropPaths ? _self.backdropPaths : backdropPaths // ignore: cast_nullable_to_non_nullable
as List<String>,biography: null == biography ? _self.biography : biography // ignore: cast_nullable_to_non_nullable
as String,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,deathday: freezed == deathday ? _self.deathday : deathday // ignore: cast_nullable_to_non_nullable
as DateTime?,knownForDepartment: freezed == knownForDepartment ? _self.knownForDepartment : knownForDepartment // ignore: cast_nullable_to_non_nullable
as String?,filmography: null == filmography ? _self.filmography : filmography // ignore: cast_nullable_to_non_nullable
as List<PersonFilmographyEntry>,
  ));
}

}


/// Adds pattern-matching-related methods to [PersonDetails].
extension PersonDetailsPatterns on PersonDetails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonDetails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonDetails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonDetails value)  $default,){
final _that = this;
switch (_that) {
case _PersonDetails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonDetails value)?  $default,){
final _that = this;
switch (_that) {
case _PersonDetails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int personId,  String name,  String? profilePath,  String? imdbId,  List<String> photoPaths,  List<String> backdropPaths,  String biography,  DateTime? birthday,  DateTime? deathday,  String? knownForDepartment,  List<PersonFilmographyEntry> filmography)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonDetails() when $default != null:
return $default(_that.personId,_that.name,_that.profilePath,_that.imdbId,_that.photoPaths,_that.backdropPaths,_that.biography,_that.birthday,_that.deathday,_that.knownForDepartment,_that.filmography);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int personId,  String name,  String? profilePath,  String? imdbId,  List<String> photoPaths,  List<String> backdropPaths,  String biography,  DateTime? birthday,  DateTime? deathday,  String? knownForDepartment,  List<PersonFilmographyEntry> filmography)  $default,) {final _that = this;
switch (_that) {
case _PersonDetails():
return $default(_that.personId,_that.name,_that.profilePath,_that.imdbId,_that.photoPaths,_that.backdropPaths,_that.biography,_that.birthday,_that.deathday,_that.knownForDepartment,_that.filmography);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int personId,  String name,  String? profilePath,  String? imdbId,  List<String> photoPaths,  List<String> backdropPaths,  String biography,  DateTime? birthday,  DateTime? deathday,  String? knownForDepartment,  List<PersonFilmographyEntry> filmography)?  $default,) {final _that = this;
switch (_that) {
case _PersonDetails() when $default != null:
return $default(_that.personId,_that.name,_that.profilePath,_that.imdbId,_that.photoPaths,_that.backdropPaths,_that.biography,_that.birthday,_that.deathday,_that.knownForDepartment,_that.filmography);case _:
  return null;

}
}

}

/// @nodoc


class _PersonDetails implements PersonDetails {
  const _PersonDetails({required this.personId, required this.name, this.profilePath, this.imdbId,  List<String> photoPaths = const <String>[],  List<String> backdropPaths = const <String>[], this.biography = '', this.birthday, this.deathday, this.knownForDepartment,  List<PersonFilmographyEntry> filmography = const <PersonFilmographyEntry>[]}): _photoPaths = photoPaths,_backdropPaths = backdropPaths,_filmography = filmography;
  

@override final  int personId;
@override final  String name;
@override final  String? profilePath;
/// IMDb-ID der Person (`nm…`) für die Oscar-Daten.
@override final  String? imdbId;
/// Porträts in der Reihenfolge von TMDB, höchstens 30.
 final  List<String> _photoPaths;
/// Porträts in der Reihenfolge von TMDB, höchstens 30.
@override@JsonKey() List<String> get photoPaths {
  if (_photoPaths is EqualUnmodifiableListView) return _photoPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoPaths);
}

/// Hintergrundbilder der bekanntesten Titel aus der Filmografie, ohne
/// zusätzlichen Request, nach Beliebtheit sortiert.
 final  List<String> _backdropPaths;
/// Hintergrundbilder der bekanntesten Titel aus der Filmografie, ohne
/// zusätzlichen Request, nach Beliebtheit sortiert.
@override@JsonKey() List<String> get backdropPaths {
  if (_backdropPaths is EqualUnmodifiableListView) return _backdropPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backdropPaths);
}

@override@JsonKey() final  String biography;
@override final  DateTime? birthday;
@override final  DateTime? deathday;
@override final  String? knownForDepartment;
 final  List<PersonFilmographyEntry> _filmography;
@override@JsonKey() List<PersonFilmographyEntry> get filmography {
  if (_filmography is EqualUnmodifiableListView) return _filmography;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_filmography);
}


/// Create a copy of PersonDetails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonDetailsCopyWith<_PersonDetails> get copyWith => __$PersonDetailsCopyWithImpl<_PersonDetails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonDetails&&(identical(other.personId, personId) || other.personId == personId)&&(identical(other.name, name) || other.name == name)&&(identical(other.profilePath, profilePath) || other.profilePath == profilePath)&&(identical(other.imdbId, imdbId) || other.imdbId == imdbId)&&const DeepCollectionEquality().equals(other.photoPaths, _photoPaths)&&const DeepCollectionEquality().equals(other.backdropPaths, _backdropPaths)&&(identical(other.biography, biography) || other.biography == biography)&&(identical(other.birthday, birthday) || other.birthday == birthday)&&(identical(other.deathday, deathday) || other.deathday == deathday)&&(identical(other.knownForDepartment, knownForDepartment) || other.knownForDepartment == knownForDepartment)&&const DeepCollectionEquality().equals(other.filmography, _filmography));
}


@override
int get hashCode {
    return Object.hash(runtimeType,personId,name,profilePath,imdbId,const DeepCollectionEquality().hash(_photoPaths),const DeepCollectionEquality().hash(_backdropPaths),biography,birthday,deathday,knownForDepartment,const DeepCollectionEquality().hash(_filmography));
}

@override
String toString() {
    return 'PersonDetails(personId: $personId, name: $name, profilePath: $profilePath, imdbId: $imdbId, photoPaths: $photoPaths, backdropPaths: $backdropPaths, biography: $biography, birthday: $birthday, deathday: $deathday, knownForDepartment: $knownForDepartment, filmography: $filmography)';
}


}

/// @nodoc
abstract mixin class _$PersonDetailsCopyWith<$Res> implements $PersonDetailsCopyWith<$Res> {
  factory _$PersonDetailsCopyWith(_PersonDetails value, $Res Function(_PersonDetails) _then) = __$PersonDetailsCopyWithImpl;
@override @useResult
$Res call({
 int personId, String name, String? profilePath, String? imdbId, List<String> photoPaths, List<String> backdropPaths, String biography, DateTime? birthday, DateTime? deathday, String? knownForDepartment, List<PersonFilmographyEntry> filmography
});




}
/// @nodoc
class __$PersonDetailsCopyWithImpl<$Res>
    implements _$PersonDetailsCopyWith<$Res> {
  __$PersonDetailsCopyWithImpl(this._self, this._then);

  final _PersonDetails _self;
  final $Res Function(_PersonDetails) _then;

/// Create a copy of PersonDetails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? personId = null,Object? name = null,Object? profilePath = freezed,Object? imdbId = freezed,Object? photoPaths = null,Object? backdropPaths = null,Object? biography = null,Object? birthday = freezed,Object? deathday = freezed,Object? knownForDepartment = freezed,Object? filmography = null,}) {
  return _then(_PersonDetails(
personId: null == personId ? _self.personId : personId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,profilePath: freezed == profilePath ? _self.profilePath : profilePath // ignore: cast_nullable_to_non_nullable
as String?,imdbId: freezed == imdbId ? _self.imdbId : imdbId // ignore: cast_nullable_to_non_nullable
as String?,photoPaths: null == photoPaths ? _self._photoPaths : photoPaths // ignore: cast_nullable_to_non_nullable
as List<String>,backdropPaths: null == backdropPaths ? _self._backdropPaths : backdropPaths // ignore: cast_nullable_to_non_nullable
as List<String>,biography: null == biography ? _self.biography : biography // ignore: cast_nullable_to_non_nullable
as String,birthday: freezed == birthday ? _self.birthday : birthday // ignore: cast_nullable_to_non_nullable
as DateTime?,deathday: freezed == deathday ? _self.deathday : deathday // ignore: cast_nullable_to_non_nullable
as DateTime?,knownForDepartment: freezed == knownForDepartment ? _self.knownForDepartment : knownForDepartment // ignore: cast_nullable_to_non_nullable
as String?,filmography: null == filmography ? _self._filmography : filmography // ignore: cast_nullable_to_non_nullable
as List<PersonFilmographyEntry>,
  ));
}


}

/// @nodoc
mixin _$PersonFilmographyEntry {

 MediaRef get ref; String get title; String? get posterPath; int? get year; double get voteAverage; List<String> get characters; bool get isDirector;
/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PersonFilmographyEntryCopyWith<PersonFilmographyEntry> get copyWith => _$PersonFilmographyEntryCopyWithImpl<PersonFilmographyEntry>(this as PersonFilmographyEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PersonFilmographyEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PersonFilmographyEntry&&(identical(other.ref, _this.ref) || other.ref == _this.ref)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.posterPath, _this.posterPath) || other.posterPath == _this.posterPath)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.voteAverage, _this.voteAverage) || other.voteAverage == _this.voteAverage)&&const DeepCollectionEquality().equals(other.characters, _this.characters)&&(identical(other.isDirector, _this.isDirector) || other.isDirector == _this.isDirector));
}


@override
int get hashCode {
  final _this = this as PersonFilmographyEntry;
  return Object.hash(runtimeType,_this.ref,_this.title,_this.posterPath,_this.year,_this.voteAverage,const DeepCollectionEquality().hash(_this.characters),_this.isDirector);
}

@override
String toString() {
  final _this = this as PersonFilmographyEntry;
  return 'PersonFilmographyEntry(ref: ${_this.ref}, title: ${_this.title}, posterPath: ${_this.posterPath}, year: ${_this.year}, voteAverage: ${_this.voteAverage}, characters: ${_this.characters}, isDirector: ${_this.isDirector})';
}


}

/// @nodoc
abstract mixin class $PersonFilmographyEntryCopyWith<$Res>  {
  factory $PersonFilmographyEntryCopyWith(PersonFilmographyEntry value, $Res Function(PersonFilmographyEntry) _then) = _$PersonFilmographyEntryCopyWithImpl;
@useResult
$Res call({
 MediaRef ref, String title, String? posterPath, int? year, double voteAverage, List<String> characters, bool isDirector
});


$MediaRefCopyWith<$Res> get ref;

}
/// @nodoc
class _$PersonFilmographyEntryCopyWithImpl<$Res>
    implements $PersonFilmographyEntryCopyWith<$Res> {
  _$PersonFilmographyEntryCopyWithImpl(this._self, this._then);

  final PersonFilmographyEntry _self;
  final $Res Function(PersonFilmographyEntry) _then;

/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ref = null,Object? title = null,Object? posterPath = freezed,Object? year = freezed,Object? voteAverage = null,Object? characters = null,Object? isDirector = null,}) {
  return _then(PersonFilmographyEntry(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,posterPath: freezed == posterPath ? _self.posterPath : posterPath // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,voteAverage: null == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double,characters: null == characters ? _self.characters : characters // ignore: cast_nullable_to_non_nullable
as List<String>,isDirector: null == isDirector ? _self.isDirector : isDirector // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}
}


/// Adds pattern-matching-related methods to [PersonFilmographyEntry].
extension PersonFilmographyEntryPatterns on PersonFilmographyEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PersonFilmographyEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PersonFilmographyEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PersonFilmographyEntry value)  $default,){
final _that = this;
switch (_that) {
case _PersonFilmographyEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PersonFilmographyEntry value)?  $default,){
final _that = this;
switch (_that) {
case _PersonFilmographyEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MediaRef ref,  String title,  String? posterPath,  int? year,  double voteAverage,  List<String> characters,  bool isDirector)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PersonFilmographyEntry() when $default != null:
return $default(_that.ref,_that.title,_that.posterPath,_that.year,_that.voteAverage,_that.characters,_that.isDirector);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MediaRef ref,  String title,  String? posterPath,  int? year,  double voteAverage,  List<String> characters,  bool isDirector)  $default,) {final _that = this;
switch (_that) {
case _PersonFilmographyEntry():
return $default(_that.ref,_that.title,_that.posterPath,_that.year,_that.voteAverage,_that.characters,_that.isDirector);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MediaRef ref,  String title,  String? posterPath,  int? year,  double voteAverage,  List<String> characters,  bool isDirector)?  $default,) {final _that = this;
switch (_that) {
case _PersonFilmographyEntry() when $default != null:
return $default(_that.ref,_that.title,_that.posterPath,_that.year,_that.voteAverage,_that.characters,_that.isDirector);case _:
  return null;

}
}

}

/// @nodoc


class _PersonFilmographyEntry implements PersonFilmographyEntry {
  const _PersonFilmographyEntry({required this.ref, required this.title, this.posterPath, this.year, this.voteAverage = 0,  List<String> characters = const <String>[], this.isDirector = false}): _characters = characters;
  

@override final  MediaRef ref;
@override final  String title;
@override final  String? posterPath;
@override final  int? year;
@override@JsonKey() final  double voteAverage;
 final  List<String> _characters;
@override@JsonKey() List<String> get characters {
  if (_characters is EqualUnmodifiableListView) return _characters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_characters);
}

@override@JsonKey() final  bool isDirector;

/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PersonFilmographyEntryCopyWith<_PersonFilmographyEntry> get copyWith => __$PersonFilmographyEntryCopyWithImpl<_PersonFilmographyEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PersonFilmographyEntry&&(identical(other.ref, ref) || other.ref == ref)&&(identical(other.title, title) || other.title == title)&&(identical(other.posterPath, posterPath) || other.posterPath == posterPath)&&(identical(other.year, year) || other.year == year)&&(identical(other.voteAverage, voteAverage) || other.voteAverage == voteAverage)&&const DeepCollectionEquality().equals(other.characters, _characters)&&(identical(other.isDirector, isDirector) || other.isDirector == isDirector));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ref,title,posterPath,year,voteAverage,const DeepCollectionEquality().hash(_characters),isDirector);
}

@override
String toString() {
    return 'PersonFilmographyEntry(ref: $ref, title: $title, posterPath: $posterPath, year: $year, voteAverage: $voteAverage, characters: $characters, isDirector: $isDirector)';
}


}

/// @nodoc
abstract mixin class _$PersonFilmographyEntryCopyWith<$Res> implements $PersonFilmographyEntryCopyWith<$Res> {
  factory _$PersonFilmographyEntryCopyWith(_PersonFilmographyEntry value, $Res Function(_PersonFilmographyEntry) _then) = __$PersonFilmographyEntryCopyWithImpl;
@override @useResult
$Res call({
 MediaRef ref, String title, String? posterPath, int? year, double voteAverage, List<String> characters, bool isDirector
});


@override $MediaRefCopyWith<$Res> get ref;

}
/// @nodoc
class __$PersonFilmographyEntryCopyWithImpl<$Res>
    implements _$PersonFilmographyEntryCopyWith<$Res> {
  __$PersonFilmographyEntryCopyWithImpl(this._self, this._then);

  final _PersonFilmographyEntry _self;
  final $Res Function(_PersonFilmographyEntry) _then;

/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ref = null,Object? title = null,Object? posterPath = freezed,Object? year = freezed,Object? voteAverage = null,Object? characters = null,Object? isDirector = null,}) {
  return _then(_PersonFilmographyEntry(
ref: null == ref ? _self.ref : ref // ignore: cast_nullable_to_non_nullable
as MediaRef,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,posterPath: freezed == posterPath ? _self.posterPath : posterPath // ignore: cast_nullable_to_non_nullable
as String?,year: freezed == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int?,voteAverage: null == voteAverage ? _self.voteAverage : voteAverage // ignore: cast_nullable_to_non_nullable
as double,characters: null == characters ? _self._characters : characters // ignore: cast_nullable_to_non_nullable
as List<String>,isDirector: null == isDirector ? _self.isDirector : isDirector // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PersonFilmographyEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MediaRefCopyWith<$Res> get ref {
  
  return $MediaRefCopyWith<$Res>(_self.ref, (value) {
    return _then(_self.copyWith(ref: value));
  });
}
}

// dart format on
