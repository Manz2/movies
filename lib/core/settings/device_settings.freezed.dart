// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeviceSettings {

 AppDesign get design; double get fontSize; SortOption get defaultSort; bool get sortAscending;/// Ob die Erklärung zu Benachrichtigungen auf diesem Gerät schon erschien.
 bool get alertExplanationSeen;/// Zuletzt gewählte Watchlist auf diesem Gerät (nicht am Konto). Die IDs
/// sind je Konto vergeben; passt keine, gilt die erste Liste.
 String? get selectedWatchlistId;
/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceSettingsCopyWith<DeviceSettings> get copyWith => _$DeviceSettingsCopyWithImpl<DeviceSettings>(this as DeviceSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeviceSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceSettings&&(identical(other.design, _this.design) || other.design == _this.design)&&(identical(other.fontSize, _this.fontSize) || other.fontSize == _this.fontSize)&&(identical(other.defaultSort, _this.defaultSort) || other.defaultSort == _this.defaultSort)&&(identical(other.sortAscending, _this.sortAscending) || other.sortAscending == _this.sortAscending)&&(identical(other.alertExplanationSeen, _this.alertExplanationSeen) || other.alertExplanationSeen == _this.alertExplanationSeen)&&(identical(other.selectedWatchlistId, _this.selectedWatchlistId) || other.selectedWatchlistId == _this.selectedWatchlistId));
}


@override
int get hashCode {
  final _this = this as DeviceSettings;
  return Object.hash(runtimeType,_this.design,_this.fontSize,_this.defaultSort,_this.sortAscending,_this.alertExplanationSeen,_this.selectedWatchlistId);
}

@override
String toString() {
  final _this = this as DeviceSettings;
  return 'DeviceSettings(design: ${_this.design}, fontSize: ${_this.fontSize}, defaultSort: ${_this.defaultSort}, sortAscending: ${_this.sortAscending}, alertExplanationSeen: ${_this.alertExplanationSeen}, selectedWatchlistId: ${_this.selectedWatchlistId})';
}


}

/// @nodoc
abstract mixin class $DeviceSettingsCopyWith<$Res>  {
  factory $DeviceSettingsCopyWith(DeviceSettings value, $Res Function(DeviceSettings) _then) = _$DeviceSettingsCopyWithImpl;
@useResult
$Res call({
 AppDesign design, double fontSize, SortOption defaultSort, bool sortAscending, bool alertExplanationSeen, String? selectedWatchlistId
});




}
/// @nodoc
class _$DeviceSettingsCopyWithImpl<$Res>
    implements $DeviceSettingsCopyWith<$Res> {
  _$DeviceSettingsCopyWithImpl(this._self, this._then);

  final DeviceSettings _self;
  final $Res Function(DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? design = null,Object? fontSize = null,Object? defaultSort = null,Object? sortAscending = null,Object? alertExplanationSeen = null,Object? selectedWatchlistId = freezed,}) {
  return _then(DeviceSettings(
design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as AppDesign,fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,defaultSort: null == defaultSort ? _self.defaultSort : defaultSort // ignore: cast_nullable_to_non_nullable
as SortOption,sortAscending: null == sortAscending ? _self.sortAscending : sortAscending // ignore: cast_nullable_to_non_nullable
as bool,alertExplanationSeen: null == alertExplanationSeen ? _self.alertExplanationSeen : alertExplanationSeen // ignore: cast_nullable_to_non_nullable
as bool,selectedWatchlistId: freezed == selectedWatchlistId ? _self.selectedWatchlistId : selectedWatchlistId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceSettings].
extension DeviceSettingsPatterns on DeviceSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceSettings value)  $default,){
final _that = this;
switch (_that) {
case _DeviceSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceSettings value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AppDesign design,  double fontSize,  SortOption defaultSort,  bool sortAscending,  bool alertExplanationSeen,  String? selectedWatchlistId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
return $default(_that.design,_that.fontSize,_that.defaultSort,_that.sortAscending,_that.alertExplanationSeen,_that.selectedWatchlistId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AppDesign design,  double fontSize,  SortOption defaultSort,  bool sortAscending,  bool alertExplanationSeen,  String? selectedWatchlistId)  $default,) {final _that = this;
switch (_that) {
case _DeviceSettings():
return $default(_that.design,_that.fontSize,_that.defaultSort,_that.sortAscending,_that.alertExplanationSeen,_that.selectedWatchlistId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AppDesign design,  double fontSize,  SortOption defaultSort,  bool sortAscending,  bool alertExplanationSeen,  String? selectedWatchlistId)?  $default,) {final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
return $default(_that.design,_that.fontSize,_that.defaultSort,_that.sortAscending,_that.alertExplanationSeen,_that.selectedWatchlistId);case _:
  return null;

}
}

}

/// @nodoc


class _DeviceSettings implements DeviceSettings {
  const _DeviceSettings({this.design = AppDesign.system, this.fontSize = DeviceSettings.defaultFontSize, this.defaultSort = SortOption.added, this.sortAscending = false, this.alertExplanationSeen = false, this.selectedWatchlistId});
  

@override@JsonKey() final  AppDesign design;
@override@JsonKey() final  double fontSize;
@override@JsonKey() final  SortOption defaultSort;
@override@JsonKey() final  bool sortAscending;
/// Ob die Erklärung zu Benachrichtigungen auf diesem Gerät schon erschien.
@override@JsonKey() final  bool alertExplanationSeen;
/// Zuletzt gewählte Watchlist auf diesem Gerät (nicht am Konto). Die IDs
/// sind je Konto vergeben; passt keine, gilt die erste Liste.
@override final  String? selectedWatchlistId;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceSettingsCopyWith<_DeviceSettings> get copyWith => __$DeviceSettingsCopyWithImpl<_DeviceSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceSettings&&(identical(other.design, design) || other.design == design)&&(identical(other.fontSize, fontSize) || other.fontSize == fontSize)&&(identical(other.defaultSort, defaultSort) || other.defaultSort == defaultSort)&&(identical(other.sortAscending, sortAscending) || other.sortAscending == sortAscending)&&(identical(other.alertExplanationSeen, alertExplanationSeen) || other.alertExplanationSeen == alertExplanationSeen)&&(identical(other.selectedWatchlistId, selectedWatchlistId) || other.selectedWatchlistId == selectedWatchlistId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,design,fontSize,defaultSort,sortAscending,alertExplanationSeen,selectedWatchlistId);
}

@override
String toString() {
    return 'DeviceSettings(design: $design, fontSize: $fontSize, defaultSort: $defaultSort, sortAscending: $sortAscending, alertExplanationSeen: $alertExplanationSeen, selectedWatchlistId: $selectedWatchlistId)';
}


}

/// @nodoc
abstract mixin class _$DeviceSettingsCopyWith<$Res> implements $DeviceSettingsCopyWith<$Res> {
  factory _$DeviceSettingsCopyWith(_DeviceSettings value, $Res Function(_DeviceSettings) _then) = __$DeviceSettingsCopyWithImpl;
@override @useResult
$Res call({
 AppDesign design, double fontSize, SortOption defaultSort, bool sortAscending, bool alertExplanationSeen, String? selectedWatchlistId
});




}
/// @nodoc
class __$DeviceSettingsCopyWithImpl<$Res>
    implements _$DeviceSettingsCopyWith<$Res> {
  __$DeviceSettingsCopyWithImpl(this._self, this._then);

  final _DeviceSettings _self;
  final $Res Function(_DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? design = null,Object? fontSize = null,Object? defaultSort = null,Object? sortAscending = null,Object? alertExplanationSeen = null,Object? selectedWatchlistId = freezed,}) {
  return _then(_DeviceSettings(
design: null == design ? _self.design : design // ignore: cast_nullable_to_non_nullable
as AppDesign,fontSize: null == fontSize ? _self.fontSize : fontSize // ignore: cast_nullable_to_non_nullable
as double,defaultSort: null == defaultSort ? _self.defaultSort : defaultSort // ignore: cast_nullable_to_non_nullable
as SortOption,sortAscending: null == sortAscending ? _self.sortAscending : sortAscending // ignore: cast_nullable_to_non_nullable
as bool,alertExplanationSeen: null == alertExplanationSeen ? _self.alertExplanationSeen : alertExplanationSeen // ignore: cast_nullable_to_non_nullable
as bool,selectedWatchlistId: freezed == selectedWatchlistId ? _self.selectedWatchlistId : selectedWatchlistId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
