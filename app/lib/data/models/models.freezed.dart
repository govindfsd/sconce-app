// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Features {

 bool get person; bool get ble; bool get talk; bool get siren; bool get zones;/// What the hub can recognise in movement: person, vehicle, animal (Phase 3).
 List<String> get labels;
/// Create a copy of Features
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeaturesCopyWith<Features> get copyWith => _$FeaturesCopyWithImpl<Features>(this as Features, _$identity);

  /// Serializes this Features to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Features;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Features&&(identical(other.person, _this.person) || other.person == _this.person)&&(identical(other.ble, _this.ble) || other.ble == _this.ble)&&(identical(other.talk, _this.talk) || other.talk == _this.talk)&&(identical(other.siren, _this.siren) || other.siren == _this.siren)&&(identical(other.zones, _this.zones) || other.zones == _this.zones)&&const DeepCollectionEquality().equals(other.labels, _this.labels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Features;
  return Object.hash(runtimeType,_this.person,_this.ble,_this.talk,_this.siren,_this.zones,const DeepCollectionEquality().hash(_this.labels));
}

@override
String toString() {
  final _this = this as Features;
  return 'Features(person: ${_this.person}, ble: ${_this.ble}, talk: ${_this.talk}, siren: ${_this.siren}, zones: ${_this.zones}, labels: ${_this.labels})';
}


}

/// @nodoc
abstract mixin class $FeaturesCopyWith<$Res>  {
  factory $FeaturesCopyWith(Features value, $Res Function(Features) _then) = _$FeaturesCopyWithImpl;
@useResult
$Res call({
 bool person, bool ble, bool talk, bool siren, bool zones, List<String> labels
});




}
/// @nodoc
class _$FeaturesCopyWithImpl<$Res>
    implements $FeaturesCopyWith<$Res> {
  _$FeaturesCopyWithImpl(this._self, this._then);

  final Features _self;
  final $Res Function(Features) _then;

/// Create a copy of Features
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? person = null,Object? ble = null,Object? talk = null,Object? siren = null,Object? zones = null,Object? labels = null,}) {
  return _then(Features(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as bool,ble: null == ble ? _self.ble : ble // ignore: cast_nullable_to_non_nullable
as bool,talk: null == talk ? _self.talk : talk // ignore: cast_nullable_to_non_nullable
as bool,siren: null == siren ? _self.siren : siren // ignore: cast_nullable_to_non_nullable
as bool,zones: null == zones ? _self.zones : zones // ignore: cast_nullable_to_non_nullable
as bool,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Features].
extension FeaturesPatterns on Features {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Features value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Features() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Features value)  $default,){
final _that = this;
switch (_that) {
case _Features():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Features value)?  $default,){
final _that = this;
switch (_that) {
case _Features() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool person,  bool ble,  bool talk,  bool siren,  bool zones,  List<String> labels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Features() when $default != null:
return $default(_that.person,_that.ble,_that.talk,_that.siren,_that.zones,_that.labels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool person,  bool ble,  bool talk,  bool siren,  bool zones,  List<String> labels)  $default,) {final _that = this;
switch (_that) {
case _Features():
return $default(_that.person,_that.ble,_that.talk,_that.siren,_that.zones,_that.labels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool person,  bool ble,  bool talk,  bool siren,  bool zones,  List<String> labels)?  $default,) {final _that = this;
switch (_that) {
case _Features() when $default != null:
return $default(_that.person,_that.ble,_that.talk,_that.siren,_that.zones,_that.labels);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Features implements Features {
  const _Features({this.person = false, this.ble = false, this.talk = false, this.siren = false, this.zones = false,  List<String> labels = const <String>[]}): _labels = labels;
  factory _Features.fromJson(Map<String, dynamic> json) => _$FeaturesFromJson(json);

@override@JsonKey() final  bool person;
@override@JsonKey() final  bool ble;
@override@JsonKey() final  bool talk;
@override@JsonKey() final  bool siren;
@override@JsonKey() final  bool zones;
/// What the hub can recognise in movement: person, vehicle, animal (Phase 3).
 final  List<String> _labels;
/// What the hub can recognise in movement: person, vehicle, animal (Phase 3).
@override@JsonKey() List<String> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}


/// Create a copy of Features
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeaturesCopyWith<_Features> get copyWith => __$FeaturesCopyWithImpl<_Features>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FeaturesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Features&&(identical(other.person, person) || other.person == person)&&(identical(other.ble, ble) || other.ble == ble)&&(identical(other.talk, talk) || other.talk == talk)&&(identical(other.siren, siren) || other.siren == siren)&&(identical(other.zones, zones) || other.zones == zones)&&const DeepCollectionEquality().equals(other.labels, _labels));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,person,ble,talk,siren,zones,const DeepCollectionEquality().hash(_labels));
}

@override
String toString() {
    return 'Features(person: $person, ble: $ble, talk: $talk, siren: $siren, zones: $zones, labels: $labels)';
}


}

/// @nodoc
abstract mixin class _$FeaturesCopyWith<$Res> implements $FeaturesCopyWith<$Res> {
  factory _$FeaturesCopyWith(_Features value, $Res Function(_Features) _then) = __$FeaturesCopyWithImpl;
@override @useResult
$Res call({
 bool person, bool ble, bool talk, bool siren, bool zones, List<String> labels
});




}
/// @nodoc
class __$FeaturesCopyWithImpl<$Res>
    implements _$FeaturesCopyWith<$Res> {
  __$FeaturesCopyWithImpl(this._self, this._then);

  final _Features _self;
  final $Res Function(_Features) _then;

/// Create a copy of Features
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? person = null,Object? ble = null,Object? talk = null,Object? siren = null,Object? zones = null,Object? labels = null,}) {
  return _then(_Features(
person: null == person ? _self.person : person // ignore: cast_nullable_to_non_nullable
as bool,ble: null == ble ? _self.ble : ble // ignore: cast_nullable_to_non_nullable
as bool,talk: null == talk ? _self.talk : talk // ignore: cast_nullable_to_non_nullable
as bool,siren: null == siren ? _self.siren : siren // ignore: cast_nullable_to_non_nullable
as bool,zones: null == zones ? _self.zones : zones // ignore: cast_nullable_to_non_nullable
as bool,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Limits {

 int get maxCameras; int get maxLiveSessions;
/// Create a copy of Limits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LimitsCopyWith<Limits> get copyWith => _$LimitsCopyWithImpl<Limits>(this as Limits, _$identity);

  /// Serializes this Limits to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Limits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Limits&&(identical(other.maxCameras, _this.maxCameras) || other.maxCameras == _this.maxCameras)&&(identical(other.maxLiveSessions, _this.maxLiveSessions) || other.maxLiveSessions == _this.maxLiveSessions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Limits;
  return Object.hash(runtimeType,_this.maxCameras,_this.maxLiveSessions);
}

@override
String toString() {
  final _this = this as Limits;
  return 'Limits(maxCameras: ${_this.maxCameras}, maxLiveSessions: ${_this.maxLiveSessions})';
}


}

/// @nodoc
abstract mixin class $LimitsCopyWith<$Res>  {
  factory $LimitsCopyWith(Limits value, $Res Function(Limits) _then) = _$LimitsCopyWithImpl;
@useResult
$Res call({
 int maxCameras, int maxLiveSessions
});




}
/// @nodoc
class _$LimitsCopyWithImpl<$Res>
    implements $LimitsCopyWith<$Res> {
  _$LimitsCopyWithImpl(this._self, this._then);

  final Limits _self;
  final $Res Function(Limits) _then;

/// Create a copy of Limits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxCameras = null,Object? maxLiveSessions = null,}) {
  return _then(Limits(
maxCameras: null == maxCameras ? _self.maxCameras : maxCameras // ignore: cast_nullable_to_non_nullable
as int,maxLiveSessions: null == maxLiveSessions ? _self.maxLiveSessions : maxLiveSessions // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Limits].
extension LimitsPatterns on Limits {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Limits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Limits() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Limits value)  $default,){
final _that = this;
switch (_that) {
case _Limits():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Limits value)?  $default,){
final _that = this;
switch (_that) {
case _Limits() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxCameras,  int maxLiveSessions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Limits() when $default != null:
return $default(_that.maxCameras,_that.maxLiveSessions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxCameras,  int maxLiveSessions)  $default,) {final _that = this;
switch (_that) {
case _Limits():
return $default(_that.maxCameras,_that.maxLiveSessions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxCameras,  int maxLiveSessions)?  $default,) {final _that = this;
switch (_that) {
case _Limits() when $default != null:
return $default(_that.maxCameras,_that.maxLiveSessions);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Limits implements Limits {
  const _Limits({this.maxCameras = 3, this.maxLiveSessions = 2});
  factory _Limits.fromJson(Map<String, dynamic> json) => _$LimitsFromJson(json);

@override@JsonKey() final  int maxCameras;
@override@JsonKey() final  int maxLiveSessions;

/// Create a copy of Limits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LimitsCopyWith<_Limits> get copyWith => __$LimitsCopyWithImpl<_Limits>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LimitsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Limits&&(identical(other.maxCameras, maxCameras) || other.maxCameras == maxCameras)&&(identical(other.maxLiveSessions, maxLiveSessions) || other.maxLiveSessions == maxLiveSessions));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,maxCameras,maxLiveSessions);
}

@override
String toString() {
    return 'Limits(maxCameras: $maxCameras, maxLiveSessions: $maxLiveSessions)';
}


}

/// @nodoc
abstract mixin class _$LimitsCopyWith<$Res> implements $LimitsCopyWith<$Res> {
  factory _$LimitsCopyWith(_Limits value, $Res Function(_Limits) _then) = __$LimitsCopyWithImpl;
@override @useResult
$Res call({
 int maxCameras, int maxLiveSessions
});




}
/// @nodoc
class __$LimitsCopyWithImpl<$Res>
    implements _$LimitsCopyWith<$Res> {
  __$LimitsCopyWithImpl(this._self, this._then);

  final _Limits _self;
  final $Res Function(_Limits) _then;

/// Create a copy of Limits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxCameras = null,Object? maxLiveSessions = null,}) {
  return _then(_Limits(
maxCameras: null == maxCameras ? _self.maxCameras : maxCameras // ignore: cast_nullable_to_non_nullable
as int,maxLiveSessions: null == maxLiveSessions ? _self.maxLiveSessions : maxLiveSessions // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SimInfo {

 bool get present; int? get signal; String? get operator; int get dataUsedThisMonthBytes;
/// Create a copy of SimInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SimInfoCopyWith<SimInfo> get copyWith => _$SimInfoCopyWithImpl<SimInfo>(this as SimInfo, _$identity);

  /// Serializes this SimInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SimInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SimInfo&&(identical(other.present, _this.present) || other.present == _this.present)&&(identical(other.signal, _this.signal) || other.signal == _this.signal)&&(identical(other.operator, _this.operator) || other.operator == _this.operator)&&(identical(other.dataUsedThisMonthBytes, _this.dataUsedThisMonthBytes) || other.dataUsedThisMonthBytes == _this.dataUsedThisMonthBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SimInfo;
  return Object.hash(runtimeType,_this.present,_this.signal,_this.operator,_this.dataUsedThisMonthBytes);
}

@override
String toString() {
  final _this = this as SimInfo;
  return 'SimInfo(present: ${_this.present}, signal: ${_this.signal}, operator: ${_this.operator}, dataUsedThisMonthBytes: ${_this.dataUsedThisMonthBytes})';
}


}

/// @nodoc
abstract mixin class $SimInfoCopyWith<$Res>  {
  factory $SimInfoCopyWith(SimInfo value, $Res Function(SimInfo) _then) = _$SimInfoCopyWithImpl;
@useResult
$Res call({
 bool present, int? signal, String? operator, int dataUsedThisMonthBytes
});




}
/// @nodoc
class _$SimInfoCopyWithImpl<$Res>
    implements $SimInfoCopyWith<$Res> {
  _$SimInfoCopyWithImpl(this._self, this._then);

  final SimInfo _self;
  final $Res Function(SimInfo) _then;

/// Create a copy of SimInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? present = null,Object? signal = freezed,Object? operator = freezed,Object? dataUsedThisMonthBytes = null,}) {
  return _then(SimInfo(
present: null == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as int?,operator: freezed == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as String?,dataUsedThisMonthBytes: null == dataUsedThisMonthBytes ? _self.dataUsedThisMonthBytes : dataUsedThisMonthBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SimInfo].
extension SimInfoPatterns on SimInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SimInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SimInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SimInfo value)  $default,){
final _that = this;
switch (_that) {
case _SimInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SimInfo value)?  $default,){
final _that = this;
switch (_that) {
case _SimInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool present,  int? signal,  String? operator,  int dataUsedThisMonthBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SimInfo() when $default != null:
return $default(_that.present,_that.signal,_that.operator,_that.dataUsedThisMonthBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool present,  int? signal,  String? operator,  int dataUsedThisMonthBytes)  $default,) {final _that = this;
switch (_that) {
case _SimInfo():
return $default(_that.present,_that.signal,_that.operator,_that.dataUsedThisMonthBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool present,  int? signal,  String? operator,  int dataUsedThisMonthBytes)?  $default,) {final _that = this;
switch (_that) {
case _SimInfo() when $default != null:
return $default(_that.present,_that.signal,_that.operator,_that.dataUsedThisMonthBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SimInfo implements SimInfo {
  const _SimInfo({this.present = false, this.signal, this.operator, this.dataUsedThisMonthBytes = 0});
  factory _SimInfo.fromJson(Map<String, dynamic> json) => _$SimInfoFromJson(json);

@override@JsonKey() final  bool present;
@override final  int? signal;
@override final  String? operator;
@override@JsonKey() final  int dataUsedThisMonthBytes;

/// Create a copy of SimInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SimInfoCopyWith<_SimInfo> get copyWith => __$SimInfoCopyWithImpl<_SimInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SimInfoToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SimInfo&&(identical(other.present, present) || other.present == present)&&(identical(other.signal, signal) || other.signal == signal)&&(identical(other.operator, operator) || other.operator == operator)&&(identical(other.dataUsedThisMonthBytes, dataUsedThisMonthBytes) || other.dataUsedThisMonthBytes == dataUsedThisMonthBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,present,signal,operator,dataUsedThisMonthBytes);
}

@override
String toString() {
    return 'SimInfo(present: $present, signal: $signal, operator: $operator, dataUsedThisMonthBytes: $dataUsedThisMonthBytes)';
}


}

/// @nodoc
abstract mixin class _$SimInfoCopyWith<$Res> implements $SimInfoCopyWith<$Res> {
  factory _$SimInfoCopyWith(_SimInfo value, $Res Function(_SimInfo) _then) = __$SimInfoCopyWithImpl;
@override @useResult
$Res call({
 bool present, int? signal, String? operator, int dataUsedThisMonthBytes
});




}
/// @nodoc
class __$SimInfoCopyWithImpl<$Res>
    implements _$SimInfoCopyWith<$Res> {
  __$SimInfoCopyWithImpl(this._self, this._then);

  final _SimInfo _self;
  final $Res Function(_SimInfo) _then;

/// Create a copy of SimInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? present = null,Object? signal = freezed,Object? operator = freezed,Object? dataUsedThisMonthBytes = null,}) {
  return _then(_SimInfo(
present: null == present ? _self.present : present // ignore: cast_nullable_to_non_nullable
as bool,signal: freezed == signal ? _self.signal : signal // ignore: cast_nullable_to_non_nullable
as int?,operator: freezed == operator ? _self.operator : operator // ignore: cast_nullable_to_non_nullable
as String?,dataUsedThisMonthBytes: null == dataUsedThisMonthBytes ? _self.dataUsedThisMonthBytes : dataUsedThisMonthBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Internet {

/// broadband | sim | none
 String get path; bool get relayConnected; SimInfo get sim;
/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InternetCopyWith<Internet> get copyWith => _$InternetCopyWithImpl<Internet>(this as Internet, _$identity);

  /// Serializes this Internet to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Internet;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Internet&&(identical(other.path, _this.path) || other.path == _this.path)&&(identical(other.relayConnected, _this.relayConnected) || other.relayConnected == _this.relayConnected)&&(identical(other.sim, _this.sim) || other.sim == _this.sim));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Internet;
  return Object.hash(runtimeType,_this.path,_this.relayConnected,_this.sim);
}

@override
String toString() {
  final _this = this as Internet;
  return 'Internet(path: ${_this.path}, relayConnected: ${_this.relayConnected}, sim: ${_this.sim})';
}


}

/// @nodoc
abstract mixin class $InternetCopyWith<$Res>  {
  factory $InternetCopyWith(Internet value, $Res Function(Internet) _then) = _$InternetCopyWithImpl;
@useResult
$Res call({
 String path, bool relayConnected, SimInfo sim
});


$SimInfoCopyWith<$Res> get sim;

}
/// @nodoc
class _$InternetCopyWithImpl<$Res>
    implements $InternetCopyWith<$Res> {
  _$InternetCopyWithImpl(this._self, this._then);

  final Internet _self;
  final $Res Function(Internet) _then;

/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? path = null,Object? relayConnected = null,Object? sim = null,}) {
  return _then(Internet(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,relayConnected: null == relayConnected ? _self.relayConnected : relayConnected // ignore: cast_nullable_to_non_nullable
as bool,sim: null == sim ? _self.sim : sim // ignore: cast_nullable_to_non_nullable
as SimInfo,
  ));
}
/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SimInfoCopyWith<$Res> get sim {
  
  return $SimInfoCopyWith<$Res>(_self.sim, (value) {
    return _then(_self.copyWith(sim: value));
  });
}
}


/// Adds pattern-matching-related methods to [Internet].
extension InternetPatterns on Internet {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Internet value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Internet() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Internet value)  $default,){
final _that = this;
switch (_that) {
case _Internet():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Internet value)?  $default,){
final _that = this;
switch (_that) {
case _Internet() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String path,  bool relayConnected,  SimInfo sim)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Internet() when $default != null:
return $default(_that.path,_that.relayConnected,_that.sim);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String path,  bool relayConnected,  SimInfo sim)  $default,) {final _that = this;
switch (_that) {
case _Internet():
return $default(_that.path,_that.relayConnected,_that.sim);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String path,  bool relayConnected,  SimInfo sim)?  $default,) {final _that = this;
switch (_that) {
case _Internet() when $default != null:
return $default(_that.path,_that.relayConnected,_that.sim);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Internet implements Internet {
  const _Internet({this.path = 'broadband', this.relayConnected = false, this.sim = const SimInfo()});
  factory _Internet.fromJson(Map<String, dynamic> json) => _$InternetFromJson(json);

/// broadband | sim | none
@override@JsonKey() final  String path;
@override@JsonKey() final  bool relayConnected;
@override@JsonKey() final  SimInfo sim;

/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InternetCopyWith<_Internet> get copyWith => __$InternetCopyWithImpl<_Internet>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InternetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Internet&&(identical(other.path, path) || other.path == path)&&(identical(other.relayConnected, relayConnected) || other.relayConnected == relayConnected)&&(identical(other.sim, sim) || other.sim == sim));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,path,relayConnected,sim);
}

@override
String toString() {
    return 'Internet(path: $path, relayConnected: $relayConnected, sim: $sim)';
}


}

/// @nodoc
abstract mixin class _$InternetCopyWith<$Res> implements $InternetCopyWith<$Res> {
  factory _$InternetCopyWith(_Internet value, $Res Function(_Internet) _then) = __$InternetCopyWithImpl;
@override @useResult
$Res call({
 String path, bool relayConnected, SimInfo sim
});


@override $SimInfoCopyWith<$Res> get sim;

}
/// @nodoc
class __$InternetCopyWithImpl<$Res>
    implements _$InternetCopyWith<$Res> {
  __$InternetCopyWithImpl(this._self, this._then);

  final _Internet _self;
  final $Res Function(_Internet) _then;

/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? path = null,Object? relayConnected = null,Object? sim = null,}) {
  return _then(_Internet(
path: null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,relayConnected: null == relayConnected ? _self.relayConnected : relayConnected // ignore: cast_nullable_to_non_nullable
as bool,sim: null == sim ? _self.sim : sim // ignore: cast_nullable_to_non_nullable
as SimInfo,
  ));
}

/// Create a copy of Internet
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SimInfoCopyWith<$Res> get sim {
  
  return $SimInfoCopyWith<$Res>(_self.sim, (value) {
    return _then(_self.copyWith(sim: value));
  });
}
}


/// @nodoc
mixin _$Power {

/// mains | battery
 String get source; int get batteryPercent; int? get minutesLeft;
/// Create a copy of Power
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PowerCopyWith<Power> get copyWith => _$PowerCopyWithImpl<Power>(this as Power, _$identity);

  /// Serializes this Power to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Power;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Power&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.batteryPercent, _this.batteryPercent) || other.batteryPercent == _this.batteryPercent)&&(identical(other.minutesLeft, _this.minutesLeft) || other.minutesLeft == _this.minutesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Power;
  return Object.hash(runtimeType,_this.source,_this.batteryPercent,_this.minutesLeft);
}

@override
String toString() {
  final _this = this as Power;
  return 'Power(source: ${_this.source}, batteryPercent: ${_this.batteryPercent}, minutesLeft: ${_this.minutesLeft})';
}


}

/// @nodoc
abstract mixin class $PowerCopyWith<$Res>  {
  factory $PowerCopyWith(Power value, $Res Function(Power) _then) = _$PowerCopyWithImpl;
@useResult
$Res call({
 String source, int batteryPercent, int? minutesLeft
});




}
/// @nodoc
class _$PowerCopyWithImpl<$Res>
    implements $PowerCopyWith<$Res> {
  _$PowerCopyWithImpl(this._self, this._then);

  final Power _self;
  final $Res Function(Power) _then;

/// Create a copy of Power
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? source = null,Object? batteryPercent = null,Object? minutesLeft = freezed,}) {
  return _then(Power(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,batteryPercent: null == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int,minutesLeft: freezed == minutesLeft ? _self.minutesLeft : minutesLeft // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Power].
extension PowerPatterns on Power {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Power value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Power() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Power value)  $default,){
final _that = this;
switch (_that) {
case _Power():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Power value)?  $default,){
final _that = this;
switch (_that) {
case _Power() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String source,  int batteryPercent,  int? minutesLeft)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Power() when $default != null:
return $default(_that.source,_that.batteryPercent,_that.minutesLeft);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String source,  int batteryPercent,  int? minutesLeft)  $default,) {final _that = this;
switch (_that) {
case _Power():
return $default(_that.source,_that.batteryPercent,_that.minutesLeft);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String source,  int batteryPercent,  int? minutesLeft)?  $default,) {final _that = this;
switch (_that) {
case _Power() when $default != null:
return $default(_that.source,_that.batteryPercent,_that.minutesLeft);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Power implements Power {
  const _Power({this.source = 'mains', this.batteryPercent = 100, this.minutesLeft});
  factory _Power.fromJson(Map<String, dynamic> json) => _$PowerFromJson(json);

/// mains | battery
@override@JsonKey() final  String source;
@override@JsonKey() final  int batteryPercent;
@override final  int? minutesLeft;

/// Create a copy of Power
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PowerCopyWith<_Power> get copyWith => __$PowerCopyWithImpl<_Power>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PowerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Power&&(identical(other.source, source) || other.source == source)&&(identical(other.batteryPercent, batteryPercent) || other.batteryPercent == batteryPercent)&&(identical(other.minutesLeft, minutesLeft) || other.minutesLeft == minutesLeft));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,source,batteryPercent,minutesLeft);
}

@override
String toString() {
    return 'Power(source: $source, batteryPercent: $batteryPercent, minutesLeft: $minutesLeft)';
}


}

/// @nodoc
abstract mixin class _$PowerCopyWith<$Res> implements $PowerCopyWith<$Res> {
  factory _$PowerCopyWith(_Power value, $Res Function(_Power) _then) = __$PowerCopyWithImpl;
@override @useResult
$Res call({
 String source, int batteryPercent, int? minutesLeft
});




}
/// @nodoc
class __$PowerCopyWithImpl<$Res>
    implements _$PowerCopyWith<$Res> {
  __$PowerCopyWithImpl(this._self, this._then);

  final _Power _self;
  final $Res Function(_Power) _then;

/// Create a copy of Power
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? source = null,Object? batteryPercent = null,Object? minutesLeft = freezed,}) {
  return _then(_Power(
source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,batteryPercent: null == batteryPercent ? _self.batteryPercent : batteryPercent // ignore: cast_nullable_to_non_nullable
as int,minutesLeft: freezed == minutesLeft ? _self.minutesLeft : minutesLeft // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$StorageSummary {

 int get totalBytes; int get usedBytes;
/// Create a copy of StorageSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorageSummaryCopyWith<StorageSummary> get copyWith => _$StorageSummaryCopyWithImpl<StorageSummary>(this as StorageSummary, _$identity);

  /// Serializes this StorageSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StorageSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StorageSummary&&(identical(other.totalBytes, _this.totalBytes) || other.totalBytes == _this.totalBytes)&&(identical(other.usedBytes, _this.usedBytes) || other.usedBytes == _this.usedBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StorageSummary;
  return Object.hash(runtimeType,_this.totalBytes,_this.usedBytes);
}

@override
String toString() {
  final _this = this as StorageSummary;
  return 'StorageSummary(totalBytes: ${_this.totalBytes}, usedBytes: ${_this.usedBytes})';
}


}

/// @nodoc
abstract mixin class $StorageSummaryCopyWith<$Res>  {
  factory $StorageSummaryCopyWith(StorageSummary value, $Res Function(StorageSummary) _then) = _$StorageSummaryCopyWithImpl;
@useResult
$Res call({
 int totalBytes, int usedBytes
});




}
/// @nodoc
class _$StorageSummaryCopyWithImpl<$Res>
    implements $StorageSummaryCopyWith<$Res> {
  _$StorageSummaryCopyWithImpl(this._self, this._then);

  final StorageSummary _self;
  final $Res Function(StorageSummary) _then;

/// Create a copy of StorageSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalBytes = null,Object? usedBytes = null,}) {
  return _then(StorageSummary(
totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StorageSummary].
extension StorageSummaryPatterns on StorageSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StorageSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StorageSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StorageSummary value)  $default,){
final _that = this;
switch (_that) {
case _StorageSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StorageSummary value)?  $default,){
final _that = this;
switch (_that) {
case _StorageSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalBytes,  int usedBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StorageSummary() when $default != null:
return $default(_that.totalBytes,_that.usedBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalBytes,  int usedBytes)  $default,) {final _that = this;
switch (_that) {
case _StorageSummary():
return $default(_that.totalBytes,_that.usedBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalBytes,  int usedBytes)?  $default,) {final _that = this;
switch (_that) {
case _StorageSummary() when $default != null:
return $default(_that.totalBytes,_that.usedBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StorageSummary implements StorageSummary {
  const _StorageSummary({this.totalBytes = 0, this.usedBytes = 0});
  factory _StorageSummary.fromJson(Map<String, dynamic> json) => _$StorageSummaryFromJson(json);

@override@JsonKey() final  int totalBytes;
@override@JsonKey() final  int usedBytes;

/// Create a copy of StorageSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StorageSummaryCopyWith<_StorageSummary> get copyWith => __$StorageSummaryCopyWithImpl<_StorageSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StorageSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StorageSummary&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalBytes,usedBytes);
}

@override
String toString() {
    return 'StorageSummary(totalBytes: $totalBytes, usedBytes: $usedBytes)';
}


}

/// @nodoc
abstract mixin class _$StorageSummaryCopyWith<$Res> implements $StorageSummaryCopyWith<$Res> {
  factory _$StorageSummaryCopyWith(_StorageSummary value, $Res Function(_StorageSummary) _then) = __$StorageSummaryCopyWithImpl;
@override @useResult
$Res call({
 int totalBytes, int usedBytes
});




}
/// @nodoc
class __$StorageSummaryCopyWithImpl<$Res>
    implements _$StorageSummaryCopyWith<$Res> {
  __$StorageSummaryCopyWithImpl(this._self, this._then);

  final _StorageSummary _self;
  final $Res Function(_StorageSummary) _then;

/// Create a copy of StorageSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalBytes = null,Object? usedBytes = null,}) {
  return _then(_StorageSummary(
totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Hub {

 String get id; String get name; int get apiVersion; String get firmware; String get timezone; Features get features; Limits get limits; String get mode; Internet get internet; Power get power; StorageSummary get storage; int get cameraCount;
/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubCopyWith<Hub> get copyWith => _$HubCopyWithImpl<Hub>(this as Hub, _$identity);

  /// Serializes this Hub to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Hub;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Hub&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.apiVersion, _this.apiVersion) || other.apiVersion == _this.apiVersion)&&(identical(other.firmware, _this.firmware) || other.firmware == _this.firmware)&&(identical(other.timezone, _this.timezone) || other.timezone == _this.timezone)&&(identical(other.features, _this.features) || other.features == _this.features)&&(identical(other.limits, _this.limits) || other.limits == _this.limits)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.internet, _this.internet) || other.internet == _this.internet)&&(identical(other.power, _this.power) || other.power == _this.power)&&(identical(other.storage, _this.storage) || other.storage == _this.storage)&&(identical(other.cameraCount, _this.cameraCount) || other.cameraCount == _this.cameraCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Hub;
  return Object.hash(runtimeType,_this.id,_this.name,_this.apiVersion,_this.firmware,_this.timezone,_this.features,_this.limits,_this.mode,_this.internet,_this.power,_this.storage,_this.cameraCount);
}

@override
String toString() {
  final _this = this as Hub;
  return 'Hub(id: ${_this.id}, name: ${_this.name}, apiVersion: ${_this.apiVersion}, firmware: ${_this.firmware}, timezone: ${_this.timezone}, features: ${_this.features}, limits: ${_this.limits}, mode: ${_this.mode}, internet: ${_this.internet}, power: ${_this.power}, storage: ${_this.storage}, cameraCount: ${_this.cameraCount})';
}


}

/// @nodoc
abstract mixin class $HubCopyWith<$Res>  {
  factory $HubCopyWith(Hub value, $Res Function(Hub) _then) = _$HubCopyWithImpl;
@useResult
$Res call({
 String id, String name, int apiVersion, String firmware, String timezone, Features features, Limits limits, String mode, Internet internet, Power power, StorageSummary storage, int cameraCount
});


$FeaturesCopyWith<$Res> get features;$LimitsCopyWith<$Res> get limits;$InternetCopyWith<$Res> get internet;$PowerCopyWith<$Res> get power;$StorageSummaryCopyWith<$Res> get storage;

}
/// @nodoc
class _$HubCopyWithImpl<$Res>
    implements $HubCopyWith<$Res> {
  _$HubCopyWithImpl(this._self, this._then);

  final Hub _self;
  final $Res Function(Hub) _then;

/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? apiVersion = null,Object? firmware = null,Object? timezone = null,Object? features = null,Object? limits = null,Object? mode = null,Object? internet = null,Object? power = null,Object? storage = null,Object? cameraCount = null,}) {
  return _then(Hub(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as int,firmware: null == firmware ? _self.firmware : firmware // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,features: null == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as Features,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as Limits,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,internet: null == internet ? _self.internet : internet // ignore: cast_nullable_to_non_nullable
as Internet,power: null == power ? _self.power : power // ignore: cast_nullable_to_non_nullable
as Power,storage: null == storage ? _self.storage : storage // ignore: cast_nullable_to_non_nullable
as StorageSummary,cameraCount: null == cameraCount ? _self.cameraCount : cameraCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeaturesCopyWith<$Res> get features {
  
  return $FeaturesCopyWith<$Res>(_self.features, (value) {
    return _then(_self.copyWith(features: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LimitsCopyWith<$Res> get limits {
  
  return $LimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InternetCopyWith<$Res> get internet {
  
  return $InternetCopyWith<$Res>(_self.internet, (value) {
    return _then(_self.copyWith(internet: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PowerCopyWith<$Res> get power {
  
  return $PowerCopyWith<$Res>(_self.power, (value) {
    return _then(_self.copyWith(power: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageSummaryCopyWith<$Res> get storage {
  
  return $StorageSummaryCopyWith<$Res>(_self.storage, (value) {
    return _then(_self.copyWith(storage: value));
  });
}
}


/// Adds pattern-matching-related methods to [Hub].
extension HubPatterns on Hub {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Hub value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Hub() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Hub value)  $default,){
final _that = this;
switch (_that) {
case _Hub():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Hub value)?  $default,){
final _that = this;
switch (_that) {
case _Hub() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int apiVersion,  String firmware,  String timezone,  Features features,  Limits limits,  String mode,  Internet internet,  Power power,  StorageSummary storage,  int cameraCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Hub() when $default != null:
return $default(_that.id,_that.name,_that.apiVersion,_that.firmware,_that.timezone,_that.features,_that.limits,_that.mode,_that.internet,_that.power,_that.storage,_that.cameraCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int apiVersion,  String firmware,  String timezone,  Features features,  Limits limits,  String mode,  Internet internet,  Power power,  StorageSummary storage,  int cameraCount)  $default,) {final _that = this;
switch (_that) {
case _Hub():
return $default(_that.id,_that.name,_that.apiVersion,_that.firmware,_that.timezone,_that.features,_that.limits,_that.mode,_that.internet,_that.power,_that.storage,_that.cameraCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int apiVersion,  String firmware,  String timezone,  Features features,  Limits limits,  String mode,  Internet internet,  Power power,  StorageSummary storage,  int cameraCount)?  $default,) {final _that = this;
switch (_that) {
case _Hub() when $default != null:
return $default(_that.id,_that.name,_that.apiVersion,_that.firmware,_that.timezone,_that.features,_that.limits,_that.mode,_that.internet,_that.power,_that.storage,_that.cameraCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Hub implements Hub {
  const _Hub({required this.id, required this.name, this.apiVersion = 1, this.firmware = '', this.timezone = 'Asia/Kolkata', this.features = const Features(), this.limits = const Limits(), this.mode = 'home', this.internet = const Internet(), this.power = const Power(), this.storage = const StorageSummary(), this.cameraCount = 0});
  factory _Hub.fromJson(Map<String, dynamic> json) => _$HubFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  int apiVersion;
@override@JsonKey() final  String firmware;
@override@JsonKey() final  String timezone;
@override@JsonKey() final  Features features;
@override@JsonKey() final  Limits limits;
@override@JsonKey() final  String mode;
@override@JsonKey() final  Internet internet;
@override@JsonKey() final  Power power;
@override@JsonKey() final  StorageSummary storage;
@override@JsonKey() final  int cameraCount;

/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubCopyWith<_Hub> get copyWith => __$HubCopyWithImpl<_Hub>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HubToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Hub&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.apiVersion, apiVersion) || other.apiVersion == apiVersion)&&(identical(other.firmware, firmware) || other.firmware == firmware)&&(identical(other.timezone, timezone) || other.timezone == timezone)&&(identical(other.features, features) || other.features == features)&&(identical(other.limits, limits) || other.limits == limits)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.internet, internet) || other.internet == internet)&&(identical(other.power, power) || other.power == power)&&(identical(other.storage, storage) || other.storage == storage)&&(identical(other.cameraCount, cameraCount) || other.cameraCount == cameraCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,apiVersion,firmware,timezone,features,limits,mode,internet,power,storage,cameraCount);
}

@override
String toString() {
    return 'Hub(id: $id, name: $name, apiVersion: $apiVersion, firmware: $firmware, timezone: $timezone, features: $features, limits: $limits, mode: $mode, internet: $internet, power: $power, storage: $storage, cameraCount: $cameraCount)';
}


}

/// @nodoc
abstract mixin class _$HubCopyWith<$Res> implements $HubCopyWith<$Res> {
  factory _$HubCopyWith(_Hub value, $Res Function(_Hub) _then) = __$HubCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int apiVersion, String firmware, String timezone, Features features, Limits limits, String mode, Internet internet, Power power, StorageSummary storage, int cameraCount
});


@override $FeaturesCopyWith<$Res> get features;@override $LimitsCopyWith<$Res> get limits;@override $InternetCopyWith<$Res> get internet;@override $PowerCopyWith<$Res> get power;@override $StorageSummaryCopyWith<$Res> get storage;

}
/// @nodoc
class __$HubCopyWithImpl<$Res>
    implements _$HubCopyWith<$Res> {
  __$HubCopyWithImpl(this._self, this._then);

  final _Hub _self;
  final $Res Function(_Hub) _then;

/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? apiVersion = null,Object? firmware = null,Object? timezone = null,Object? features = null,Object? limits = null,Object? mode = null,Object? internet = null,Object? power = null,Object? storage = null,Object? cameraCount = null,}) {
  return _then(_Hub(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,apiVersion: null == apiVersion ? _self.apiVersion : apiVersion // ignore: cast_nullable_to_non_nullable
as int,firmware: null == firmware ? _self.firmware : firmware // ignore: cast_nullable_to_non_nullable
as String,timezone: null == timezone ? _self.timezone : timezone // ignore: cast_nullable_to_non_nullable
as String,features: null == features ? _self.features : features // ignore: cast_nullable_to_non_nullable
as Features,limits: null == limits ? _self.limits : limits // ignore: cast_nullable_to_non_nullable
as Limits,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as String,internet: null == internet ? _self.internet : internet // ignore: cast_nullable_to_non_nullable
as Internet,power: null == power ? _self.power : power // ignore: cast_nullable_to_non_nullable
as Power,storage: null == storage ? _self.storage : storage // ignore: cast_nullable_to_non_nullable
as StorageSummary,cameraCount: null == cameraCount ? _self.cameraCount : cameraCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeaturesCopyWith<$Res> get features {
  
  return $FeaturesCopyWith<$Res>(_self.features, (value) {
    return _then(_self.copyWith(features: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LimitsCopyWith<$Res> get limits {
  
  return $LimitsCopyWith<$Res>(_self.limits, (value) {
    return _then(_self.copyWith(limits: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InternetCopyWith<$Res> get internet {
  
  return $InternetCopyWith<$Res>(_self.internet, (value) {
    return _then(_self.copyWith(internet: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PowerCopyWith<$Res> get power {
  
  return $PowerCopyWith<$Res>(_self.power, (value) {
    return _then(_self.copyWith(power: value));
  });
}/// Create a copy of Hub
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StorageSummaryCopyWith<$Res> get storage {
  
  return $StorageSummaryCopyWith<$Res>(_self.storage, (value) {
    return _then(_self.copyWith(storage: value));
  });
}
}


/// @nodoc
mixin _$Battery {

 bool get onBattery; int get percent;
/// Create a copy of Battery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BatteryCopyWith<Battery> get copyWith => _$BatteryCopyWithImpl<Battery>(this as Battery, _$identity);

  /// Serializes this Battery to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Battery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Battery&&(identical(other.onBattery, _this.onBattery) || other.onBattery == _this.onBattery)&&(identical(other.percent, _this.percent) || other.percent == _this.percent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Battery;
  return Object.hash(runtimeType,_this.onBattery,_this.percent);
}

@override
String toString() {
  final _this = this as Battery;
  return 'Battery(onBattery: ${_this.onBattery}, percent: ${_this.percent})';
}


}

/// @nodoc
abstract mixin class $BatteryCopyWith<$Res>  {
  factory $BatteryCopyWith(Battery value, $Res Function(Battery) _then) = _$BatteryCopyWithImpl;
@useResult
$Res call({
 bool onBattery, int percent
});




}
/// @nodoc
class _$BatteryCopyWithImpl<$Res>
    implements $BatteryCopyWith<$Res> {
  _$BatteryCopyWithImpl(this._self, this._then);

  final Battery _self;
  final $Res Function(Battery) _then;

/// Create a copy of Battery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? onBattery = null,Object? percent = null,}) {
  return _then(Battery(
onBattery: null == onBattery ? _self.onBattery : onBattery // ignore: cast_nullable_to_non_nullable
as bool,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Battery].
extension BatteryPatterns on Battery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Battery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Battery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Battery value)  $default,){
final _that = this;
switch (_that) {
case _Battery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Battery value)?  $default,){
final _that = this;
switch (_that) {
case _Battery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool onBattery,  int percent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Battery() when $default != null:
return $default(_that.onBattery,_that.percent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool onBattery,  int percent)  $default,) {final _that = this;
switch (_that) {
case _Battery():
return $default(_that.onBattery,_that.percent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool onBattery,  int percent)?  $default,) {final _that = this;
switch (_that) {
case _Battery() when $default != null:
return $default(_that.onBattery,_that.percent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Battery implements Battery {
  const _Battery({this.onBattery = false, this.percent = 100});
  factory _Battery.fromJson(Map<String, dynamic> json) => _$BatteryFromJson(json);

@override@JsonKey() final  bool onBattery;
@override@JsonKey() final  int percent;

/// Create a copy of Battery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BatteryCopyWith<_Battery> get copyWith => __$BatteryCopyWithImpl<_Battery>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BatteryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Battery&&(identical(other.onBattery, onBattery) || other.onBattery == onBattery)&&(identical(other.percent, percent) || other.percent == percent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,onBattery,percent);
}

@override
String toString() {
    return 'Battery(onBattery: $onBattery, percent: $percent)';
}


}

/// @nodoc
abstract mixin class _$BatteryCopyWith<$Res> implements $BatteryCopyWith<$Res> {
  factory _$BatteryCopyWith(_Battery value, $Res Function(_Battery) _then) = __$BatteryCopyWithImpl;
@override @useResult
$Res call({
 bool onBattery, int percent
});




}
/// @nodoc
class __$BatteryCopyWithImpl<$Res>
    implements _$BatteryCopyWith<$Res> {
  __$BatteryCopyWithImpl(this._self, this._then);

  final _Battery _self;
  final $Res Function(_Battery) _then;

/// Create a copy of Battery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? onBattery = null,Object? percent = null,}) {
  return _then(_Battery(
onBattery: null == onBattery ? _self.onBattery : onBattery // ignore: cast_nullable_to_non_nullable
as bool,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$WifiLink {

 int get rssi; String get quality;
/// Create a copy of WifiLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WifiLinkCopyWith<WifiLink> get copyWith => _$WifiLinkCopyWithImpl<WifiLink>(this as WifiLink, _$identity);

  /// Serializes this WifiLink to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WifiLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WifiLink&&(identical(other.rssi, _this.rssi) || other.rssi == _this.rssi)&&(identical(other.quality, _this.quality) || other.quality == _this.quality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WifiLink;
  return Object.hash(runtimeType,_this.rssi,_this.quality);
}

@override
String toString() {
  final _this = this as WifiLink;
  return 'WifiLink(rssi: ${_this.rssi}, quality: ${_this.quality})';
}


}

/// @nodoc
abstract mixin class $WifiLinkCopyWith<$Res>  {
  factory $WifiLinkCopyWith(WifiLink value, $Res Function(WifiLink) _then) = _$WifiLinkCopyWithImpl;
@useResult
$Res call({
 int rssi, String quality
});




}
/// @nodoc
class _$WifiLinkCopyWithImpl<$Res>
    implements $WifiLinkCopyWith<$Res> {
  _$WifiLinkCopyWithImpl(this._self, this._then);

  final WifiLink _self;
  final $Res Function(WifiLink) _then;

/// Create a copy of WifiLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rssi = null,Object? quality = null,}) {
  return _then(WifiLink(
rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [WifiLink].
extension WifiLinkPatterns on WifiLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WifiLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WifiLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WifiLink value)  $default,){
final _that = this;
switch (_that) {
case _WifiLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WifiLink value)?  $default,){
final _that = this;
switch (_that) {
case _WifiLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int rssi,  String quality)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WifiLink() when $default != null:
return $default(_that.rssi,_that.quality);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int rssi,  String quality)  $default,) {final _that = this;
switch (_that) {
case _WifiLink():
return $default(_that.rssi,_that.quality);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int rssi,  String quality)?  $default,) {final _that = this;
switch (_that) {
case _WifiLink() when $default != null:
return $default(_that.rssi,_that.quality);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WifiLink implements WifiLink {
  const _WifiLink({this.rssi = 0, this.quality = 'good'});
  factory _WifiLink.fromJson(Map<String, dynamic> json) => _$WifiLinkFromJson(json);

@override@JsonKey() final  int rssi;
@override@JsonKey() final  String quality;

/// Create a copy of WifiLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WifiLinkCopyWith<_WifiLink> get copyWith => __$WifiLinkCopyWithImpl<_WifiLink>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WifiLinkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WifiLink&&(identical(other.rssi, rssi) || other.rssi == rssi)&&(identical(other.quality, quality) || other.quality == quality));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rssi,quality);
}

@override
String toString() {
    return 'WifiLink(rssi: $rssi, quality: $quality)';
}


}

/// @nodoc
abstract mixin class _$WifiLinkCopyWith<$Res> implements $WifiLinkCopyWith<$Res> {
  factory _$WifiLinkCopyWith(_WifiLink value, $Res Function(_WifiLink) _then) = __$WifiLinkCopyWithImpl;
@override @useResult
$Res call({
 int rssi, String quality
});




}
/// @nodoc
class __$WifiLinkCopyWithImpl<$Res>
    implements _$WifiLinkCopyWith<$Res> {
  __$WifiLinkCopyWithImpl(this._self, this._then);

  final _WifiLink _self;
  final $Res Function(_WifiLink) _then;

/// Create a copy of WifiLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rssi = null,Object? quality = null,}) {
  return _then(_WifiLink(
rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Camera {

 String get id; String get name; String get place; String? get placeLabel; String get setupState; String? get setupError; bool get online; DateTime? get lastSeenAt; bool get armed; bool get nightVision;/// Turned off from the app: no video, snapshots, recording or alerts (contract 7.2).
 bool get privacy;/// What the camera's speaker is playing (siren or message), and whether someone talks (7.6a).
 CameraSound? get sound; bool get talking; Battery get battery;@JsonKey(name: 'wifi') WifiLink get wifi; String get firmware; DateTime? get lastSnapshotAt;
/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CameraCopyWith<Camera> get copyWith => _$CameraCopyWithImpl<Camera>(this as Camera, _$identity);

  /// Serializes this Camera to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Camera;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Camera&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.place, _this.place) || other.place == _this.place)&&(identical(other.placeLabel, _this.placeLabel) || other.placeLabel == _this.placeLabel)&&(identical(other.setupState, _this.setupState) || other.setupState == _this.setupState)&&(identical(other.setupError, _this.setupError) || other.setupError == _this.setupError)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&(identical(other.armed, _this.armed) || other.armed == _this.armed)&&(identical(other.nightVision, _this.nightVision) || other.nightVision == _this.nightVision)&&(identical(other.privacy, _this.privacy) || other.privacy == _this.privacy)&&(identical(other.sound, _this.sound) || other.sound == _this.sound)&&(identical(other.talking, _this.talking) || other.talking == _this.talking)&&(identical(other.battery, _this.battery) || other.battery == _this.battery)&&(identical(other.wifi, _this.wifi) || other.wifi == _this.wifi)&&(identical(other.firmware, _this.firmware) || other.firmware == _this.firmware)&&(identical(other.lastSnapshotAt, _this.lastSnapshotAt) || other.lastSnapshotAt == _this.lastSnapshotAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Camera;
  return Object.hash(runtimeType,_this.id,_this.name,_this.place,_this.placeLabel,_this.setupState,_this.setupError,_this.online,_this.lastSeenAt,_this.armed,_this.nightVision,_this.privacy,_this.sound,_this.talking,_this.battery,_this.wifi,_this.firmware,_this.lastSnapshotAt);
}

@override
String toString() {
  final _this = this as Camera;
  return 'Camera(id: ${_this.id}, name: ${_this.name}, place: ${_this.place}, placeLabel: ${_this.placeLabel}, setupState: ${_this.setupState}, setupError: ${_this.setupError}, online: ${_this.online}, lastSeenAt: ${_this.lastSeenAt}, armed: ${_this.armed}, nightVision: ${_this.nightVision}, privacy: ${_this.privacy}, sound: ${_this.sound}, talking: ${_this.talking}, battery: ${_this.battery}, wifi: ${_this.wifi}, firmware: ${_this.firmware}, lastSnapshotAt: ${_this.lastSnapshotAt})';
}


}

/// @nodoc
abstract mixin class $CameraCopyWith<$Res>  {
  factory $CameraCopyWith(Camera value, $Res Function(Camera) _then) = _$CameraCopyWithImpl;
@useResult
$Res call({
 String id, String name, String place, String? placeLabel, String setupState, String? setupError, bool online, DateTime? lastSeenAt, bool armed, bool nightVision, bool privacy, CameraSound? sound, bool talking, Battery battery,@JsonKey(name: 'wifi') WifiLink wifi, String firmware, DateTime? lastSnapshotAt
});


$CameraSoundCopyWith<$Res>? get sound;$BatteryCopyWith<$Res> get battery;$WifiLinkCopyWith<$Res> get wifi;

}
/// @nodoc
class _$CameraCopyWithImpl<$Res>
    implements $CameraCopyWith<$Res> {
  _$CameraCopyWithImpl(this._self, this._then);

  final Camera _self;
  final $Res Function(Camera) _then;

/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? place = null,Object? placeLabel = freezed,Object? setupState = null,Object? setupError = freezed,Object? online = null,Object? lastSeenAt = freezed,Object? armed = null,Object? nightVision = null,Object? privacy = null,Object? sound = freezed,Object? talking = null,Object? battery = null,Object? wifi = null,Object? firmware = null,Object? lastSnapshotAt = freezed,}) {
  return _then(Camera(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,placeLabel: freezed == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as String?,setupState: null == setupState ? _self.setupState : setupState // ignore: cast_nullable_to_non_nullable
as String,setupError: freezed == setupError ? _self.setupError : setupError // ignore: cast_nullable_to_non_nullable
as String?,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,armed: null == armed ? _self.armed : armed // ignore: cast_nullable_to_non_nullable
as bool,nightVision: null == nightVision ? _self.nightVision : nightVision // ignore: cast_nullable_to_non_nullable
as bool,privacy: null == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as bool,sound: freezed == sound ? _self.sound : sound // ignore: cast_nullable_to_non_nullable
as CameraSound?,talking: null == talking ? _self.talking : talking // ignore: cast_nullable_to_non_nullable
as bool,battery: null == battery ? _self.battery : battery // ignore: cast_nullable_to_non_nullable
as Battery,wifi: null == wifi ? _self.wifi : wifi // ignore: cast_nullable_to_non_nullable
as WifiLink,firmware: null == firmware ? _self.firmware : firmware // ignore: cast_nullable_to_non_nullable
as String,lastSnapshotAt: freezed == lastSnapshotAt ? _self.lastSnapshotAt : lastSnapshotAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CameraSoundCopyWith<$Res>? get sound {
    if (_self.sound == null) {
    return null;
  }

  return $CameraSoundCopyWith<$Res>(_self.sound!, (value) {
    return _then(_self.copyWith(sound: value));
  });
}/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BatteryCopyWith<$Res> get battery {
  
  return $BatteryCopyWith<$Res>(_self.battery, (value) {
    return _then(_self.copyWith(battery: value));
  });
}/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WifiLinkCopyWith<$Res> get wifi {
  
  return $WifiLinkCopyWith<$Res>(_self.wifi, (value) {
    return _then(_self.copyWith(wifi: value));
  });
}
}


/// Adds pattern-matching-related methods to [Camera].
extension CameraPatterns on Camera {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Camera value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Camera() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Camera value)  $default,){
final _that = this;
switch (_that) {
case _Camera():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Camera value)?  $default,){
final _that = this;
switch (_that) {
case _Camera() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String place,  String? placeLabel,  String setupState,  String? setupError,  bool online,  DateTime? lastSeenAt,  bool armed,  bool nightVision,  bool privacy,  CameraSound? sound,  bool talking,  Battery battery, @JsonKey(name: 'wifi')  WifiLink wifi,  String firmware,  DateTime? lastSnapshotAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Camera() when $default != null:
return $default(_that.id,_that.name,_that.place,_that.placeLabel,_that.setupState,_that.setupError,_that.online,_that.lastSeenAt,_that.armed,_that.nightVision,_that.privacy,_that.sound,_that.talking,_that.battery,_that.wifi,_that.firmware,_that.lastSnapshotAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String place,  String? placeLabel,  String setupState,  String? setupError,  bool online,  DateTime? lastSeenAt,  bool armed,  bool nightVision,  bool privacy,  CameraSound? sound,  bool talking,  Battery battery, @JsonKey(name: 'wifi')  WifiLink wifi,  String firmware,  DateTime? lastSnapshotAt)  $default,) {final _that = this;
switch (_that) {
case _Camera():
return $default(_that.id,_that.name,_that.place,_that.placeLabel,_that.setupState,_that.setupError,_that.online,_that.lastSeenAt,_that.armed,_that.nightVision,_that.privacy,_that.sound,_that.talking,_that.battery,_that.wifi,_that.firmware,_that.lastSnapshotAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String place,  String? placeLabel,  String setupState,  String? setupError,  bool online,  DateTime? lastSeenAt,  bool armed,  bool nightVision,  bool privacy,  CameraSound? sound,  bool talking,  Battery battery, @JsonKey(name: 'wifi')  WifiLink wifi,  String firmware,  DateTime? lastSnapshotAt)?  $default,) {final _that = this;
switch (_that) {
case _Camera() when $default != null:
return $default(_that.id,_that.name,_that.place,_that.placeLabel,_that.setupState,_that.setupError,_that.online,_that.lastSeenAt,_that.armed,_that.nightVision,_that.privacy,_that.sound,_that.talking,_that.battery,_that.wifi,_that.firmware,_that.lastSnapshotAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Camera implements Camera {
  const _Camera({required this.id, required this.name, this.place = 'custom', this.placeLabel, this.setupState = 'online', this.setupError, this.online = false, this.lastSeenAt, this.armed = false, this.nightVision = false, this.privacy = false, this.sound, this.talking = false, this.battery = const Battery(), @JsonKey(name: 'wifi') this.wifi = const WifiLink(), this.firmware = '', this.lastSnapshotAt});
  factory _Camera.fromJson(Map<String, dynamic> json) => _$CameraFromJson(json);

@override final  String id;
@override final  String name;
@override@JsonKey() final  String place;
@override final  String? placeLabel;
@override@JsonKey() final  String setupState;
@override final  String? setupError;
@override@JsonKey() final  bool online;
@override final  DateTime? lastSeenAt;
@override@JsonKey() final  bool armed;
@override@JsonKey() final  bool nightVision;
/// Turned off from the app: no video, snapshots, recording or alerts (contract 7.2).
@override@JsonKey() final  bool privacy;
/// What the camera's speaker is playing (siren or message), and whether someone talks (7.6a).
@override final  CameraSound? sound;
@override@JsonKey() final  bool talking;
@override@JsonKey() final  Battery battery;
@override@JsonKey(name: 'wifi') final  WifiLink wifi;
@override@JsonKey() final  String firmware;
@override final  DateTime? lastSnapshotAt;

/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CameraCopyWith<_Camera> get copyWith => __$CameraCopyWithImpl<_Camera>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CameraToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Camera&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.place, place) || other.place == place)&&(identical(other.placeLabel, placeLabel) || other.placeLabel == placeLabel)&&(identical(other.setupState, setupState) || other.setupState == setupState)&&(identical(other.setupError, setupError) || other.setupError == setupError)&&(identical(other.online, online) || other.online == online)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.armed, armed) || other.armed == armed)&&(identical(other.nightVision, nightVision) || other.nightVision == nightVision)&&(identical(other.privacy, privacy) || other.privacy == privacy)&&(identical(other.sound, sound) || other.sound == sound)&&(identical(other.talking, talking) || other.talking == talking)&&(identical(other.battery, battery) || other.battery == battery)&&(identical(other.wifi, wifi) || other.wifi == wifi)&&(identical(other.firmware, firmware) || other.firmware == firmware)&&(identical(other.lastSnapshotAt, lastSnapshotAt) || other.lastSnapshotAt == lastSnapshotAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,place,placeLabel,setupState,setupError,online,lastSeenAt,armed,nightVision,privacy,sound,talking,battery,wifi,firmware,lastSnapshotAt);
}

@override
String toString() {
    return 'Camera(id: $id, name: $name, place: $place, placeLabel: $placeLabel, setupState: $setupState, setupError: $setupError, online: $online, lastSeenAt: $lastSeenAt, armed: $armed, nightVision: $nightVision, privacy: $privacy, sound: $sound, talking: $talking, battery: $battery, wifi: $wifi, firmware: $firmware, lastSnapshotAt: $lastSnapshotAt)';
}


}

/// @nodoc
abstract mixin class _$CameraCopyWith<$Res> implements $CameraCopyWith<$Res> {
  factory _$CameraCopyWith(_Camera value, $Res Function(_Camera) _then) = __$CameraCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String place, String? placeLabel, String setupState, String? setupError, bool online, DateTime? lastSeenAt, bool armed, bool nightVision, bool privacy, CameraSound? sound, bool talking, Battery battery,@JsonKey(name: 'wifi') WifiLink wifi, String firmware, DateTime? lastSnapshotAt
});


@override $CameraSoundCopyWith<$Res>? get sound;@override $BatteryCopyWith<$Res> get battery;@override $WifiLinkCopyWith<$Res> get wifi;

}
/// @nodoc
class __$CameraCopyWithImpl<$Res>
    implements _$CameraCopyWith<$Res> {
  __$CameraCopyWithImpl(this._self, this._then);

  final _Camera _self;
  final $Res Function(_Camera) _then;

/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? place = null,Object? placeLabel = freezed,Object? setupState = null,Object? setupError = freezed,Object? online = null,Object? lastSeenAt = freezed,Object? armed = null,Object? nightVision = null,Object? privacy = null,Object? sound = freezed,Object? talking = null,Object? battery = null,Object? wifi = null,Object? firmware = null,Object? lastSnapshotAt = freezed,}) {
  return _then(_Camera(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,place: null == place ? _self.place : place // ignore: cast_nullable_to_non_nullable
as String,placeLabel: freezed == placeLabel ? _self.placeLabel : placeLabel // ignore: cast_nullable_to_non_nullable
as String?,setupState: null == setupState ? _self.setupState : setupState // ignore: cast_nullable_to_non_nullable
as String,setupError: freezed == setupError ? _self.setupError : setupError // ignore: cast_nullable_to_non_nullable
as String?,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,armed: null == armed ? _self.armed : armed // ignore: cast_nullable_to_non_nullable
as bool,nightVision: null == nightVision ? _self.nightVision : nightVision // ignore: cast_nullable_to_non_nullable
as bool,privacy: null == privacy ? _self.privacy : privacy // ignore: cast_nullable_to_non_nullable
as bool,sound: freezed == sound ? _self.sound : sound // ignore: cast_nullable_to_non_nullable
as CameraSound?,talking: null == talking ? _self.talking : talking // ignore: cast_nullable_to_non_nullable
as bool,battery: null == battery ? _self.battery : battery // ignore: cast_nullable_to_non_nullable
as Battery,wifi: null == wifi ? _self.wifi : wifi // ignore: cast_nullable_to_non_nullable
as WifiLink,firmware: null == firmware ? _self.firmware : firmware // ignore: cast_nullable_to_non_nullable
as String,lastSnapshotAt: freezed == lastSnapshotAt ? _self.lastSnapshotAt : lastSnapshotAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CameraSoundCopyWith<$Res>? get sound {
    if (_self.sound == null) {
    return null;
  }

  return $CameraSoundCopyWith<$Res>(_self.sound!, (value) {
    return _then(_self.copyWith(sound: value));
  });
}/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BatteryCopyWith<$Res> get battery {
  
  return $BatteryCopyWith<$Res>(_self.battery, (value) {
    return _then(_self.copyWith(battery: value));
  });
}/// Create a copy of Camera
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WifiLinkCopyWith<$Res> get wifi {
  
  return $WifiLinkCopyWith<$Res>(_self.wifi, (value) {
    return _then(_self.copyWith(wifi: value));
  });
}
}


/// @nodoc
mixin _$CameraSound {

 String get sound; String? get messageId; DateTime get until; String? get startedBy;
/// Create a copy of CameraSound
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CameraSoundCopyWith<CameraSound> get copyWith => _$CameraSoundCopyWithImpl<CameraSound>(this as CameraSound, _$identity);

  /// Serializes this CameraSound to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CameraSound;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CameraSound&&(identical(other.sound, _this.sound) || other.sound == _this.sound)&&(identical(other.messageId, _this.messageId) || other.messageId == _this.messageId)&&(identical(other.until, _this.until) || other.until == _this.until)&&(identical(other.startedBy, _this.startedBy) || other.startedBy == _this.startedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CameraSound;
  return Object.hash(runtimeType,_this.sound,_this.messageId,_this.until,_this.startedBy);
}

@override
String toString() {
  final _this = this as CameraSound;
  return 'CameraSound(sound: ${_this.sound}, messageId: ${_this.messageId}, until: ${_this.until}, startedBy: ${_this.startedBy})';
}


}

/// @nodoc
abstract mixin class $CameraSoundCopyWith<$Res>  {
  factory $CameraSoundCopyWith(CameraSound value, $Res Function(CameraSound) _then) = _$CameraSoundCopyWithImpl;
@useResult
$Res call({
 String sound, String? messageId, DateTime until, String? startedBy
});




}
/// @nodoc
class _$CameraSoundCopyWithImpl<$Res>
    implements $CameraSoundCopyWith<$Res> {
  _$CameraSoundCopyWithImpl(this._self, this._then);

  final CameraSound _self;
  final $Res Function(CameraSound) _then;

/// Create a copy of CameraSound
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sound = null,Object? messageId = freezed,Object? until = null,Object? startedBy = freezed,}) {
  return _then(CameraSound(
sound: null == sound ? _self.sound : sound // ignore: cast_nullable_to_non_nullable
as String,messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String?,until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime,startedBy: freezed == startedBy ? _self.startedBy : startedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CameraSound].
extension CameraSoundPatterns on CameraSound {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CameraSound value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CameraSound() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CameraSound value)  $default,){
final _that = this;
switch (_that) {
case _CameraSound():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CameraSound value)?  $default,){
final _that = this;
switch (_that) {
case _CameraSound() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sound,  String? messageId,  DateTime until,  String? startedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CameraSound() when $default != null:
return $default(_that.sound,_that.messageId,_that.until,_that.startedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sound,  String? messageId,  DateTime until,  String? startedBy)  $default,) {final _that = this;
switch (_that) {
case _CameraSound():
return $default(_that.sound,_that.messageId,_that.until,_that.startedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sound,  String? messageId,  DateTime until,  String? startedBy)?  $default,) {final _that = this;
switch (_that) {
case _CameraSound() when $default != null:
return $default(_that.sound,_that.messageId,_that.until,_that.startedBy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CameraSound implements CameraSound {
  const _CameraSound({required this.sound, this.messageId, required this.until, this.startedBy});
  factory _CameraSound.fromJson(Map<String, dynamic> json) => _$CameraSoundFromJson(json);

@override final  String sound;
@override final  String? messageId;
@override final  DateTime until;
@override final  String? startedBy;

/// Create a copy of CameraSound
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CameraSoundCopyWith<_CameraSound> get copyWith => __$CameraSoundCopyWithImpl<_CameraSound>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CameraSoundToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CameraSound&&(identical(other.sound, sound) || other.sound == sound)&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.until, until) || other.until == until)&&(identical(other.startedBy, startedBy) || other.startedBy == startedBy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sound,messageId,until,startedBy);
}

@override
String toString() {
    return 'CameraSound(sound: $sound, messageId: $messageId, until: $until, startedBy: $startedBy)';
}


}

/// @nodoc
abstract mixin class _$CameraSoundCopyWith<$Res> implements $CameraSoundCopyWith<$Res> {
  factory _$CameraSoundCopyWith(_CameraSound value, $Res Function(_CameraSound) _then) = __$CameraSoundCopyWithImpl;
@override @useResult
$Res call({
 String sound, String? messageId, DateTime until, String? startedBy
});




}
/// @nodoc
class __$CameraSoundCopyWithImpl<$Res>
    implements _$CameraSoundCopyWith<$Res> {
  __$CameraSoundCopyWithImpl(this._self, this._then);

  final _CameraSound _self;
  final $Res Function(_CameraSound) _then;

/// Create a copy of CameraSound
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sound = null,Object? messageId = freezed,Object? until = null,Object? startedBy = freezed,}) {
  return _then(_CameraSound(
sound: null == sound ? _self.sound : sound // ignore: cast_nullable_to_non_nullable
as String,messageId: freezed == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String?,until: null == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime,startedBy: freezed == startedBy ? _self.startedBy : startedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$BackupSettings {

 bool get enabled; bool get full; int get clips; int get usedBytes; int get limitBytes;
/// Create a copy of BackupSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupSettingsCopyWith<BackupSettings> get copyWith => _$BackupSettingsCopyWithImpl<BackupSettings>(this as BackupSettings, _$identity);

  /// Serializes this BackupSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BackupSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupSettings&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.full, _this.full) || other.full == _this.full)&&(identical(other.clips, _this.clips) || other.clips == _this.clips)&&(identical(other.usedBytes, _this.usedBytes) || other.usedBytes == _this.usedBytes)&&(identical(other.limitBytes, _this.limitBytes) || other.limitBytes == _this.limitBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BackupSettings;
  return Object.hash(runtimeType,_this.enabled,_this.full,_this.clips,_this.usedBytes,_this.limitBytes);
}

@override
String toString() {
  final _this = this as BackupSettings;
  return 'BackupSettings(enabled: ${_this.enabled}, full: ${_this.full}, clips: ${_this.clips}, usedBytes: ${_this.usedBytes}, limitBytes: ${_this.limitBytes})';
}


}

/// @nodoc
abstract mixin class $BackupSettingsCopyWith<$Res>  {
  factory $BackupSettingsCopyWith(BackupSettings value, $Res Function(BackupSettings) _then) = _$BackupSettingsCopyWithImpl;
@useResult
$Res call({
 bool enabled, bool full, int clips, int usedBytes, int limitBytes
});




}
/// @nodoc
class _$BackupSettingsCopyWithImpl<$Res>
    implements $BackupSettingsCopyWith<$Res> {
  _$BackupSettingsCopyWithImpl(this._self, this._then);

  final BackupSettings _self;
  final $Res Function(BackupSettings) _then;

/// Create a copy of BackupSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? full = null,Object? clips = null,Object? usedBytes = null,Object? limitBytes = null,}) {
  return _then(BackupSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,full: null == full ? _self.full : full // ignore: cast_nullable_to_non_nullable
as bool,clips: null == clips ? _self.clips : clips // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,limitBytes: null == limitBytes ? _self.limitBytes : limitBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupSettings].
extension BackupSettingsPatterns on BackupSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupSettings value)  $default,){
final _that = this;
switch (_that) {
case _BackupSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupSettings value)?  $default,){
final _that = this;
switch (_that) {
case _BackupSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  bool full,  int clips,  int usedBytes,  int limitBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupSettings() when $default != null:
return $default(_that.enabled,_that.full,_that.clips,_that.usedBytes,_that.limitBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  bool full,  int clips,  int usedBytes,  int limitBytes)  $default,) {final _that = this;
switch (_that) {
case _BackupSettings():
return $default(_that.enabled,_that.full,_that.clips,_that.usedBytes,_that.limitBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  bool full,  int clips,  int usedBytes,  int limitBytes)?  $default,) {final _that = this;
switch (_that) {
case _BackupSettings() when $default != null:
return $default(_that.enabled,_that.full,_that.clips,_that.usedBytes,_that.limitBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupSettings implements BackupSettings {
  const _BackupSettings({this.enabled = false, this.full = false, this.clips = 0, this.usedBytes = 0, this.limitBytes = 1073741824});
  factory _BackupSettings.fromJson(Map<String, dynamic> json) => _$BackupSettingsFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  bool full;
@override@JsonKey() final  int clips;
@override@JsonKey() final  int usedBytes;
@override@JsonKey() final  int limitBytes;

/// Create a copy of BackupSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupSettingsCopyWith<_BackupSettings> get copyWith => __$BackupSettingsCopyWithImpl<_BackupSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupSettings&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.full, full) || other.full == full)&&(identical(other.clips, clips) || other.clips == clips)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes)&&(identical(other.limitBytes, limitBytes) || other.limitBytes == limitBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,full,clips,usedBytes,limitBytes);
}

@override
String toString() {
    return 'BackupSettings(enabled: $enabled, full: $full, clips: $clips, usedBytes: $usedBytes, limitBytes: $limitBytes)';
}


}

/// @nodoc
abstract mixin class _$BackupSettingsCopyWith<$Res> implements $BackupSettingsCopyWith<$Res> {
  factory _$BackupSettingsCopyWith(_BackupSettings value, $Res Function(_BackupSettings) _then) = __$BackupSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, bool full, int clips, int usedBytes, int limitBytes
});




}
/// @nodoc
class __$BackupSettingsCopyWithImpl<$Res>
    implements _$BackupSettingsCopyWith<$Res> {
  __$BackupSettingsCopyWithImpl(this._self, this._then);

  final _BackupSettings _self;
  final $Res Function(_BackupSettings) _then;

/// Create a copy of BackupSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? full = null,Object? clips = null,Object? usedBytes = null,Object? limitBytes = null,}) {
  return _then(_BackupSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,full: null == full ? _self.full : full // ignore: cast_nullable_to_non_nullable
as bool,clips: null == clips ? _self.clips : clips // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,limitBytes: null == limitBytes ? _self.limitBytes : limitBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$CloudClip {

 String get id; String get eventId; String get keyId; int get sizeBytes; DateTime get startedAt;
/// Create a copy of CloudClip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CloudClipCopyWith<CloudClip> get copyWith => _$CloudClipCopyWithImpl<CloudClip>(this as CloudClip, _$identity);

  /// Serializes this CloudClip to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CloudClip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CloudClip&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.keyId, _this.keyId) || other.keyId == _this.keyId)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CloudClip;
  return Object.hash(runtimeType,_this.id,_this.eventId,_this.keyId,_this.sizeBytes,_this.startedAt);
}

@override
String toString() {
  final _this = this as CloudClip;
  return 'CloudClip(id: ${_this.id}, eventId: ${_this.eventId}, keyId: ${_this.keyId}, sizeBytes: ${_this.sizeBytes}, startedAt: ${_this.startedAt})';
}


}

/// @nodoc
abstract mixin class $CloudClipCopyWith<$Res>  {
  factory $CloudClipCopyWith(CloudClip value, $Res Function(CloudClip) _then) = _$CloudClipCopyWithImpl;
@useResult
$Res call({
 String id, String eventId, String keyId, int sizeBytes, DateTime startedAt
});




}
/// @nodoc
class _$CloudClipCopyWithImpl<$Res>
    implements $CloudClipCopyWith<$Res> {
  _$CloudClipCopyWithImpl(this._self, this._then);

  final CloudClip _self;
  final $Res Function(CloudClip) _then;

/// Create a copy of CloudClip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventId = null,Object? keyId = null,Object? sizeBytes = null,Object? startedAt = null,}) {
  return _then(CloudClip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CloudClip].
extension CloudClipPatterns on CloudClip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CloudClip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CloudClip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CloudClip value)  $default,){
final _that = this;
switch (_that) {
case _CloudClip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CloudClip value)?  $default,){
final _that = this;
switch (_that) {
case _CloudClip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String eventId,  String keyId,  int sizeBytes,  DateTime startedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CloudClip() when $default != null:
return $default(_that.id,_that.eventId,_that.keyId,_that.sizeBytes,_that.startedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String eventId,  String keyId,  int sizeBytes,  DateTime startedAt)  $default,) {final _that = this;
switch (_that) {
case _CloudClip():
return $default(_that.id,_that.eventId,_that.keyId,_that.sizeBytes,_that.startedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String eventId,  String keyId,  int sizeBytes,  DateTime startedAt)?  $default,) {final _that = this;
switch (_that) {
case _CloudClip() when $default != null:
return $default(_that.id,_that.eventId,_that.keyId,_that.sizeBytes,_that.startedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CloudClip implements CloudClip {
  const _CloudClip({required this.id, required this.eventId, required this.keyId, this.sizeBytes = 0, required this.startedAt});
  factory _CloudClip.fromJson(Map<String, dynamic> json) => _$CloudClipFromJson(json);

@override final  String id;
@override final  String eventId;
@override final  String keyId;
@override@JsonKey() final  int sizeBytes;
@override final  DateTime startedAt;

/// Create a copy of CloudClip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CloudClipCopyWith<_CloudClip> get copyWith => __$CloudClipCopyWithImpl<_CloudClip>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CloudClipToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CloudClip&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.keyId, keyId) || other.keyId == keyId)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,eventId,keyId,sizeBytes,startedAt);
}

@override
String toString() {
    return 'CloudClip(id: $id, eventId: $eventId, keyId: $keyId, sizeBytes: $sizeBytes, startedAt: $startedAt)';
}


}

/// @nodoc
abstract mixin class _$CloudClipCopyWith<$Res> implements $CloudClipCopyWith<$Res> {
  factory _$CloudClipCopyWith(_CloudClip value, $Res Function(_CloudClip) _then) = __$CloudClipCopyWithImpl;
@override @useResult
$Res call({
 String id, String eventId, String keyId, int sizeBytes, DateTime startedAt
});




}
/// @nodoc
class __$CloudClipCopyWithImpl<$Res>
    implements _$CloudClipCopyWith<$Res> {
  __$CloudClipCopyWithImpl(this._self, this._then);

  final _CloudClip _self;
  final $Res Function(_CloudClip) _then;

/// Create a copy of CloudClip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventId = null,Object? keyId = null,Object? sizeBytes = null,Object? startedAt = null,}) {
  return _then(_CloudClip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,keyId: null == keyId ? _self.keyId : keyId // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$AutoArm {

 bool get enabled; bool get disarmOnArrival; int get confirmationsLeft; int get phones;
/// Create a copy of AutoArm
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoArmCopyWith<AutoArm> get copyWith => _$AutoArmCopyWithImpl<AutoArm>(this as AutoArm, _$identity);

  /// Serializes this AutoArm to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AutoArm;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoArm&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.disarmOnArrival, _this.disarmOnArrival) || other.disarmOnArrival == _this.disarmOnArrival)&&(identical(other.confirmationsLeft, _this.confirmationsLeft) || other.confirmationsLeft == _this.confirmationsLeft)&&(identical(other.phones, _this.phones) || other.phones == _this.phones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AutoArm;
  return Object.hash(runtimeType,_this.enabled,_this.disarmOnArrival,_this.confirmationsLeft,_this.phones);
}

@override
String toString() {
  final _this = this as AutoArm;
  return 'AutoArm(enabled: ${_this.enabled}, disarmOnArrival: ${_this.disarmOnArrival}, confirmationsLeft: ${_this.confirmationsLeft}, phones: ${_this.phones})';
}


}

/// @nodoc
abstract mixin class $AutoArmCopyWith<$Res>  {
  factory $AutoArmCopyWith(AutoArm value, $Res Function(AutoArm) _then) = _$AutoArmCopyWithImpl;
@useResult
$Res call({
 bool enabled, bool disarmOnArrival, int confirmationsLeft, int phones
});




}
/// @nodoc
class _$AutoArmCopyWithImpl<$Res>
    implements $AutoArmCopyWith<$Res> {
  _$AutoArmCopyWithImpl(this._self, this._then);

  final AutoArm _self;
  final $Res Function(AutoArm) _then;

/// Create a copy of AutoArm
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? disarmOnArrival = null,Object? confirmationsLeft = null,Object? phones = null,}) {
  return _then(AutoArm(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,disarmOnArrival: null == disarmOnArrival ? _self.disarmOnArrival : disarmOnArrival // ignore: cast_nullable_to_non_nullable
as bool,confirmationsLeft: null == confirmationsLeft ? _self.confirmationsLeft : confirmationsLeft // ignore: cast_nullable_to_non_nullable
as int,phones: null == phones ? _self.phones : phones // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AutoArm].
extension AutoArmPatterns on AutoArm {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutoArm value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutoArm() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutoArm value)  $default,){
final _that = this;
switch (_that) {
case _AutoArm():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutoArm value)?  $default,){
final _that = this;
switch (_that) {
case _AutoArm() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  bool disarmOnArrival,  int confirmationsLeft,  int phones)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutoArm() when $default != null:
return $default(_that.enabled,_that.disarmOnArrival,_that.confirmationsLeft,_that.phones);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  bool disarmOnArrival,  int confirmationsLeft,  int phones)  $default,) {final _that = this;
switch (_that) {
case _AutoArm():
return $default(_that.enabled,_that.disarmOnArrival,_that.confirmationsLeft,_that.phones);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  bool disarmOnArrival,  int confirmationsLeft,  int phones)?  $default,) {final _that = this;
switch (_that) {
case _AutoArm() when $default != null:
return $default(_that.enabled,_that.disarmOnArrival,_that.confirmationsLeft,_that.phones);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AutoArm implements AutoArm {
  const _AutoArm({this.enabled = false, this.disarmOnArrival = false, this.confirmationsLeft = 3, this.phones = 0});
  factory _AutoArm.fromJson(Map<String, dynamic> json) => _$AutoArmFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  bool disarmOnArrival;
@override@JsonKey() final  int confirmationsLeft;
@override@JsonKey() final  int phones;

/// Create a copy of AutoArm
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutoArmCopyWith<_AutoArm> get copyWith => __$AutoArmCopyWithImpl<_AutoArm>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AutoArmToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoArm&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.disarmOnArrival, disarmOnArrival) || other.disarmOnArrival == disarmOnArrival)&&(identical(other.confirmationsLeft, confirmationsLeft) || other.confirmationsLeft == confirmationsLeft)&&(identical(other.phones, phones) || other.phones == phones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,disarmOnArrival,confirmationsLeft,phones);
}

@override
String toString() {
    return 'AutoArm(enabled: $enabled, disarmOnArrival: $disarmOnArrival, confirmationsLeft: $confirmationsLeft, phones: $phones)';
}


}

/// @nodoc
abstract mixin class _$AutoArmCopyWith<$Res> implements $AutoArmCopyWith<$Res> {
  factory _$AutoArmCopyWith(_AutoArm value, $Res Function(_AutoArm) _then) = __$AutoArmCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, bool disarmOnArrival, int confirmationsLeft, int phones
});




}
/// @nodoc
class __$AutoArmCopyWithImpl<$Res>
    implements _$AutoArmCopyWith<$Res> {
  __$AutoArmCopyWithImpl(this._self, this._then);

  final _AutoArm _self;
  final $Res Function(_AutoArm) _then;

/// Create a copy of AutoArm
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? disarmOnArrival = null,Object? confirmationsLeft = null,Object? phones = null,}) {
  return _then(_AutoArm(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,disarmOnArrival: null == disarmOnArrival ? _self.disarmOnArrival : disarmOnArrival // ignore: cast_nullable_to_non_nullable
as bool,confirmationsLeft: null == confirmationsLeft ? _self.confirmationsLeft : confirmationsLeft // ignore: cast_nullable_to_non_nullable
as int,phones: null == phones ? _self.phones : phones // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SmsNumber {

 String get name; String get phone;
/// Create a copy of SmsNumber
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmsNumberCopyWith<SmsNumber> get copyWith => _$SmsNumberCopyWithImpl<SmsNumber>(this as SmsNumber, _$identity);

  /// Serializes this SmsNumber to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SmsNumber;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SmsNumber&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SmsNumber;
  return Object.hash(runtimeType,_this.name,_this.phone);
}

@override
String toString() {
  final _this = this as SmsNumber;
  return 'SmsNumber(name: ${_this.name}, phone: ${_this.phone})';
}


}

/// @nodoc
abstract mixin class $SmsNumberCopyWith<$Res>  {
  factory $SmsNumberCopyWith(SmsNumber value, $Res Function(SmsNumber) _then) = _$SmsNumberCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$SmsNumberCopyWithImpl<$Res>
    implements $SmsNumberCopyWith<$Res> {
  _$SmsNumberCopyWithImpl(this._self, this._then);

  final SmsNumber _self;
  final $Res Function(SmsNumber) _then;

/// Create a copy of SmsNumber
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(SmsNumber(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SmsNumber].
extension SmsNumberPatterns on SmsNumber {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SmsNumber value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SmsNumber() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SmsNumber value)  $default,){
final _that = this;
switch (_that) {
case _SmsNumber():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SmsNumber value)?  $default,){
final _that = this;
switch (_that) {
case _SmsNumber() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SmsNumber() when $default != null:
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone)  $default,) {final _that = this;
switch (_that) {
case _SmsNumber():
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone)?  $default,) {final _that = this;
switch (_that) {
case _SmsNumber() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SmsNumber implements SmsNumber {
  const _SmsNumber({this.name = '', required this.phone});
  factory _SmsNumber.fromJson(Map<String, dynamic> json) => _$SmsNumberFromJson(json);

@override@JsonKey() final  String name;
@override final  String phone;

/// Create a copy of SmsNumber
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SmsNumberCopyWith<_SmsNumber> get copyWith => __$SmsNumberCopyWithImpl<_SmsNumber>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SmsNumberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SmsNumber&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phone);
}

@override
String toString() {
    return 'SmsNumber(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$SmsNumberCopyWith<$Res> implements $SmsNumberCopyWith<$Res> {
  factory _$SmsNumberCopyWith(_SmsNumber value, $Res Function(_SmsNumber) _then) = __$SmsNumberCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$SmsNumberCopyWithImpl<$Res>
    implements _$SmsNumberCopyWith<$Res> {
  __$SmsNumberCopyWithImpl(this._self, this._then);

  final _SmsNumber _self;
  final $Res Function(_SmsNumber) _then;

/// Create a copy of SmsNumber
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_SmsNumber(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$SmsSettings {

 bool get enabled; List<SmsNumber> get numbers; int get dailyCap; int get sentToday;
/// Create a copy of SmsSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SmsSettingsCopyWith<SmsSettings> get copyWith => _$SmsSettingsCopyWithImpl<SmsSettings>(this as SmsSettings, _$identity);

  /// Serializes this SmsSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SmsSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SmsSettings&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.numbers, _this.numbers)&&(identical(other.dailyCap, _this.dailyCap) || other.dailyCap == _this.dailyCap)&&(identical(other.sentToday, _this.sentToday) || other.sentToday == _this.sentToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SmsSettings;
  return Object.hash(runtimeType,_this.enabled,const DeepCollectionEquality().hash(_this.numbers),_this.dailyCap,_this.sentToday);
}

@override
String toString() {
  final _this = this as SmsSettings;
  return 'SmsSettings(enabled: ${_this.enabled}, numbers: ${_this.numbers}, dailyCap: ${_this.dailyCap}, sentToday: ${_this.sentToday})';
}


}

/// @nodoc
abstract mixin class $SmsSettingsCopyWith<$Res>  {
  factory $SmsSettingsCopyWith(SmsSettings value, $Res Function(SmsSettings) _then) = _$SmsSettingsCopyWithImpl;
@useResult
$Res call({
 bool enabled, List<SmsNumber> numbers, int dailyCap, int sentToday
});




}
/// @nodoc
class _$SmsSettingsCopyWithImpl<$Res>
    implements $SmsSettingsCopyWith<$Res> {
  _$SmsSettingsCopyWithImpl(this._self, this._then);

  final SmsSettings _self;
  final $Res Function(SmsSettings) _then;

/// Create a copy of SmsSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? numbers = null,Object? dailyCap = null,Object? sentToday = null,}) {
  return _then(SmsSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,numbers: null == numbers ? _self.numbers : numbers // ignore: cast_nullable_to_non_nullable
as List<SmsNumber>,dailyCap: null == dailyCap ? _self.dailyCap : dailyCap // ignore: cast_nullable_to_non_nullable
as int,sentToday: null == sentToday ? _self.sentToday : sentToday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SmsSettings].
extension SmsSettingsPatterns on SmsSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SmsSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SmsSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SmsSettings value)  $default,){
final _that = this;
switch (_that) {
case _SmsSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SmsSettings value)?  $default,){
final _that = this;
switch (_that) {
case _SmsSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  List<SmsNumber> numbers,  int dailyCap,  int sentToday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SmsSettings() when $default != null:
return $default(_that.enabled,_that.numbers,_that.dailyCap,_that.sentToday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  List<SmsNumber> numbers,  int dailyCap,  int sentToday)  $default,) {final _that = this;
switch (_that) {
case _SmsSettings():
return $default(_that.enabled,_that.numbers,_that.dailyCap,_that.sentToday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  List<SmsNumber> numbers,  int dailyCap,  int sentToday)?  $default,) {final _that = this;
switch (_that) {
case _SmsSettings() when $default != null:
return $default(_that.enabled,_that.numbers,_that.dailyCap,_that.sentToday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SmsSettings implements SmsSettings {
  const _SmsSettings({this.enabled = false,  List<SmsNumber> numbers = const <SmsNumber>[], this.dailyCap = 10, this.sentToday = 0}): _numbers = numbers;
  factory _SmsSettings.fromJson(Map<String, dynamic> json) => _$SmsSettingsFromJson(json);

@override@JsonKey() final  bool enabled;
 final  List<SmsNumber> _numbers;
@override@JsonKey() List<SmsNumber> get numbers {
  if (_numbers is EqualUnmodifiableListView) return _numbers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_numbers);
}

@override@JsonKey() final  int dailyCap;
@override@JsonKey() final  int sentToday;

/// Create a copy of SmsSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SmsSettingsCopyWith<_SmsSettings> get copyWith => __$SmsSettingsCopyWithImpl<_SmsSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SmsSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SmsSettings&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.numbers, _numbers)&&(identical(other.dailyCap, dailyCap) || other.dailyCap == dailyCap)&&(identical(other.sentToday, sentToday) || other.sentToday == sentToday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,const DeepCollectionEquality().hash(_numbers),dailyCap,sentToday);
}

@override
String toString() {
    return 'SmsSettings(enabled: $enabled, numbers: $numbers, dailyCap: $dailyCap, sentToday: $sentToday)';
}


}

/// @nodoc
abstract mixin class _$SmsSettingsCopyWith<$Res> implements $SmsSettingsCopyWith<$Res> {
  factory _$SmsSettingsCopyWith(_SmsSettings value, $Res Function(_SmsSettings) _then) = __$SmsSettingsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, List<SmsNumber> numbers, int dailyCap, int sentToday
});




}
/// @nodoc
class __$SmsSettingsCopyWithImpl<$Res>
    implements _$SmsSettingsCopyWith<$Res> {
  __$SmsSettingsCopyWithImpl(this._self, this._then);

  final _SmsSettings _self;
  final $Res Function(_SmsSettings) _then;

/// Create a copy of SmsSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? numbers = null,Object? dailyCap = null,Object? sentToday = null,}) {
  return _then(_SmsSettings(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,numbers: null == numbers ? _self._numbers : numbers // ignore: cast_nullable_to_non_nullable
as List<SmsNumber>,dailyCap: null == dailyCap ? _self.dailyCap : dailyCap // ignore: cast_nullable_to_non_nullable
as int,sentToday: null == sentToday ? _self.sentToday : sentToday // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$FirmwareVersion {

 String get version; String get notes; int get sizeBytes;
/// Create a copy of FirmwareVersion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FirmwareVersionCopyWith<FirmwareVersion> get copyWith => _$FirmwareVersionCopyWithImpl<FirmwareVersion>(this as FirmwareVersion, _$identity);

  /// Serializes this FirmwareVersion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as FirmwareVersion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FirmwareVersion&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as FirmwareVersion;
  return Object.hash(runtimeType,_this.version,_this.notes,_this.sizeBytes);
}

@override
String toString() {
  final _this = this as FirmwareVersion;
  return 'FirmwareVersion(version: ${_this.version}, notes: ${_this.notes}, sizeBytes: ${_this.sizeBytes})';
}


}

/// @nodoc
abstract mixin class $FirmwareVersionCopyWith<$Res>  {
  factory $FirmwareVersionCopyWith(FirmwareVersion value, $Res Function(FirmwareVersion) _then) = _$FirmwareVersionCopyWithImpl;
@useResult
$Res call({
 String version, String notes, int sizeBytes
});




}
/// @nodoc
class _$FirmwareVersionCopyWithImpl<$Res>
    implements $FirmwareVersionCopyWith<$Res> {
  _$FirmwareVersionCopyWithImpl(this._self, this._then);

  final FirmwareVersion _self;
  final $Res Function(FirmwareVersion) _then;

/// Create a copy of FirmwareVersion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? version = null,Object? notes = null,Object? sizeBytes = null,}) {
  return _then(FirmwareVersion(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FirmwareVersion].
extension FirmwareVersionPatterns on FirmwareVersion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FirmwareVersion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FirmwareVersion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FirmwareVersion value)  $default,){
final _that = this;
switch (_that) {
case _FirmwareVersion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FirmwareVersion value)?  $default,){
final _that = this;
switch (_that) {
case _FirmwareVersion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String version,  String notes,  int sizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FirmwareVersion() when $default != null:
return $default(_that.version,_that.notes,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String version,  String notes,  int sizeBytes)  $default,) {final _that = this;
switch (_that) {
case _FirmwareVersion():
return $default(_that.version,_that.notes,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String version,  String notes,  int sizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _FirmwareVersion() when $default != null:
return $default(_that.version,_that.notes,_that.sizeBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FirmwareVersion implements FirmwareVersion {
  const _FirmwareVersion({required this.version, this.notes = '', this.sizeBytes = 0});
  factory _FirmwareVersion.fromJson(Map<String, dynamic> json) => _$FirmwareVersionFromJson(json);

@override final  String version;
@override@JsonKey() final  String notes;
@override@JsonKey() final  int sizeBytes;

/// Create a copy of FirmwareVersion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FirmwareVersionCopyWith<_FirmwareVersion> get copyWith => __$FirmwareVersionCopyWithImpl<_FirmwareVersion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FirmwareVersionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FirmwareVersion&&(identical(other.version, version) || other.version == version)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,version,notes,sizeBytes);
}

@override
String toString() {
    return 'FirmwareVersion(version: $version, notes: $notes, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class _$FirmwareVersionCopyWith<$Res> implements $FirmwareVersionCopyWith<$Res> {
  factory _$FirmwareVersionCopyWith(_FirmwareVersion value, $Res Function(_FirmwareVersion) _then) = __$FirmwareVersionCopyWithImpl;
@override @useResult
$Res call({
 String version, String notes, int sizeBytes
});




}
/// @nodoc
class __$FirmwareVersionCopyWithImpl<$Res>
    implements _$FirmwareVersionCopyWith<$Res> {
  __$FirmwareVersionCopyWithImpl(this._self, this._then);

  final _FirmwareVersion _self;
  final $Res Function(_FirmwareVersion) _then;

/// Create a copy of FirmwareVersion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? version = null,Object? notes = null,Object? sizeBytes = null,}) {
  return _then(_FirmwareVersion(
version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,notes: null == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$UpdateTarget {

 String get target; String get name; String get current; FirmwareVersion? get available;
/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateTargetCopyWith<UpdateTarget> get copyWith => _$UpdateTargetCopyWithImpl<UpdateTarget>(this as UpdateTarget, _$identity);

  /// Serializes this UpdateTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as UpdateTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateTarget&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.available, _this.available) || other.available == _this.available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as UpdateTarget;
  return Object.hash(runtimeType,_this.target,_this.name,_this.current,_this.available);
}

@override
String toString() {
  final _this = this as UpdateTarget;
  return 'UpdateTarget(target: ${_this.target}, name: ${_this.name}, current: ${_this.current}, available: ${_this.available})';
}


}

/// @nodoc
abstract mixin class $UpdateTargetCopyWith<$Res>  {
  factory $UpdateTargetCopyWith(UpdateTarget value, $Res Function(UpdateTarget) _then) = _$UpdateTargetCopyWithImpl;
@useResult
$Res call({
 String target, String name, String current, FirmwareVersion? available
});


$FirmwareVersionCopyWith<$Res>? get available;

}
/// @nodoc
class _$UpdateTargetCopyWithImpl<$Res>
    implements $UpdateTargetCopyWith<$Res> {
  _$UpdateTargetCopyWithImpl(this._self, this._then);

  final UpdateTarget _self;
  final $Res Function(UpdateTarget) _then;

/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? target = null,Object? name = null,Object? current = null,Object? available = freezed,}) {
  return _then(UpdateTarget(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String,available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as FirmwareVersion?,
  ));
}
/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FirmwareVersionCopyWith<$Res>? get available {
    if (_self.available == null) {
    return null;
  }

  return $FirmwareVersionCopyWith<$Res>(_self.available!, (value) {
    return _then(_self.copyWith(available: value));
  });
}
}


/// Adds pattern-matching-related methods to [UpdateTarget].
extension UpdateTargetPatterns on UpdateTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateTarget value)  $default,){
final _that = this;
switch (_that) {
case _UpdateTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateTarget value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String target,  String name,  String current,  FirmwareVersion? available)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateTarget() when $default != null:
return $default(_that.target,_that.name,_that.current,_that.available);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String target,  String name,  String current,  FirmwareVersion? available)  $default,) {final _that = this;
switch (_that) {
case _UpdateTarget():
return $default(_that.target,_that.name,_that.current,_that.available);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String target,  String name,  String current,  FirmwareVersion? available)?  $default,) {final _that = this;
switch (_that) {
case _UpdateTarget() when $default != null:
return $default(_that.target,_that.name,_that.current,_that.available);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateTarget implements UpdateTarget {
  const _UpdateTarget({required this.target, this.name = '', this.current = '', this.available});
  factory _UpdateTarget.fromJson(Map<String, dynamic> json) => _$UpdateTargetFromJson(json);

@override final  String target;
@override@JsonKey() final  String name;
@override@JsonKey() final  String current;
@override final  FirmwareVersion? available;

/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateTargetCopyWith<_UpdateTarget> get copyWith => __$UpdateTargetCopyWithImpl<_UpdateTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateTarget&&(identical(other.target, target) || other.target == target)&&(identical(other.name, name) || other.name == name)&&(identical(other.current, current) || other.current == current)&&(identical(other.available, available) || other.available == available));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,target,name,current,available);
}

@override
String toString() {
    return 'UpdateTarget(target: $target, name: $name, current: $current, available: $available)';
}


}

/// @nodoc
abstract mixin class _$UpdateTargetCopyWith<$Res> implements $UpdateTargetCopyWith<$Res> {
  factory _$UpdateTargetCopyWith(_UpdateTarget value, $Res Function(_UpdateTarget) _then) = __$UpdateTargetCopyWithImpl;
@override @useResult
$Res call({
 String target, String name, String current, FirmwareVersion? available
});


@override $FirmwareVersionCopyWith<$Res>? get available;

}
/// @nodoc
class __$UpdateTargetCopyWithImpl<$Res>
    implements _$UpdateTargetCopyWith<$Res> {
  __$UpdateTargetCopyWithImpl(this._self, this._then);

  final _UpdateTarget _self;
  final $Res Function(_UpdateTarget) _then;

/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? target = null,Object? name = null,Object? current = null,Object? available = freezed,}) {
  return _then(_UpdateTarget(
target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,current: null == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String,available: freezed == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as FirmwareVersion?,
  ));
}

/// Create a copy of UpdateTarget
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FirmwareVersionCopyWith<$Res>? get available {
    if (_self.available == null) {
    return null;
  }

  return $FirmwareVersionCopyWith<$Res>(_self.available!, (value) {
    return _then(_self.copyWith(available: value));
  });
}
}


/// @nodoc
mixin _$Updates {

 String get state; String? get current; int get percent; List<String> get queue; int get done; String? get error; List<UpdateTarget> get targets;
/// Create a copy of Updates
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdatesCopyWith<Updates> get copyWith => _$UpdatesCopyWithImpl<Updates>(this as Updates, _$identity);

  /// Serializes this Updates to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Updates;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Updates&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.percent, _this.percent) || other.percent == _this.percent)&&const DeepCollectionEquality().equals(other.queue, _this.queue)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.error, _this.error) || other.error == _this.error)&&const DeepCollectionEquality().equals(other.targets, _this.targets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Updates;
  return Object.hash(runtimeType,_this.state,_this.current,_this.percent,const DeepCollectionEquality().hash(_this.queue),_this.done,_this.error,const DeepCollectionEquality().hash(_this.targets));
}

@override
String toString() {
  final _this = this as Updates;
  return 'Updates(state: ${_this.state}, current: ${_this.current}, percent: ${_this.percent}, queue: ${_this.queue}, done: ${_this.done}, error: ${_this.error}, targets: ${_this.targets})';
}


}

/// @nodoc
abstract mixin class $UpdatesCopyWith<$Res>  {
  factory $UpdatesCopyWith(Updates value, $Res Function(Updates) _then) = _$UpdatesCopyWithImpl;
@useResult
$Res call({
 String state, String? current, int percent, List<String> queue, int done, String? error, List<UpdateTarget> targets
});




}
/// @nodoc
class _$UpdatesCopyWithImpl<$Res>
    implements $UpdatesCopyWith<$Res> {
  _$UpdatesCopyWithImpl(this._self, this._then);

  final Updates _self;
  final $Res Function(Updates) _then;

/// Create a copy of Updates
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? current = freezed,Object? percent = null,Object? queue = null,Object? done = null,Object? error = freezed,Object? targets = null,}) {
  return _then(Updates(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,queue: null == queue ? _self.queue : queue // ignore: cast_nullable_to_non_nullable
as List<String>,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<UpdateTarget>,
  ));
}

}


/// Adds pattern-matching-related methods to [Updates].
extension UpdatesPatterns on Updates {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Updates value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Updates() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Updates value)  $default,){
final _that = this;
switch (_that) {
case _Updates():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Updates value)?  $default,){
final _that = this;
switch (_that) {
case _Updates() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String state,  String? current,  int percent,  List<String> queue,  int done,  String? error,  List<UpdateTarget> targets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Updates() when $default != null:
return $default(_that.state,_that.current,_that.percent,_that.queue,_that.done,_that.error,_that.targets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String state,  String? current,  int percent,  List<String> queue,  int done,  String? error,  List<UpdateTarget> targets)  $default,) {final _that = this;
switch (_that) {
case _Updates():
return $default(_that.state,_that.current,_that.percent,_that.queue,_that.done,_that.error,_that.targets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String state,  String? current,  int percent,  List<String> queue,  int done,  String? error,  List<UpdateTarget> targets)?  $default,) {final _that = this;
switch (_that) {
case _Updates() when $default != null:
return $default(_that.state,_that.current,_that.percent,_that.queue,_that.done,_that.error,_that.targets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Updates extends Updates {
  const _Updates({this.state = 'idle', this.current, this.percent = 0,  List<String> queue = const <String>[], this.done = 0, this.error,  List<UpdateTarget> targets = const <UpdateTarget>[]}): _queue = queue,_targets = targets,super._();
  factory _Updates.fromJson(Map<String, dynamic> json) => _$UpdatesFromJson(json);

@override@JsonKey() final  String state;
@override final  String? current;
@override@JsonKey() final  int percent;
 final  List<String> _queue;
@override@JsonKey() List<String> get queue {
  if (_queue is EqualUnmodifiableListView) return _queue;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_queue);
}

@override@JsonKey() final  int done;
@override final  String? error;
 final  List<UpdateTarget> _targets;
@override@JsonKey() List<UpdateTarget> get targets {
  if (_targets is EqualUnmodifiableListView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_targets);
}


/// Create a copy of Updates
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdatesCopyWith<_Updates> get copyWith => __$UpdatesCopyWithImpl<_Updates>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdatesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Updates&&(identical(other.state, state) || other.state == state)&&(identical(other.current, current) || other.current == current)&&(identical(other.percent, percent) || other.percent == percent)&&const DeepCollectionEquality().equals(other.queue, _queue)&&(identical(other.done, done) || other.done == done)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.targets, _targets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,state,current,percent,const DeepCollectionEquality().hash(_queue),done,error,const DeepCollectionEquality().hash(_targets));
}

@override
String toString() {
    return 'Updates(state: $state, current: $current, percent: $percent, queue: $queue, done: $done, error: $error, targets: $targets)';
}


}

/// @nodoc
abstract mixin class _$UpdatesCopyWith<$Res> implements $UpdatesCopyWith<$Res> {
  factory _$UpdatesCopyWith(_Updates value, $Res Function(_Updates) _then) = __$UpdatesCopyWithImpl;
@override @useResult
$Res call({
 String state, String? current, int percent, List<String> queue, int done, String? error, List<UpdateTarget> targets
});




}
/// @nodoc
class __$UpdatesCopyWithImpl<$Res>
    implements _$UpdatesCopyWith<$Res> {
  __$UpdatesCopyWithImpl(this._self, this._then);

  final _Updates _self;
  final $Res Function(_Updates) _then;

/// Create a copy of Updates
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? current = freezed,Object? percent = null,Object? queue = null,Object? done = null,Object? error = freezed,Object? targets = null,}) {
  return _then(_Updates(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,percent: null == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as int,queue: null == queue ? _self._queue : queue // ignore: cast_nullable_to_non_nullable
as List<String>,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,error: freezed == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String?,targets: null == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as List<UpdateTarget>,
  ));
}


}


/// @nodoc
mixin _$SimUsage {

 String get periodStart; String get periodEnd; int get usedBytes; int? get limitBytes; int get warnPercent; int get resetDay; List<DayBytes> get daily; Map<String, int> get byUse;
/// Create a copy of SimUsage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SimUsageCopyWith<SimUsage> get copyWith => _$SimUsageCopyWithImpl<SimUsage>(this as SimUsage, _$identity);

  /// Serializes this SimUsage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SimUsage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SimUsage&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.usedBytes, _this.usedBytes) || other.usedBytes == _this.usedBytes)&&(identical(other.limitBytes, _this.limitBytes) || other.limitBytes == _this.limitBytes)&&(identical(other.warnPercent, _this.warnPercent) || other.warnPercent == _this.warnPercent)&&(identical(other.resetDay, _this.resetDay) || other.resetDay == _this.resetDay)&&const DeepCollectionEquality().equals(other.daily, _this.daily)&&const DeepCollectionEquality().equals(other.byUse, _this.byUse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SimUsage;
  return Object.hash(runtimeType,_this.periodStart,_this.periodEnd,_this.usedBytes,_this.limitBytes,_this.warnPercent,_this.resetDay,const DeepCollectionEquality().hash(_this.daily),const DeepCollectionEquality().hash(_this.byUse));
}

@override
String toString() {
  final _this = this as SimUsage;
  return 'SimUsage(periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, usedBytes: ${_this.usedBytes}, limitBytes: ${_this.limitBytes}, warnPercent: ${_this.warnPercent}, resetDay: ${_this.resetDay}, daily: ${_this.daily}, byUse: ${_this.byUse})';
}


}

/// @nodoc
abstract mixin class $SimUsageCopyWith<$Res>  {
  factory $SimUsageCopyWith(SimUsage value, $Res Function(SimUsage) _then) = _$SimUsageCopyWithImpl;
@useResult
$Res call({
 String periodStart, String periodEnd, int usedBytes, int? limitBytes, int warnPercent, int resetDay, List<DayBytes> daily, Map<String, int> byUse
});




}
/// @nodoc
class _$SimUsageCopyWithImpl<$Res>
    implements $SimUsageCopyWith<$Res> {
  _$SimUsageCopyWithImpl(this._self, this._then);

  final SimUsage _self;
  final $Res Function(SimUsage) _then;

/// Create a copy of SimUsage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? periodStart = null,Object? periodEnd = null,Object? usedBytes = null,Object? limitBytes = freezed,Object? warnPercent = null,Object? resetDay = null,Object? daily = null,Object? byUse = null,}) {
  return _then(SimUsage(
periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as String,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as String,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,limitBytes: freezed == limitBytes ? _self.limitBytes : limitBytes // ignore: cast_nullable_to_non_nullable
as int?,warnPercent: null == warnPercent ? _self.warnPercent : warnPercent // ignore: cast_nullable_to_non_nullable
as int,resetDay: null == resetDay ? _self.resetDay : resetDay // ignore: cast_nullable_to_non_nullable
as int,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<DayBytes>,byUse: null == byUse ? _self.byUse : byUse // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [SimUsage].
extension SimUsagePatterns on SimUsage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SimUsage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SimUsage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SimUsage value)  $default,){
final _that = this;
switch (_that) {
case _SimUsage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SimUsage value)?  $default,){
final _that = this;
switch (_that) {
case _SimUsage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String periodStart,  String periodEnd,  int usedBytes,  int? limitBytes,  int warnPercent,  int resetDay,  List<DayBytes> daily,  Map<String, int> byUse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SimUsage() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.usedBytes,_that.limitBytes,_that.warnPercent,_that.resetDay,_that.daily,_that.byUse);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String periodStart,  String periodEnd,  int usedBytes,  int? limitBytes,  int warnPercent,  int resetDay,  List<DayBytes> daily,  Map<String, int> byUse)  $default,) {final _that = this;
switch (_that) {
case _SimUsage():
return $default(_that.periodStart,_that.periodEnd,_that.usedBytes,_that.limitBytes,_that.warnPercent,_that.resetDay,_that.daily,_that.byUse);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String periodStart,  String periodEnd,  int usedBytes,  int? limitBytes,  int warnPercent,  int resetDay,  List<DayBytes> daily,  Map<String, int> byUse)?  $default,) {final _that = this;
switch (_that) {
case _SimUsage() when $default != null:
return $default(_that.periodStart,_that.periodEnd,_that.usedBytes,_that.limitBytes,_that.warnPercent,_that.resetDay,_that.daily,_that.byUse);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SimUsage implements SimUsage {
  const _SimUsage({required this.periodStart, required this.periodEnd, this.usedBytes = 0, this.limitBytes, this.warnPercent = 80, this.resetDay = 1,  List<DayBytes> daily = const <DayBytes>[],  Map<String, int> byUse = const <String, int>{}}): _daily = daily,_byUse = byUse;
  factory _SimUsage.fromJson(Map<String, dynamic> json) => _$SimUsageFromJson(json);

@override final  String periodStart;
@override final  String periodEnd;
@override@JsonKey() final  int usedBytes;
@override final  int? limitBytes;
@override@JsonKey() final  int warnPercent;
@override@JsonKey() final  int resetDay;
 final  List<DayBytes> _daily;
@override@JsonKey() List<DayBytes> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}

 final  Map<String, int> _byUse;
@override@JsonKey() Map<String, int> get byUse {
  if (_byUse is EqualUnmodifiableMapView) return _byUse;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_byUse);
}


/// Create a copy of SimUsage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SimUsageCopyWith<_SimUsage> get copyWith => __$SimUsageCopyWithImpl<_SimUsage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SimUsageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SimUsage&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes)&&(identical(other.limitBytes, limitBytes) || other.limitBytes == limitBytes)&&(identical(other.warnPercent, warnPercent) || other.warnPercent == warnPercent)&&(identical(other.resetDay, resetDay) || other.resetDay == resetDay)&&const DeepCollectionEquality().equals(other.daily, _daily)&&const DeepCollectionEquality().equals(other.byUse, _byUse));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,periodStart,periodEnd,usedBytes,limitBytes,warnPercent,resetDay,const DeepCollectionEquality().hash(_daily),const DeepCollectionEquality().hash(_byUse));
}

@override
String toString() {
    return 'SimUsage(periodStart: $periodStart, periodEnd: $periodEnd, usedBytes: $usedBytes, limitBytes: $limitBytes, warnPercent: $warnPercent, resetDay: $resetDay, daily: $daily, byUse: $byUse)';
}


}

/// @nodoc
abstract mixin class _$SimUsageCopyWith<$Res> implements $SimUsageCopyWith<$Res> {
  factory _$SimUsageCopyWith(_SimUsage value, $Res Function(_SimUsage) _then) = __$SimUsageCopyWithImpl;
@override @useResult
$Res call({
 String periodStart, String periodEnd, int usedBytes, int? limitBytes, int warnPercent, int resetDay, List<DayBytes> daily, Map<String, int> byUse
});




}
/// @nodoc
class __$SimUsageCopyWithImpl<$Res>
    implements _$SimUsageCopyWith<$Res> {
  __$SimUsageCopyWithImpl(this._self, this._then);

  final _SimUsage _self;
  final $Res Function(_SimUsage) _then;

/// Create a copy of SimUsage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? periodStart = null,Object? periodEnd = null,Object? usedBytes = null,Object? limitBytes = freezed,Object? warnPercent = null,Object? resetDay = null,Object? daily = null,Object? byUse = null,}) {
  return _then(_SimUsage(
periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as String,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as String,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,limitBytes: freezed == limitBytes ? _self.limitBytes : limitBytes // ignore: cast_nullable_to_non_nullable
as int?,warnPercent: null == warnPercent ? _self.warnPercent : warnPercent // ignore: cast_nullable_to_non_nullable
as int,resetDay: null == resetDay ? _self.resetDay : resetDay // ignore: cast_nullable_to_non_nullable
as int,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<DayBytes>,byUse: null == byUse ? _self._byUse : byUse // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}


/// @nodoc
mixin _$DayBytes {

 String get date; int get bytes;
/// Create a copy of DayBytes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayBytesCopyWith<DayBytes> get copyWith => _$DayBytesCopyWithImpl<DayBytes>(this as DayBytes, _$identity);

  /// Serializes this DayBytes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DayBytes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayBytes&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.bytes, _this.bytes) || other.bytes == _this.bytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DayBytes;
  return Object.hash(runtimeType,_this.date,_this.bytes);
}

@override
String toString() {
  final _this = this as DayBytes;
  return 'DayBytes(date: ${_this.date}, bytes: ${_this.bytes})';
}


}

/// @nodoc
abstract mixin class $DayBytesCopyWith<$Res>  {
  factory $DayBytesCopyWith(DayBytes value, $Res Function(DayBytes) _then) = _$DayBytesCopyWithImpl;
@useResult
$Res call({
 String date, int bytes
});




}
/// @nodoc
class _$DayBytesCopyWithImpl<$Res>
    implements $DayBytesCopyWith<$Res> {
  _$DayBytesCopyWithImpl(this._self, this._then);

  final DayBytes _self;
  final $Res Function(DayBytes) _then;

/// Create a copy of DayBytes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? bytes = null,}) {
  return _then(DayBytes(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DayBytes].
extension DayBytesPatterns on DayBytes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayBytes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayBytes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayBytes value)  $default,){
final _that = this;
switch (_that) {
case _DayBytes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayBytes value)?  $default,){
final _that = this;
switch (_that) {
case _DayBytes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String date,  int bytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayBytes() when $default != null:
return $default(_that.date,_that.bytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String date,  int bytes)  $default,) {final _that = this;
switch (_that) {
case _DayBytes():
return $default(_that.date,_that.bytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String date,  int bytes)?  $default,) {final _that = this;
switch (_that) {
case _DayBytes() when $default != null:
return $default(_that.date,_that.bytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DayBytes implements DayBytes {
  const _DayBytes({required this.date, this.bytes = 0});
  factory _DayBytes.fromJson(Map<String, dynamic> json) => _$DayBytesFromJson(json);

@override final  String date;
@override@JsonKey() final  int bytes;

/// Create a copy of DayBytes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayBytesCopyWith<_DayBytes> get copyWith => __$DayBytesCopyWithImpl<_DayBytes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DayBytesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayBytes&&(identical(other.date, date) || other.date == date)&&(identical(other.bytes, bytes) || other.bytes == bytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,date,bytes);
}

@override
String toString() {
    return 'DayBytes(date: $date, bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class _$DayBytesCopyWith<$Res> implements $DayBytesCopyWith<$Res> {
  factory _$DayBytesCopyWith(_DayBytes value, $Res Function(_DayBytes) _then) = __$DayBytesCopyWithImpl;
@override @useResult
$Res call({
 String date, int bytes
});




}
/// @nodoc
class __$DayBytesCopyWithImpl<$Res>
    implements _$DayBytesCopyWith<$Res> {
  __$DayBytesCopyWithImpl(this._self, this._then);

  final _DayBytes _self;
  final $Res Function(_DayBytes) _then;

/// Create a copy of DayBytes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? bytes = null,}) {
  return _then(_DayBytes(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as String,bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ActivityEntry {

 String get id; DateTime get at; String get kind; String get uid; String? get cameraId; Map<String, String> get detail;
/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActivityEntryCopyWith<ActivityEntry> get copyWith => _$ActivityEntryCopyWithImpl<ActivityEntry>(this as ActivityEntry, _$identity);

  /// Serializes this ActivityEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ActivityEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActivityEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.cameraId, _this.cameraId) || other.cameraId == _this.cameraId)&&const DeepCollectionEquality().equals(other.detail, _this.detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActivityEntry;
  return Object.hash(runtimeType,_this.id,_this.at,_this.kind,_this.uid,_this.cameraId,const DeepCollectionEquality().hash(_this.detail));
}

@override
String toString() {
  final _this = this as ActivityEntry;
  return 'ActivityEntry(id: ${_this.id}, at: ${_this.at}, kind: ${_this.kind}, uid: ${_this.uid}, cameraId: ${_this.cameraId}, detail: ${_this.detail})';
}


}

/// @nodoc
abstract mixin class $ActivityEntryCopyWith<$Res>  {
  factory $ActivityEntryCopyWith(ActivityEntry value, $Res Function(ActivityEntry) _then) = _$ActivityEntryCopyWithImpl;
@useResult
$Res call({
 String id, DateTime at, String kind, String uid, String? cameraId, Map<String, String> detail
});




}
/// @nodoc
class _$ActivityEntryCopyWithImpl<$Res>
    implements $ActivityEntryCopyWith<$Res> {
  _$ActivityEntryCopyWithImpl(this._self, this._then);

  final ActivityEntry _self;
  final $Res Function(ActivityEntry) _then;

/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = null,Object? kind = null,Object? uid = null,Object? cameraId = freezed,Object? detail = null,}) {
  return _then(ActivityEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,cameraId: freezed == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String?,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ActivityEntry].
extension ActivityEntryPatterns on ActivityEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActivityEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActivityEntry value)  $default,){
final _that = this;
switch (_that) {
case _ActivityEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActivityEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime at,  String kind,  String uid,  String? cameraId,  Map<String, String> detail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
return $default(_that.id,_that.at,_that.kind,_that.uid,_that.cameraId,_that.detail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime at,  String kind,  String uid,  String? cameraId,  Map<String, String> detail)  $default,) {final _that = this;
switch (_that) {
case _ActivityEntry():
return $default(_that.id,_that.at,_that.kind,_that.uid,_that.cameraId,_that.detail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime at,  String kind,  String uid,  String? cameraId,  Map<String, String> detail)?  $default,) {final _that = this;
switch (_that) {
case _ActivityEntry() when $default != null:
return $default(_that.id,_that.at,_that.kind,_that.uid,_that.cameraId,_that.detail);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ActivityEntry implements ActivityEntry {
  const _ActivityEntry({required this.id, required this.at, required this.kind, required this.uid, this.cameraId,  Map<String, String> detail = const <String, String>{}}): _detail = detail;
  factory _ActivityEntry.fromJson(Map<String, dynamic> json) => _$ActivityEntryFromJson(json);

@override final  String id;
@override final  DateTime at;
@override final  String kind;
@override final  String uid;
@override final  String? cameraId;
 final  Map<String, String> _detail;
@override@JsonKey() Map<String, String> get detail {
  if (_detail is EqualUnmodifiableMapView) return _detail;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_detail);
}


/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActivityEntryCopyWith<_ActivityEntry> get copyWith => __$ActivityEntryCopyWithImpl<_ActivityEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ActivityEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActivityEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.cameraId, cameraId) || other.cameraId == cameraId)&&const DeepCollectionEquality().equals(other.detail, _detail));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,at,kind,uid,cameraId,const DeepCollectionEquality().hash(_detail));
}

@override
String toString() {
    return 'ActivityEntry(id: $id, at: $at, kind: $kind, uid: $uid, cameraId: $cameraId, detail: $detail)';
}


}

/// @nodoc
abstract mixin class _$ActivityEntryCopyWith<$Res> implements $ActivityEntryCopyWith<$Res> {
  factory _$ActivityEntryCopyWith(_ActivityEntry value, $Res Function(_ActivityEntry) _then) = __$ActivityEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime at, String kind, String uid, String? cameraId, Map<String, String> detail
});




}
/// @nodoc
class __$ActivityEntryCopyWithImpl<$Res>
    implements _$ActivityEntryCopyWith<$Res> {
  __$ActivityEntryCopyWithImpl(this._self, this._then);

  final _ActivityEntry _self;
  final $Res Function(_ActivityEntry) _then;

/// Create a copy of ActivityEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = null,Object? kind = null,Object? uid = null,Object? cameraId = freezed,Object? detail = null,}) {
  return _then(_ActivityEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,cameraId: freezed == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String?,detail: null == detail ? _self._detail : detail // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}


/// @nodoc
mixin _$SpokenMessage {

 String get id; String get name; double get durationS; int get sizeBytes; DateTime? get createdAt;
/// Create a copy of SpokenMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpokenMessageCopyWith<SpokenMessage> get copyWith => _$SpokenMessageCopyWithImpl<SpokenMessage>(this as SpokenMessage, _$identity);

  /// Serializes this SpokenMessage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SpokenMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpokenMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.durationS, _this.durationS) || other.durationS == _this.durationS)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SpokenMessage;
  return Object.hash(runtimeType,_this.id,_this.name,_this.durationS,_this.sizeBytes,_this.createdAt);
}

@override
String toString() {
  final _this = this as SpokenMessage;
  return 'SpokenMessage(id: ${_this.id}, name: ${_this.name}, durationS: ${_this.durationS}, sizeBytes: ${_this.sizeBytes}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $SpokenMessageCopyWith<$Res>  {
  factory $SpokenMessageCopyWith(SpokenMessage value, $Res Function(SpokenMessage) _then) = _$SpokenMessageCopyWithImpl;
@useResult
$Res call({
 String id, String name, double durationS, int sizeBytes, DateTime? createdAt
});




}
/// @nodoc
class _$SpokenMessageCopyWithImpl<$Res>
    implements $SpokenMessageCopyWith<$Res> {
  _$SpokenMessageCopyWithImpl(this._self, this._then);

  final SpokenMessage _self;
  final $Res Function(SpokenMessage) _then;

/// Create a copy of SpokenMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? durationS = null,Object? sizeBytes = null,Object? createdAt = freezed,}) {
  return _then(SpokenMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as double,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SpokenMessage].
extension SpokenMessagePatterns on SpokenMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpokenMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpokenMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpokenMessage value)  $default,){
final _that = this;
switch (_that) {
case _SpokenMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpokenMessage value)?  $default,){
final _that = this;
switch (_that) {
case _SpokenMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  double durationS,  int sizeBytes,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpokenMessage() when $default != null:
return $default(_that.id,_that.name,_that.durationS,_that.sizeBytes,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  double durationS,  int sizeBytes,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _SpokenMessage():
return $default(_that.id,_that.name,_that.durationS,_that.sizeBytes,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  double durationS,  int sizeBytes,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _SpokenMessage() when $default != null:
return $default(_that.id,_that.name,_that.durationS,_that.sizeBytes,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SpokenMessage implements SpokenMessage {
  const _SpokenMessage({required this.id, required this.name, required this.durationS, this.sizeBytes = 0, this.createdAt});
  factory _SpokenMessage.fromJson(Map<String, dynamic> json) => _$SpokenMessageFromJson(json);

@override final  String id;
@override final  String name;
@override final  double durationS;
@override@JsonKey() final  int sizeBytes;
@override final  DateTime? createdAt;

/// Create a copy of SpokenMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpokenMessageCopyWith<_SpokenMessage> get copyWith => __$SpokenMessageCopyWithImpl<_SpokenMessage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SpokenMessageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpokenMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.durationS, durationS) || other.durationS == durationS)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,durationS,sizeBytes,createdAt);
}

@override
String toString() {
    return 'SpokenMessage(id: $id, name: $name, durationS: $durationS, sizeBytes: $sizeBytes, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$SpokenMessageCopyWith<$Res> implements $SpokenMessageCopyWith<$Res> {
  factory _$SpokenMessageCopyWith(_SpokenMessage value, $Res Function(_SpokenMessage) _then) = __$SpokenMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, double durationS, int sizeBytes, DateTime? createdAt
});




}
/// @nodoc
class __$SpokenMessageCopyWithImpl<$Res>
    implements _$SpokenMessageCopyWith<$Res> {
  __$SpokenMessageCopyWithImpl(this._self, this._then);

  final _SpokenMessage _self;
  final $Res Function(_SpokenMessage) _then;

/// Create a copy of SpokenMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? durationS = null,Object? sizeBytes = null,Object? createdAt = freezed,}) {
  return _then(_SpokenMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as double,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$Window {

 List<String> get days; String get start; String get end;
/// Create a copy of Window
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WindowCopyWith<Window> get copyWith => _$WindowCopyWithImpl<Window>(this as Window, _$identity);

  /// Serializes this Window to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Window;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Window&&const DeepCollectionEquality().equals(other.days, _this.days)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Window;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.days),_this.start,_this.end);
}

@override
String toString() {
  final _this = this as Window;
  return 'Window(days: ${_this.days}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $WindowCopyWith<$Res>  {
  factory $WindowCopyWith(Window value, $Res Function(Window) _then) = _$WindowCopyWithImpl;
@useResult
$Res call({
 List<String> days, String start, String end
});




}
/// @nodoc
class _$WindowCopyWithImpl<$Res>
    implements $WindowCopyWith<$Res> {
  _$WindowCopyWithImpl(this._self, this._then);

  final Window _self;
  final $Res Function(Window) _then;

/// Create a copy of Window
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? days = null,Object? start = null,Object? end = null,}) {
  return _then(Window(
days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as List<String>,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Window].
extension WindowPatterns on Window {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Window value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Window() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Window value)  $default,){
final _that = this;
switch (_that) {
case _Window():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Window value)?  $default,){
final _that = this;
switch (_that) {
case _Window() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> days,  String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Window() when $default != null:
return $default(_that.days,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> days,  String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _Window():
return $default(_that.days,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> days,  String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _Window() when $default != null:
return $default(_that.days,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Window implements Window {
  const _Window({required  List<String> days, required this.start, required this.end}): _days = days;
  factory _Window.fromJson(Map<String, dynamic> json) => _$WindowFromJson(json);

 final  List<String> _days;
@override List<String> get days {
  if (_days is EqualUnmodifiableListView) return _days;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_days);
}

@override final  String start;
@override final  String end;

/// Create a copy of Window
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WindowCopyWith<_Window> get copyWith => __$WindowCopyWithImpl<_Window>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WindowToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Window&&const DeepCollectionEquality().equals(other.days, _days)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_days),start,end);
}

@override
String toString() {
    return 'Window(days: $days, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$WindowCopyWith<$Res> implements $WindowCopyWith<$Res> {
  factory _$WindowCopyWith(_Window value, $Res Function(_Window) _then) = __$WindowCopyWithImpl;
@override @useResult
$Res call({
 List<String> days, String start, String end
});




}
/// @nodoc
class __$WindowCopyWithImpl<$Res>
    implements _$WindowCopyWith<$Res> {
  __$WindowCopyWithImpl(this._self, this._then);

  final _Window _self;
  final $Res Function(_Window) _then;

/// Create a copy of Window
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? days = null,Object? start = null,Object? end = null,}) {
  return _then(_Window(
days: null == days ? _self._days : days // ignore: cast_nullable_to_non_nullable
as List<String>,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Schedule {

 bool get enabled; List<Window> get windows;
/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScheduleCopyWith<Schedule> get copyWith => _$ScheduleCopyWithImpl<Schedule>(this as Schedule, _$identity);

  /// Serializes this Schedule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Schedule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Schedule&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.windows, _this.windows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Schedule;
  return Object.hash(runtimeType,_this.enabled,const DeepCollectionEquality().hash(_this.windows));
}

@override
String toString() {
  final _this = this as Schedule;
  return 'Schedule(enabled: ${_this.enabled}, windows: ${_this.windows})';
}


}

/// @nodoc
abstract mixin class $ScheduleCopyWith<$Res>  {
  factory $ScheduleCopyWith(Schedule value, $Res Function(Schedule) _then) = _$ScheduleCopyWithImpl;
@useResult
$Res call({
 bool enabled, List<Window> windows
});




}
/// @nodoc
class _$ScheduleCopyWithImpl<$Res>
    implements $ScheduleCopyWith<$Res> {
  _$ScheduleCopyWithImpl(this._self, this._then);

  final Schedule _self;
  final $Res Function(Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? windows = null,}) {
  return _then(Schedule(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,windows: null == windows ? _self.windows : windows // ignore: cast_nullable_to_non_nullable
as List<Window>,
  ));
}

}


/// Adds pattern-matching-related methods to [Schedule].
extension SchedulePatterns on Schedule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Schedule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Schedule value)  $default,){
final _that = this;
switch (_that) {
case _Schedule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Schedule value)?  $default,){
final _that = this;
switch (_that) {
case _Schedule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  List<Window> windows)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.enabled,_that.windows);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  List<Window> windows)  $default,) {final _that = this;
switch (_that) {
case _Schedule():
return $default(_that.enabled,_that.windows);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  List<Window> windows)?  $default,) {final _that = this;
switch (_that) {
case _Schedule() when $default != null:
return $default(_that.enabled,_that.windows);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Schedule implements Schedule {
  const _Schedule({this.enabled = false,  List<Window> windows = const <Window>[]}): _windows = windows;
  factory _Schedule.fromJson(Map<String, dynamic> json) => _$ScheduleFromJson(json);

@override@JsonKey() final  bool enabled;
 final  List<Window> _windows;
@override@JsonKey() List<Window> get windows {
  if (_windows is EqualUnmodifiableListView) return _windows;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_windows);
}


/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScheduleCopyWith<_Schedule> get copyWith => __$ScheduleCopyWithImpl<_Schedule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ScheduleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Schedule&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.windows, _windows));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,const DeepCollectionEquality().hash(_windows));
}

@override
String toString() {
    return 'Schedule(enabled: $enabled, windows: $windows)';
}


}

/// @nodoc
abstract mixin class _$ScheduleCopyWith<$Res> implements $ScheduleCopyWith<$Res> {
  factory _$ScheduleCopyWith(_Schedule value, $Res Function(_Schedule) _then) = __$ScheduleCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, List<Window> windows
});




}
/// @nodoc
class __$ScheduleCopyWithImpl<$Res>
    implements _$ScheduleCopyWith<$Res> {
  __$ScheduleCopyWithImpl(this._self, this._then);

  final _Schedule _self;
  final $Res Function(_Schedule) _then;

/// Create a copy of Schedule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? windows = null,}) {
  return _then(_Schedule(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,windows: null == windows ? _self._windows : windows // ignore: cast_nullable_to_non_nullable
as List<Window>,
  ));
}


}


/// @nodoc
mixin _$Alerts {

 bool get enabled; String get sensitivity; Schedule get schedule; List<Zone> get zones;
/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlertsCopyWith<Alerts> get copyWith => _$AlertsCopyWithImpl<Alerts>(this as Alerts, _$identity);

  /// Serializes this Alerts to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Alerts;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Alerts&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.sensitivity, _this.sensitivity) || other.sensitivity == _this.sensitivity)&&(identical(other.schedule, _this.schedule) || other.schedule == _this.schedule)&&const DeepCollectionEquality().equals(other.zones, _this.zones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Alerts;
  return Object.hash(runtimeType,_this.enabled,_this.sensitivity,_this.schedule,const DeepCollectionEquality().hash(_this.zones));
}

@override
String toString() {
  final _this = this as Alerts;
  return 'Alerts(enabled: ${_this.enabled}, sensitivity: ${_this.sensitivity}, schedule: ${_this.schedule}, zones: ${_this.zones})';
}


}

/// @nodoc
abstract mixin class $AlertsCopyWith<$Res>  {
  factory $AlertsCopyWith(Alerts value, $Res Function(Alerts) _then) = _$AlertsCopyWithImpl;
@useResult
$Res call({
 bool enabled, String sensitivity, Schedule schedule, List<Zone> zones
});


$ScheduleCopyWith<$Res> get schedule;

}
/// @nodoc
class _$AlertsCopyWithImpl<$Res>
    implements $AlertsCopyWith<$Res> {
  _$AlertsCopyWithImpl(this._self, this._then);

  final Alerts _self;
  final $Res Function(Alerts) _then;

/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? sensitivity = null,Object? schedule = null,Object? zones = null,}) {
  return _then(Alerts(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,sensitivity: null == sensitivity ? _self.sensitivity : sensitivity // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as Schedule,zones: null == zones ? _self.zones : zones // ignore: cast_nullable_to_non_nullable
as List<Zone>,
  ));
}
/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleCopyWith<$Res> get schedule {
  
  return $ScheduleCopyWith<$Res>(_self.schedule, (value) {
    return _then(_self.copyWith(schedule: value));
  });
}
}


/// Adds pattern-matching-related methods to [Alerts].
extension AlertsPatterns on Alerts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Alerts value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Alerts() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Alerts value)  $default,){
final _that = this;
switch (_that) {
case _Alerts():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Alerts value)?  $default,){
final _that = this;
switch (_that) {
case _Alerts() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  String sensitivity,  Schedule schedule,  List<Zone> zones)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Alerts() when $default != null:
return $default(_that.enabled,_that.sensitivity,_that.schedule,_that.zones);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  String sensitivity,  Schedule schedule,  List<Zone> zones)  $default,) {final _that = this;
switch (_that) {
case _Alerts():
return $default(_that.enabled,_that.sensitivity,_that.schedule,_that.zones);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  String sensitivity,  Schedule schedule,  List<Zone> zones)?  $default,) {final _that = this;
switch (_that) {
case _Alerts() when $default != null:
return $default(_that.enabled,_that.sensitivity,_that.schedule,_that.zones);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Alerts implements Alerts {
  const _Alerts({this.enabled = true, this.sensitivity = 'medium', this.schedule = const Schedule(),  List<Zone> zones = const <Zone>[]}): _zones = zones;
  factory _Alerts.fromJson(Map<String, dynamic> json) => _$AlertsFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  String sensitivity;
@override@JsonKey() final  Schedule schedule;
 final  List<Zone> _zones;
@override@JsonKey() List<Zone> get zones {
  if (_zones is EqualUnmodifiableListView) return _zones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_zones);
}


/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlertsCopyWith<_Alerts> get copyWith => __$AlertsCopyWithImpl<_Alerts>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AlertsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Alerts&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.sensitivity, sensitivity) || other.sensitivity == sensitivity)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&const DeepCollectionEquality().equals(other.zones, _zones));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,sensitivity,schedule,const DeepCollectionEquality().hash(_zones));
}

@override
String toString() {
    return 'Alerts(enabled: $enabled, sensitivity: $sensitivity, schedule: $schedule, zones: $zones)';
}


}

/// @nodoc
abstract mixin class _$AlertsCopyWith<$Res> implements $AlertsCopyWith<$Res> {
  factory _$AlertsCopyWith(_Alerts value, $Res Function(_Alerts) _then) = __$AlertsCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, String sensitivity, Schedule schedule, List<Zone> zones
});


@override $ScheduleCopyWith<$Res> get schedule;

}
/// @nodoc
class __$AlertsCopyWithImpl<$Res>
    implements _$AlertsCopyWith<$Res> {
  __$AlertsCopyWithImpl(this._self, this._then);

  final _Alerts _self;
  final $Res Function(_Alerts) _then;

/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? sensitivity = null,Object? schedule = null,Object? zones = null,}) {
  return _then(_Alerts(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,sensitivity: null == sensitivity ? _self.sensitivity : sensitivity // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as Schedule,zones: null == zones ? _self._zones : zones // ignore: cast_nullable_to_non_nullable
as List<Zone>,
  ));
}

/// Create a copy of Alerts
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScheduleCopyWith<$Res> get schedule {
  
  return $ScheduleCopyWith<$Res>(_self.schedule, (value) {
    return _then(_self.copyWith(schedule: value));
  });
}
}


/// @nodoc
mixin _$Zone {

 String get id; String get name; String get kind; List<List<double>> get points;
/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ZoneCopyWith<Zone> get copyWith => _$ZoneCopyWithImpl<Zone>(this as Zone, _$identity);

  /// Serializes this Zone to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Zone;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Zone&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&const DeepCollectionEquality().equals(other.points, _this.points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Zone;
  return Object.hash(runtimeType,_this.id,_this.name,_this.kind,const DeepCollectionEquality().hash(_this.points));
}

@override
String toString() {
  final _this = this as Zone;
  return 'Zone(id: ${_this.id}, name: ${_this.name}, kind: ${_this.kind}, points: ${_this.points})';
}


}

/// @nodoc
abstract mixin class $ZoneCopyWith<$Res>  {
  factory $ZoneCopyWith(Zone value, $Res Function(Zone) _then) = _$ZoneCopyWithImpl;
@useResult
$Res call({
 String id, String name, String kind, List<List<double>> points
});




}
/// @nodoc
class _$ZoneCopyWithImpl<$Res>
    implements $ZoneCopyWith<$Res> {
  _$ZoneCopyWithImpl(this._self, this._then);

  final Zone _self;
  final $Res Function(Zone) _then;

/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? points = null,}) {
  return _then(Zone(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}

}


/// Adds pattern-matching-related methods to [Zone].
extension ZonePatterns on Zone {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Zone value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Zone() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Zone value)  $default,){
final _that = this;
switch (_that) {
case _Zone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Zone value)?  $default,){
final _that = this;
switch (_that) {
case _Zone() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String kind,  List<List<double>> points)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Zone() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.points);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String kind,  List<List<double>> points)  $default,) {final _that = this;
switch (_that) {
case _Zone():
return $default(_that.id,_that.name,_that.kind,_that.points);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String kind,  List<List<double>> points)?  $default,) {final _that = this;
switch (_that) {
case _Zone() when $default != null:
return $default(_that.id,_that.name,_that.kind,_that.points);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Zone implements Zone {
  const _Zone({required this.id, this.name = '', this.kind = 'alert', required  List<List<double>> points}): _points = points;
  factory _Zone.fromJson(Map<String, dynamic> json) => _$ZoneFromJson(json);

@override final  String id;
@override@JsonKey() final  String name;
@override@JsonKey() final  String kind;
 final  List<List<double>> _points;
@override List<List<double>> get points {
  if (_points is EqualUnmodifiableListView) return _points;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_points);
}


/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ZoneCopyWith<_Zone> get copyWith => __$ZoneCopyWithImpl<_Zone>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ZoneToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Zone&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.kind, kind) || other.kind == kind)&&const DeepCollectionEquality().equals(other.points, _points));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,kind,const DeepCollectionEquality().hash(_points));
}

@override
String toString() {
    return 'Zone(id: $id, name: $name, kind: $kind, points: $points)';
}


}

/// @nodoc
abstract mixin class _$ZoneCopyWith<$Res> implements $ZoneCopyWith<$Res> {
  factory _$ZoneCopyWith(_Zone value, $Res Function(_Zone) _then) = __$ZoneCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String kind, List<List<double>> points
});




}
/// @nodoc
class __$ZoneCopyWithImpl<$Res>
    implements _$ZoneCopyWith<$Res> {
  __$ZoneCopyWithImpl(this._self, this._then);

  final _Zone _self;
  final $Res Function(_Zone) _then;

/// Create a copy of Zone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? kind = null,Object? points = null,}) {
  return _then(_Zone(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,points: null == points ? _self._points : points // ignore: cast_nullable_to_non_nullable
as List<List<double>>,
  ));
}


}


/// @nodoc
mixin _$ModeList {

 List<String> get cameraIds;
/// Create a copy of ModeList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModeListCopyWith<ModeList> get copyWith => _$ModeListCopyWithImpl<ModeList>(this as ModeList, _$identity);

  /// Serializes this ModeList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ModeList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModeList&&const DeepCollectionEquality().equals(other.cameraIds, _this.cameraIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ModeList;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.cameraIds));
}

@override
String toString() {
  final _this = this as ModeList;
  return 'ModeList(cameraIds: ${_this.cameraIds})';
}


}

/// @nodoc
abstract mixin class $ModeListCopyWith<$Res>  {
  factory $ModeListCopyWith(ModeList value, $Res Function(ModeList) _then) = _$ModeListCopyWithImpl;
@useResult
$Res call({
 List<String> cameraIds
});




}
/// @nodoc
class _$ModeListCopyWithImpl<$Res>
    implements $ModeListCopyWith<$Res> {
  _$ModeListCopyWithImpl(this._self, this._then);

  final ModeList _self;
  final $Res Function(ModeList) _then;

/// Create a copy of ModeList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cameraIds = null,}) {
  return _then(ModeList(
cameraIds: null == cameraIds ? _self.cameraIds : cameraIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ModeList].
extension ModeListPatterns on ModeList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModeList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModeList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModeList value)  $default,){
final _that = this;
switch (_that) {
case _ModeList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModeList value)?  $default,){
final _that = this;
switch (_that) {
case _ModeList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> cameraIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModeList() when $default != null:
return $default(_that.cameraIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> cameraIds)  $default,) {final _that = this;
switch (_that) {
case _ModeList():
return $default(_that.cameraIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> cameraIds)?  $default,) {final _that = this;
switch (_that) {
case _ModeList() when $default != null:
return $default(_that.cameraIds);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ModeList implements ModeList {
  const _ModeList({ List<String> cameraIds = const <String>[]}): _cameraIds = cameraIds;
  factory _ModeList.fromJson(Map<String, dynamic> json) => _$ModeListFromJson(json);

 final  List<String> _cameraIds;
@override@JsonKey() List<String> get cameraIds {
  if (_cameraIds is EqualUnmodifiableListView) return _cameraIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_cameraIds);
}


/// Create a copy of ModeList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModeListCopyWith<_ModeList> get copyWith => __$ModeListCopyWithImpl<_ModeList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModeListToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModeList&&const DeepCollectionEquality().equals(other.cameraIds, _cameraIds));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_cameraIds));
}

@override
String toString() {
    return 'ModeList(cameraIds: $cameraIds)';
}


}

/// @nodoc
abstract mixin class _$ModeListCopyWith<$Res> implements $ModeListCopyWith<$Res> {
  factory _$ModeListCopyWith(_ModeList value, $Res Function(_ModeList) _then) = __$ModeListCopyWithImpl;
@override @useResult
$Res call({
 List<String> cameraIds
});




}
/// @nodoc
class __$ModeListCopyWithImpl<$Res>
    implements _$ModeListCopyWith<$Res> {
  __$ModeListCopyWithImpl(this._self, this._then);

  final _ModeList _self;
  final $Res Function(_ModeList) _then;

/// Create a copy of ModeList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cameraIds = null,}) {
  return _then(_ModeList(
cameraIds: null == cameraIds ? _self._cameraIds : cameraIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$Modes {

 ModeList get home; ModeList get away; ModeList get night;
/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModesCopyWith<Modes> get copyWith => _$ModesCopyWithImpl<Modes>(this as Modes, _$identity);

  /// Serializes this Modes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Modes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Modes&&(identical(other.home, _this.home) || other.home == _this.home)&&(identical(other.away, _this.away) || other.away == _this.away)&&(identical(other.night, _this.night) || other.night == _this.night));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Modes;
  return Object.hash(runtimeType,_this.home,_this.away,_this.night);
}

@override
String toString() {
  final _this = this as Modes;
  return 'Modes(home: ${_this.home}, away: ${_this.away}, night: ${_this.night})';
}


}

/// @nodoc
abstract mixin class $ModesCopyWith<$Res>  {
  factory $ModesCopyWith(Modes value, $Res Function(Modes) _then) = _$ModesCopyWithImpl;
@useResult
$Res call({
 ModeList home, ModeList away, ModeList night
});


$ModeListCopyWith<$Res> get home;$ModeListCopyWith<$Res> get away;$ModeListCopyWith<$Res> get night;

}
/// @nodoc
class _$ModesCopyWithImpl<$Res>
    implements $ModesCopyWith<$Res> {
  _$ModesCopyWithImpl(this._self, this._then);

  final Modes _self;
  final $Res Function(Modes) _then;

/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? home = null,Object? away = null,Object? night = null,}) {
  return _then(Modes(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ModeList,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as ModeList,night: null == night ? _self.night : night // ignore: cast_nullable_to_non_nullable
as ModeList,
  ));
}
/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get home {
  
  return $ModeListCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get away {
  
  return $ModeListCopyWith<$Res>(_self.away, (value) {
    return _then(_self.copyWith(away: value));
  });
}/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get night {
  
  return $ModeListCopyWith<$Res>(_self.night, (value) {
    return _then(_self.copyWith(night: value));
  });
}
}


/// Adds pattern-matching-related methods to [Modes].
extension ModesPatterns on Modes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Modes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Modes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Modes value)  $default,){
final _that = this;
switch (_that) {
case _Modes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Modes value)?  $default,){
final _that = this;
switch (_that) {
case _Modes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ModeList home,  ModeList away,  ModeList night)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Modes() when $default != null:
return $default(_that.home,_that.away,_that.night);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ModeList home,  ModeList away,  ModeList night)  $default,) {final _that = this;
switch (_that) {
case _Modes():
return $default(_that.home,_that.away,_that.night);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ModeList home,  ModeList away,  ModeList night)?  $default,) {final _that = this;
switch (_that) {
case _Modes() when $default != null:
return $default(_that.home,_that.away,_that.night);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Modes extends Modes {
  const _Modes({this.home = const ModeList(), this.away = const ModeList(), this.night = const ModeList()}): super._();
  factory _Modes.fromJson(Map<String, dynamic> json) => _$ModesFromJson(json);

@override@JsonKey() final  ModeList home;
@override@JsonKey() final  ModeList away;
@override@JsonKey() final  ModeList night;

/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModesCopyWith<_Modes> get copyWith => __$ModesCopyWithImpl<_Modes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ModesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Modes&&(identical(other.home, home) || other.home == home)&&(identical(other.away, away) || other.away == away)&&(identical(other.night, night) || other.night == night));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,home,away,night);
}

@override
String toString() {
    return 'Modes(home: $home, away: $away, night: $night)';
}


}

/// @nodoc
abstract mixin class _$ModesCopyWith<$Res> implements $ModesCopyWith<$Res> {
  factory _$ModesCopyWith(_Modes value, $Res Function(_Modes) _then) = __$ModesCopyWithImpl;
@override @useResult
$Res call({
 ModeList home, ModeList away, ModeList night
});


@override $ModeListCopyWith<$Res> get home;@override $ModeListCopyWith<$Res> get away;@override $ModeListCopyWith<$Res> get night;

}
/// @nodoc
class __$ModesCopyWithImpl<$Res>
    implements _$ModesCopyWith<$Res> {
  __$ModesCopyWithImpl(this._self, this._then);

  final _Modes _self;
  final $Res Function(_Modes) _then;

/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? home = null,Object? away = null,Object? night = null,}) {
  return _then(_Modes(
home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as ModeList,away: null == away ? _self.away : away // ignore: cast_nullable_to_non_nullable
as ModeList,night: null == night ? _self.night : night // ignore: cast_nullable_to_non_nullable
as ModeList,
  ));
}

/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get home {
  
  return $ModeListCopyWith<$Res>(_self.home, (value) {
    return _then(_self.copyWith(home: value));
  });
}/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get away {
  
  return $ModeListCopyWith<$Res>(_self.away, (value) {
    return _then(_self.copyWith(away: value));
  });
}/// Create a copy of Modes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ModeListCopyWith<$Res> get night {
  
  return $ModeListCopyWith<$Res>(_self.night, (value) {
    return _then(_self.copyWith(night: value));
  });
}
}


/// @nodoc
mixin _$QuietHours {

 bool get enabled; String get start; String get end;
/// Create a copy of QuietHours
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuietHoursCopyWith<QuietHours> get copyWith => _$QuietHoursCopyWithImpl<QuietHours>(this as QuietHours, _$identity);

  /// Serializes this QuietHours to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuietHours;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuietHours&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuietHours;
  return Object.hash(runtimeType,_this.enabled,_this.start,_this.end);
}

@override
String toString() {
  final _this = this as QuietHours;
  return 'QuietHours(enabled: ${_this.enabled}, start: ${_this.start}, end: ${_this.end})';
}


}

/// @nodoc
abstract mixin class $QuietHoursCopyWith<$Res>  {
  factory $QuietHoursCopyWith(QuietHours value, $Res Function(QuietHours) _then) = _$QuietHoursCopyWithImpl;
@useResult
$Res call({
 bool enabled, String start, String end
});




}
/// @nodoc
class _$QuietHoursCopyWithImpl<$Res>
    implements $QuietHoursCopyWith<$Res> {
  _$QuietHoursCopyWithImpl(this._self, this._then);

  final QuietHours _self;
  final $Res Function(QuietHours) _then;

/// Create a copy of QuietHours
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? start = null,Object? end = null,}) {
  return _then(QuietHours(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [QuietHours].
extension QuietHoursPatterns on QuietHours {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuietHours value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuietHours() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuietHours value)  $default,){
final _that = this;
switch (_that) {
case _QuietHours():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuietHours value)?  $default,){
final _that = this;
switch (_that) {
case _QuietHours() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  String start,  String end)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuietHours() when $default != null:
return $default(_that.enabled,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  String start,  String end)  $default,) {final _that = this;
switch (_that) {
case _QuietHours():
return $default(_that.enabled,_that.start,_that.end);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  String start,  String end)?  $default,) {final _that = this;
switch (_that) {
case _QuietHours() when $default != null:
return $default(_that.enabled,_that.start,_that.end);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuietHours implements QuietHours {
  const _QuietHours({this.enabled = false, this.start = '23:00', this.end = '06:00'});
  factory _QuietHours.fromJson(Map<String, dynamic> json) => _$QuietHoursFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  String start;
@override@JsonKey() final  String end;

/// Create a copy of QuietHours
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuietHoursCopyWith<_QuietHours> get copyWith => __$QuietHoursCopyWithImpl<_QuietHours>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuietHoursToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuietHours&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,start,end);
}

@override
String toString() {
    return 'QuietHours(enabled: $enabled, start: $start, end: $end)';
}


}

/// @nodoc
abstract mixin class _$QuietHoursCopyWith<$Res> implements $QuietHoursCopyWith<$Res> {
  factory _$QuietHoursCopyWith(_QuietHours value, $Res Function(_QuietHours) _then) = __$QuietHoursCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, String start, String end
});




}
/// @nodoc
class __$QuietHoursCopyWithImpl<$Res>
    implements _$QuietHoursCopyWith<$Res> {
  __$QuietHoursCopyWithImpl(this._self, this._then);

  final _QuietHours _self;
  final $Res Function(_QuietHours) _then;

/// Create a copy of QuietHours
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? start = null,Object? end = null,}) {
  return _then(_QuietHours(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as String,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$NotificationPrefs {

 Map<String, bool> get types; QuietHours get quietHours;/// Which recognised things alert (person, vehicle, animal); missing means yes.
 Map<String, bool> get labels;/// Security alerts while Away or Night break through silent mode (iPhone, Phase 3).
 bool get critical;
/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotificationPrefsCopyWith<NotificationPrefs> get copyWith => _$NotificationPrefsCopyWithImpl<NotificationPrefs>(this as NotificationPrefs, _$identity);

  /// Serializes this NotificationPrefs to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as NotificationPrefs;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotificationPrefs&&const DeepCollectionEquality().equals(other.types, _this.types)&&(identical(other.quietHours, _this.quietHours) || other.quietHours == _this.quietHours)&&const DeepCollectionEquality().equals(other.labels, _this.labels)&&(identical(other.critical, _this.critical) || other.critical == _this.critical));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as NotificationPrefs;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.types),_this.quietHours,const DeepCollectionEquality().hash(_this.labels),_this.critical);
}

@override
String toString() {
  final _this = this as NotificationPrefs;
  return 'NotificationPrefs(types: ${_this.types}, quietHours: ${_this.quietHours}, labels: ${_this.labels}, critical: ${_this.critical})';
}


}

/// @nodoc
abstract mixin class $NotificationPrefsCopyWith<$Res>  {
  factory $NotificationPrefsCopyWith(NotificationPrefs value, $Res Function(NotificationPrefs) _then) = _$NotificationPrefsCopyWithImpl;
@useResult
$Res call({
 Map<String, bool> types, QuietHours quietHours, Map<String, bool> labels, bool critical
});


$QuietHoursCopyWith<$Res> get quietHours;

}
/// @nodoc
class _$NotificationPrefsCopyWithImpl<$Res>
    implements $NotificationPrefsCopyWith<$Res> {
  _$NotificationPrefsCopyWithImpl(this._self, this._then);

  final NotificationPrefs _self;
  final $Res Function(NotificationPrefs) _then;

/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? types = null,Object? quietHours = null,Object? labels = null,Object? critical = null,}) {
  return _then(NotificationPrefs(
types: null == types ? _self.types : types // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,quietHours: null == quietHours ? _self.quietHours : quietHours // ignore: cast_nullable_to_non_nullable
as QuietHours,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,critical: null == critical ? _self.critical : critical // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuietHoursCopyWith<$Res> get quietHours {
  
  return $QuietHoursCopyWith<$Res>(_self.quietHours, (value) {
    return _then(_self.copyWith(quietHours: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotificationPrefs].
extension NotificationPrefsPatterns on NotificationPrefs {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotificationPrefs value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotificationPrefs() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotificationPrefs value)  $default,){
final _that = this;
switch (_that) {
case _NotificationPrefs():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotificationPrefs value)?  $default,){
final _that = this;
switch (_that) {
case _NotificationPrefs() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, bool> types,  QuietHours quietHours,  Map<String, bool> labels,  bool critical)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotificationPrefs() when $default != null:
return $default(_that.types,_that.quietHours,_that.labels,_that.critical);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, bool> types,  QuietHours quietHours,  Map<String, bool> labels,  bool critical)  $default,) {final _that = this;
switch (_that) {
case _NotificationPrefs():
return $default(_that.types,_that.quietHours,_that.labels,_that.critical);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, bool> types,  QuietHours quietHours,  Map<String, bool> labels,  bool critical)?  $default,) {final _that = this;
switch (_that) {
case _NotificationPrefs() when $default != null:
return $default(_that.types,_that.quietHours,_that.labels,_that.critical);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NotificationPrefs implements NotificationPrefs {
  const _NotificationPrefs({ Map<String, bool> types = const <String, bool>{}, this.quietHours = const QuietHours(),  Map<String, bool> labels = const <String, bool>{}, this.critical = false}): _types = types,_labels = labels;
  factory _NotificationPrefs.fromJson(Map<String, dynamic> json) => _$NotificationPrefsFromJson(json);

 final  Map<String, bool> _types;
@override@JsonKey() Map<String, bool> get types {
  if (_types is EqualUnmodifiableMapView) return _types;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_types);
}

@override@JsonKey() final  QuietHours quietHours;
/// Which recognised things alert (person, vehicle, animal); missing means yes.
 final  Map<String, bool> _labels;
/// Which recognised things alert (person, vehicle, animal); missing means yes.
@override@JsonKey() Map<String, bool> get labels {
  if (_labels is EqualUnmodifiableMapView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_labels);
}

/// Security alerts while Away or Night break through silent mode (iPhone, Phase 3).
@override@JsonKey() final  bool critical;

/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotificationPrefsCopyWith<_NotificationPrefs> get copyWith => __$NotificationPrefsCopyWithImpl<_NotificationPrefs>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NotificationPrefsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotificationPrefs&&const DeepCollectionEquality().equals(other.types, _types)&&(identical(other.quietHours, quietHours) || other.quietHours == quietHours)&&const DeepCollectionEquality().equals(other.labels, _labels)&&(identical(other.critical, critical) || other.critical == critical));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_types),quietHours,const DeepCollectionEquality().hash(_labels),critical);
}

@override
String toString() {
    return 'NotificationPrefs(types: $types, quietHours: $quietHours, labels: $labels, critical: $critical)';
}


}

/// @nodoc
abstract mixin class _$NotificationPrefsCopyWith<$Res> implements $NotificationPrefsCopyWith<$Res> {
  factory _$NotificationPrefsCopyWith(_NotificationPrefs value, $Res Function(_NotificationPrefs) _then) = __$NotificationPrefsCopyWithImpl;
@override @useResult
$Res call({
 Map<String, bool> types, QuietHours quietHours, Map<String, bool> labels, bool critical
});


@override $QuietHoursCopyWith<$Res> get quietHours;

}
/// @nodoc
class __$NotificationPrefsCopyWithImpl<$Res>
    implements _$NotificationPrefsCopyWith<$Res> {
  __$NotificationPrefsCopyWithImpl(this._self, this._then);

  final _NotificationPrefs _self;
  final $Res Function(_NotificationPrefs) _then;

/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? types = null,Object? quietHours = null,Object? labels = null,Object? critical = null,}) {
  return _then(_NotificationPrefs(
types: null == types ? _self._types : types // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,quietHours: null == quietHours ? _self.quietHours : quietHours // ignore: cast_nullable_to_non_nullable
as QuietHours,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as Map<String, bool>,critical: null == critical ? _self.critical : critical // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of NotificationPrefs
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$QuietHoursCopyWith<$Res> get quietHours {
  
  return $QuietHoursCopyWith<$Res>(_self.quietHours, (value) {
    return _then(_self.copyWith(quietHours: value));
  });
}
}


/// @nodoc
mixin _$Snooze {

 String get cameraId; DateTime get snoozedUntil;
/// Create a copy of Snooze
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SnoozeCopyWith<Snooze> get copyWith => _$SnoozeCopyWithImpl<Snooze>(this as Snooze, _$identity);

  /// Serializes this Snooze to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Snooze;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Snooze&&(identical(other.cameraId, _this.cameraId) || other.cameraId == _this.cameraId)&&(identical(other.snoozedUntil, _this.snoozedUntil) || other.snoozedUntil == _this.snoozedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Snooze;
  return Object.hash(runtimeType,_this.cameraId,_this.snoozedUntil);
}

@override
String toString() {
  final _this = this as Snooze;
  return 'Snooze(cameraId: ${_this.cameraId}, snoozedUntil: ${_this.snoozedUntil})';
}


}

/// @nodoc
abstract mixin class $SnoozeCopyWith<$Res>  {
  factory $SnoozeCopyWith(Snooze value, $Res Function(Snooze) _then) = _$SnoozeCopyWithImpl;
@useResult
$Res call({
 String cameraId, DateTime snoozedUntil
});




}
/// @nodoc
class _$SnoozeCopyWithImpl<$Res>
    implements $SnoozeCopyWith<$Res> {
  _$SnoozeCopyWithImpl(this._self, this._then);

  final Snooze _self;
  final $Res Function(Snooze) _then;

/// Create a copy of Snooze
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cameraId = null,Object? snoozedUntil = null,}) {
  return _then(Snooze(
cameraId: null == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String,snoozedUntil: null == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [Snooze].
extension SnoozePatterns on Snooze {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Snooze value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Snooze() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Snooze value)  $default,){
final _that = this;
switch (_that) {
case _Snooze():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Snooze value)?  $default,){
final _that = this;
switch (_that) {
case _Snooze() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String cameraId,  DateTime snoozedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Snooze() when $default != null:
return $default(_that.cameraId,_that.snoozedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String cameraId,  DateTime snoozedUntil)  $default,) {final _that = this;
switch (_that) {
case _Snooze():
return $default(_that.cameraId,_that.snoozedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String cameraId,  DateTime snoozedUntil)?  $default,) {final _that = this;
switch (_that) {
case _Snooze() when $default != null:
return $default(_that.cameraId,_that.snoozedUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Snooze implements Snooze {
  const _Snooze({required this.cameraId, required this.snoozedUntil});
  factory _Snooze.fromJson(Map<String, dynamic> json) => _$SnoozeFromJson(json);

@override final  String cameraId;
@override final  DateTime snoozedUntil;

/// Create a copy of Snooze
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SnoozeCopyWith<_Snooze> get copyWith => __$SnoozeCopyWithImpl<_Snooze>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SnoozeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Snooze&&(identical(other.cameraId, cameraId) || other.cameraId == cameraId)&&(identical(other.snoozedUntil, snoozedUntil) || other.snoozedUntil == snoozedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cameraId,snoozedUntil);
}

@override
String toString() {
    return 'Snooze(cameraId: $cameraId, snoozedUntil: $snoozedUntil)';
}


}

/// @nodoc
abstract mixin class _$SnoozeCopyWith<$Res> implements $SnoozeCopyWith<$Res> {
  factory _$SnoozeCopyWith(_Snooze value, $Res Function(_Snooze) _then) = __$SnoozeCopyWithImpl;
@override @useResult
$Res call({
 String cameraId, DateTime snoozedUntil
});




}
/// @nodoc
class __$SnoozeCopyWithImpl<$Res>
    implements _$SnoozeCopyWith<$Res> {
  __$SnoozeCopyWithImpl(this._self, this._then);

  final _Snooze _self;
  final $Res Function(_Snooze) _then;

/// Create a copy of Snooze
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cameraId = null,Object? snoozedUntil = null,}) {
  return _then(_Snooze(
cameraId: null == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String,snoozedUntil: null == snoozedUntil ? _self.snoozedUntil : snoozedUntil // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$Clip {

 bool get available; int get durationS; int get sizeBytes;
/// Create a copy of Clip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClipCopyWith<Clip> get copyWith => _$ClipCopyWithImpl<Clip>(this as Clip, _$identity);

  /// Serializes this Clip to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Clip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Clip&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.durationS, _this.durationS) || other.durationS == _this.durationS)&&(identical(other.sizeBytes, _this.sizeBytes) || other.sizeBytes == _this.sizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Clip;
  return Object.hash(runtimeType,_this.available,_this.durationS,_this.sizeBytes);
}

@override
String toString() {
  final _this = this as Clip;
  return 'Clip(available: ${_this.available}, durationS: ${_this.durationS}, sizeBytes: ${_this.sizeBytes})';
}


}

/// @nodoc
abstract mixin class $ClipCopyWith<$Res>  {
  factory $ClipCopyWith(Clip value, $Res Function(Clip) _then) = _$ClipCopyWithImpl;
@useResult
$Res call({
 bool available, int durationS, int sizeBytes
});




}
/// @nodoc
class _$ClipCopyWithImpl<$Res>
    implements $ClipCopyWith<$Res> {
  _$ClipCopyWithImpl(this._self, this._then);

  final Clip _self;
  final $Res Function(Clip) _then;

/// Create a copy of Clip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? available = null,Object? durationS = null,Object? sizeBytes = null,}) {
  return _then(Clip(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as int,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Clip].
extension ClipPatterns on Clip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Clip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Clip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Clip value)  $default,){
final _that = this;
switch (_that) {
case _Clip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Clip value)?  $default,){
final _that = this;
switch (_that) {
case _Clip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool available,  int durationS,  int sizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Clip() when $default != null:
return $default(_that.available,_that.durationS,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool available,  int durationS,  int sizeBytes)  $default,) {final _that = this;
switch (_that) {
case _Clip():
return $default(_that.available,_that.durationS,_that.sizeBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool available,  int durationS,  int sizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _Clip() when $default != null:
return $default(_that.available,_that.durationS,_that.sizeBytes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Clip implements Clip {
  const _Clip({this.available = false, this.durationS = 0, this.sizeBytes = 0});
  factory _Clip.fromJson(Map<String, dynamic> json) => _$ClipFromJson(json);

@override@JsonKey() final  bool available;
@override@JsonKey() final  int durationS;
@override@JsonKey() final  int sizeBytes;

/// Create a copy of Clip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClipCopyWith<_Clip> get copyWith => __$ClipCopyWithImpl<_Clip>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ClipToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Clip&&(identical(other.available, available) || other.available == available)&&(identical(other.durationS, durationS) || other.durationS == durationS)&&(identical(other.sizeBytes, sizeBytes) || other.sizeBytes == sizeBytes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,available,durationS,sizeBytes);
}

@override
String toString() {
    return 'Clip(available: $available, durationS: $durationS, sizeBytes: $sizeBytes)';
}


}

/// @nodoc
abstract mixin class _$ClipCopyWith<$Res> implements $ClipCopyWith<$Res> {
  factory _$ClipCopyWith(_Clip value, $Res Function(_Clip) _then) = __$ClipCopyWithImpl;
@override @useResult
$Res call({
 bool available, int durationS, int sizeBytes
});




}
/// @nodoc
class __$ClipCopyWithImpl<$Res>
    implements _$ClipCopyWith<$Res> {
  __$ClipCopyWithImpl(this._self, this._then);

  final _Clip _self;
  final $Res Function(_Clip) _then;

/// Create a copy of Clip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? available = null,Object? durationS = null,Object? sizeBytes = null,}) {
  return _then(_Clip(
available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,durationS: null == durationS ? _self.durationS : durationS // ignore: cast_nullable_to_non_nullable
as int,sizeBytes: null == sizeBytes ? _self.sizeBytes : sizeBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$HubEvent {

 String get id; int get seq; String? get cameraId; bool get cameraRemoved; String get type; List<String> get labels; DateTime get startedAt; DateTime? get endedAt; String get modeAtEvent; bool get alerted;/// An encrypted copy is in the cloud (Phase 3, contract 7.13).
 bool get backedUp; bool get important; bool get thumbnail; Clip get clip;
/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HubEventCopyWith<HubEvent> get copyWith => _$HubEventCopyWithImpl<HubEvent>(this as HubEvent, _$identity);

  /// Serializes this HubEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as HubEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HubEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.seq, _this.seq) || other.seq == _this.seq)&&(identical(other.cameraId, _this.cameraId) || other.cameraId == _this.cameraId)&&(identical(other.cameraRemoved, _this.cameraRemoved) || other.cameraRemoved == _this.cameraRemoved)&&(identical(other.type, _this.type) || other.type == _this.type)&&const DeepCollectionEquality().equals(other.labels, _this.labels)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&(identical(other.modeAtEvent, _this.modeAtEvent) || other.modeAtEvent == _this.modeAtEvent)&&(identical(other.alerted, _this.alerted) || other.alerted == _this.alerted)&&(identical(other.backedUp, _this.backedUp) || other.backedUp == _this.backedUp)&&(identical(other.important, _this.important) || other.important == _this.important)&&(identical(other.thumbnail, _this.thumbnail) || other.thumbnail == _this.thumbnail)&&(identical(other.clip, _this.clip) || other.clip == _this.clip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as HubEvent;
  return Object.hash(runtimeType,_this.id,_this.seq,_this.cameraId,_this.cameraRemoved,_this.type,const DeepCollectionEquality().hash(_this.labels),_this.startedAt,_this.endedAt,_this.modeAtEvent,_this.alerted,_this.backedUp,_this.important,_this.thumbnail,_this.clip);
}

@override
String toString() {
  final _this = this as HubEvent;
  return 'HubEvent(id: ${_this.id}, seq: ${_this.seq}, cameraId: ${_this.cameraId}, cameraRemoved: ${_this.cameraRemoved}, type: ${_this.type}, labels: ${_this.labels}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt}, modeAtEvent: ${_this.modeAtEvent}, alerted: ${_this.alerted}, backedUp: ${_this.backedUp}, important: ${_this.important}, thumbnail: ${_this.thumbnail}, clip: ${_this.clip})';
}


}

/// @nodoc
abstract mixin class $HubEventCopyWith<$Res>  {
  factory $HubEventCopyWith(HubEvent value, $Res Function(HubEvent) _then) = _$HubEventCopyWithImpl;
@useResult
$Res call({
 String id, int seq, String? cameraId, bool cameraRemoved, String type, List<String> labels, DateTime startedAt, DateTime? endedAt, String modeAtEvent, bool alerted, bool backedUp, bool important, bool thumbnail, Clip clip
});


$ClipCopyWith<$Res> get clip;

}
/// @nodoc
class _$HubEventCopyWithImpl<$Res>
    implements $HubEventCopyWith<$Res> {
  _$HubEventCopyWithImpl(this._self, this._then);

  final HubEvent _self;
  final $Res Function(HubEvent) _then;

/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? seq = null,Object? cameraId = freezed,Object? cameraRemoved = null,Object? type = null,Object? labels = null,Object? startedAt = null,Object? endedAt = freezed,Object? modeAtEvent = null,Object? alerted = null,Object? backedUp = null,Object? important = null,Object? thumbnail = null,Object? clip = null,}) {
  return _then(HubEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,cameraId: freezed == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String?,cameraRemoved: null == cameraRemoved ? _self.cameraRemoved : cameraRemoved // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,labels: null == labels ? _self.labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,modeAtEvent: null == modeAtEvent ? _self.modeAtEvent : modeAtEvent // ignore: cast_nullable_to_non_nullable
as String,alerted: null == alerted ? _self.alerted : alerted // ignore: cast_nullable_to_non_nullable
as bool,backedUp: null == backedUp ? _self.backedUp : backedUp // ignore: cast_nullable_to_non_nullable
as bool,important: null == important ? _self.important : important // ignore: cast_nullable_to_non_nullable
as bool,thumbnail: null == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as bool,clip: null == clip ? _self.clip : clip // ignore: cast_nullable_to_non_nullable
as Clip,
  ));
}
/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClipCopyWith<$Res> get clip {
  
  return $ClipCopyWith<$Res>(_self.clip, (value) {
    return _then(_self.copyWith(clip: value));
  });
}
}


/// Adds pattern-matching-related methods to [HubEvent].
extension HubEventPatterns on HubEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HubEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HubEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HubEvent value)  $default,){
final _that = this;
switch (_that) {
case _HubEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HubEvent value)?  $default,){
final _that = this;
switch (_that) {
case _HubEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int seq,  String? cameraId,  bool cameraRemoved,  String type,  List<String> labels,  DateTime startedAt,  DateTime? endedAt,  String modeAtEvent,  bool alerted,  bool backedUp,  bool important,  bool thumbnail,  Clip clip)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HubEvent() when $default != null:
return $default(_that.id,_that.seq,_that.cameraId,_that.cameraRemoved,_that.type,_that.labels,_that.startedAt,_that.endedAt,_that.modeAtEvent,_that.alerted,_that.backedUp,_that.important,_that.thumbnail,_that.clip);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int seq,  String? cameraId,  bool cameraRemoved,  String type,  List<String> labels,  DateTime startedAt,  DateTime? endedAt,  String modeAtEvent,  bool alerted,  bool backedUp,  bool important,  bool thumbnail,  Clip clip)  $default,) {final _that = this;
switch (_that) {
case _HubEvent():
return $default(_that.id,_that.seq,_that.cameraId,_that.cameraRemoved,_that.type,_that.labels,_that.startedAt,_that.endedAt,_that.modeAtEvent,_that.alerted,_that.backedUp,_that.important,_that.thumbnail,_that.clip);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int seq,  String? cameraId,  bool cameraRemoved,  String type,  List<String> labels,  DateTime startedAt,  DateTime? endedAt,  String modeAtEvent,  bool alerted,  bool backedUp,  bool important,  bool thumbnail,  Clip clip)?  $default,) {final _that = this;
switch (_that) {
case _HubEvent() when $default != null:
return $default(_that.id,_that.seq,_that.cameraId,_that.cameraRemoved,_that.type,_that.labels,_that.startedAt,_that.endedAt,_that.modeAtEvent,_that.alerted,_that.backedUp,_that.important,_that.thumbnail,_that.clip);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _HubEvent implements HubEvent {
  const _HubEvent({required this.id, this.seq = 0, this.cameraId, this.cameraRemoved = false, required this.type,  List<String> labels = const <String>[], required this.startedAt, this.endedAt, this.modeAtEvent = 'home', this.alerted = false, this.backedUp = false, this.important = false, this.thumbnail = false, this.clip = const Clip()}): _labels = labels;
  factory _HubEvent.fromJson(Map<String, dynamic> json) => _$HubEventFromJson(json);

@override final  String id;
@override@JsonKey() final  int seq;
@override final  String? cameraId;
@override@JsonKey() final  bool cameraRemoved;
@override final  String type;
 final  List<String> _labels;
@override@JsonKey() List<String> get labels {
  if (_labels is EqualUnmodifiableListView) return _labels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_labels);
}

@override final  DateTime startedAt;
@override final  DateTime? endedAt;
@override@JsonKey() final  String modeAtEvent;
@override@JsonKey() final  bool alerted;
/// An encrypted copy is in the cloud (Phase 3, contract 7.13).
@override@JsonKey() final  bool backedUp;
@override@JsonKey() final  bool important;
@override@JsonKey() final  bool thumbnail;
@override@JsonKey() final  Clip clip;

/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HubEventCopyWith<_HubEvent> get copyWith => __$HubEventCopyWithImpl<_HubEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$HubEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _HubEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.seq, seq) || other.seq == seq)&&(identical(other.cameraId, cameraId) || other.cameraId == cameraId)&&(identical(other.cameraRemoved, cameraRemoved) || other.cameraRemoved == cameraRemoved)&&(identical(other.type, type) || other.type == type)&&const DeepCollectionEquality().equals(other.labels, _labels)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.modeAtEvent, modeAtEvent) || other.modeAtEvent == modeAtEvent)&&(identical(other.alerted, alerted) || other.alerted == alerted)&&(identical(other.backedUp, backedUp) || other.backedUp == backedUp)&&(identical(other.important, important) || other.important == important)&&(identical(other.thumbnail, thumbnail) || other.thumbnail == thumbnail)&&(identical(other.clip, clip) || other.clip == clip));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,seq,cameraId,cameraRemoved,type,const DeepCollectionEquality().hash(_labels),startedAt,endedAt,modeAtEvent,alerted,backedUp,important,thumbnail,clip);
}

@override
String toString() {
    return 'HubEvent(id: $id, seq: $seq, cameraId: $cameraId, cameraRemoved: $cameraRemoved, type: $type, labels: $labels, startedAt: $startedAt, endedAt: $endedAt, modeAtEvent: $modeAtEvent, alerted: $alerted, backedUp: $backedUp, important: $important, thumbnail: $thumbnail, clip: $clip)';
}


}

/// @nodoc
abstract mixin class _$HubEventCopyWith<$Res> implements $HubEventCopyWith<$Res> {
  factory _$HubEventCopyWith(_HubEvent value, $Res Function(_HubEvent) _then) = __$HubEventCopyWithImpl;
@override @useResult
$Res call({
 String id, int seq, String? cameraId, bool cameraRemoved, String type, List<String> labels, DateTime startedAt, DateTime? endedAt, String modeAtEvent, bool alerted, bool backedUp, bool important, bool thumbnail, Clip clip
});


@override $ClipCopyWith<$Res> get clip;

}
/// @nodoc
class __$HubEventCopyWithImpl<$Res>
    implements _$HubEventCopyWith<$Res> {
  __$HubEventCopyWithImpl(this._self, this._then);

  final _HubEvent _self;
  final $Res Function(_HubEvent) _then;

/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? seq = null,Object? cameraId = freezed,Object? cameraRemoved = null,Object? type = null,Object? labels = null,Object? startedAt = null,Object? endedAt = freezed,Object? modeAtEvent = null,Object? alerted = null,Object? backedUp = null,Object? important = null,Object? thumbnail = null,Object? clip = null,}) {
  return _then(_HubEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,cameraId: freezed == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String?,cameraRemoved: null == cameraRemoved ? _self.cameraRemoved : cameraRemoved // ignore: cast_nullable_to_non_nullable
as bool,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,labels: null == labels ? _self._labels : labels // ignore: cast_nullable_to_non_nullable
as List<String>,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,modeAtEvent: null == modeAtEvent ? _self.modeAtEvent : modeAtEvent // ignore: cast_nullable_to_non_nullable
as String,alerted: null == alerted ? _self.alerted : alerted // ignore: cast_nullable_to_non_nullable
as bool,backedUp: null == backedUp ? _self.backedUp : backedUp // ignore: cast_nullable_to_non_nullable
as bool,important: null == important ? _self.important : important // ignore: cast_nullable_to_non_nullable
as bool,thumbnail: null == thumbnail ? _self.thumbnail : thumbnail // ignore: cast_nullable_to_non_nullable
as bool,clip: null == clip ? _self.clip : clip // ignore: cast_nullable_to_non_nullable
as Clip,
  ));
}

/// Create a copy of HubEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClipCopyWith<$Res> get clip {
  
  return $ClipCopyWith<$Res>(_self.clip, (value) {
    return _then(_self.copyWith(clip: value));
  });
}
}


/// @nodoc
mixin _$Retention {

 int? get estimatedDays; String get basis; DateTime? get oldestClipAt;
/// Create a copy of Retention
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RetentionCopyWith<Retention> get copyWith => _$RetentionCopyWithImpl<Retention>(this as Retention, _$identity);

  /// Serializes this Retention to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Retention;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Retention&&(identical(other.estimatedDays, _this.estimatedDays) || other.estimatedDays == _this.estimatedDays)&&(identical(other.basis, _this.basis) || other.basis == _this.basis)&&(identical(other.oldestClipAt, _this.oldestClipAt) || other.oldestClipAt == _this.oldestClipAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Retention;
  return Object.hash(runtimeType,_this.estimatedDays,_this.basis,_this.oldestClipAt);
}

@override
String toString() {
  final _this = this as Retention;
  return 'Retention(estimatedDays: ${_this.estimatedDays}, basis: ${_this.basis}, oldestClipAt: ${_this.oldestClipAt})';
}


}

/// @nodoc
abstract mixin class $RetentionCopyWith<$Res>  {
  factory $RetentionCopyWith(Retention value, $Res Function(Retention) _then) = _$RetentionCopyWithImpl;
@useResult
$Res call({
 int? estimatedDays, String basis, DateTime? oldestClipAt
});




}
/// @nodoc
class _$RetentionCopyWithImpl<$Res>
    implements $RetentionCopyWith<$Res> {
  _$RetentionCopyWithImpl(this._self, this._then);

  final Retention _self;
  final $Res Function(Retention) _then;

/// Create a copy of Retention
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? estimatedDays = freezed,Object? basis = null,Object? oldestClipAt = freezed,}) {
  return _then(Retention(
estimatedDays: freezed == estimatedDays ? _self.estimatedDays : estimatedDays // ignore: cast_nullable_to_non_nullable
as int?,basis: null == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as String,oldestClipAt: freezed == oldestClipAt ? _self.oldestClipAt : oldestClipAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Retention].
extension RetentionPatterns on Retention {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Retention value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Retention() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Retention value)  $default,){
final _that = this;
switch (_that) {
case _Retention():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Retention value)?  $default,){
final _that = this;
switch (_that) {
case _Retention() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? estimatedDays,  String basis,  DateTime? oldestClipAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Retention() when $default != null:
return $default(_that.estimatedDays,_that.basis,_that.oldestClipAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? estimatedDays,  String basis,  DateTime? oldestClipAt)  $default,) {final _that = this;
switch (_that) {
case _Retention():
return $default(_that.estimatedDays,_that.basis,_that.oldestClipAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? estimatedDays,  String basis,  DateTime? oldestClipAt)?  $default,) {final _that = this;
switch (_that) {
case _Retention() when $default != null:
return $default(_that.estimatedDays,_that.basis,_that.oldestClipAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Retention implements Retention {
  const _Retention({this.estimatedDays, this.basis = 'last_7_days', this.oldestClipAt});
  factory _Retention.fromJson(Map<String, dynamic> json) => _$RetentionFromJson(json);

@override final  int? estimatedDays;
@override@JsonKey() final  String basis;
@override final  DateTime? oldestClipAt;

/// Create a copy of Retention
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RetentionCopyWith<_Retention> get copyWith => __$RetentionCopyWithImpl<_Retention>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RetentionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Retention&&(identical(other.estimatedDays, estimatedDays) || other.estimatedDays == estimatedDays)&&(identical(other.basis, basis) || other.basis == basis)&&(identical(other.oldestClipAt, oldestClipAt) || other.oldestClipAt == oldestClipAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,estimatedDays,basis,oldestClipAt);
}

@override
String toString() {
    return 'Retention(estimatedDays: $estimatedDays, basis: $basis, oldestClipAt: $oldestClipAt)';
}


}

/// @nodoc
abstract mixin class _$RetentionCopyWith<$Res> implements $RetentionCopyWith<$Res> {
  factory _$RetentionCopyWith(_Retention value, $Res Function(_Retention) _then) = __$RetentionCopyWithImpl;
@override @useResult
$Res call({
 int? estimatedDays, String basis, DateTime? oldestClipAt
});




}
/// @nodoc
class __$RetentionCopyWithImpl<$Res>
    implements _$RetentionCopyWith<$Res> {
  __$RetentionCopyWithImpl(this._self, this._then);

  final _Retention _self;
  final $Res Function(_Retention) _then;

/// Create a copy of Retention
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? estimatedDays = freezed,Object? basis = null,Object? oldestClipAt = freezed,}) {
  return _then(_Retention(
estimatedDays: freezed == estimatedDays ? _self.estimatedDays : estimatedDays // ignore: cast_nullable_to_non_nullable
as int?,basis: null == basis ? _self.basis : basis // ignore: cast_nullable_to_non_nullable
as String,oldestClipAt: freezed == oldestClipAt ? _self.oldestClipAt : oldestClipAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$StoragePolicy {

 int get cleanupAtPercent; int get cleanupToPercent;
/// Create a copy of StoragePolicy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StoragePolicyCopyWith<StoragePolicy> get copyWith => _$StoragePolicyCopyWithImpl<StoragePolicy>(this as StoragePolicy, _$identity);

  /// Serializes this StoragePolicy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StoragePolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StoragePolicy&&(identical(other.cleanupAtPercent, _this.cleanupAtPercent) || other.cleanupAtPercent == _this.cleanupAtPercent)&&(identical(other.cleanupToPercent, _this.cleanupToPercent) || other.cleanupToPercent == _this.cleanupToPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StoragePolicy;
  return Object.hash(runtimeType,_this.cleanupAtPercent,_this.cleanupToPercent);
}

@override
String toString() {
  final _this = this as StoragePolicy;
  return 'StoragePolicy(cleanupAtPercent: ${_this.cleanupAtPercent}, cleanupToPercent: ${_this.cleanupToPercent})';
}


}

/// @nodoc
abstract mixin class $StoragePolicyCopyWith<$Res>  {
  factory $StoragePolicyCopyWith(StoragePolicy value, $Res Function(StoragePolicy) _then) = _$StoragePolicyCopyWithImpl;
@useResult
$Res call({
 int cleanupAtPercent, int cleanupToPercent
});




}
/// @nodoc
class _$StoragePolicyCopyWithImpl<$Res>
    implements $StoragePolicyCopyWith<$Res> {
  _$StoragePolicyCopyWithImpl(this._self, this._then);

  final StoragePolicy _self;
  final $Res Function(StoragePolicy) _then;

/// Create a copy of StoragePolicy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cleanupAtPercent = null,Object? cleanupToPercent = null,}) {
  return _then(StoragePolicy(
cleanupAtPercent: null == cleanupAtPercent ? _self.cleanupAtPercent : cleanupAtPercent // ignore: cast_nullable_to_non_nullable
as int,cleanupToPercent: null == cleanupToPercent ? _self.cleanupToPercent : cleanupToPercent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StoragePolicy].
extension StoragePolicyPatterns on StoragePolicy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StoragePolicy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StoragePolicy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StoragePolicy value)  $default,){
final _that = this;
switch (_that) {
case _StoragePolicy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StoragePolicy value)?  $default,){
final _that = this;
switch (_that) {
case _StoragePolicy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int cleanupAtPercent,  int cleanupToPercent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StoragePolicy() when $default != null:
return $default(_that.cleanupAtPercent,_that.cleanupToPercent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int cleanupAtPercent,  int cleanupToPercent)  $default,) {final _that = this;
switch (_that) {
case _StoragePolicy():
return $default(_that.cleanupAtPercent,_that.cleanupToPercent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int cleanupAtPercent,  int cleanupToPercent)?  $default,) {final _that = this;
switch (_that) {
case _StoragePolicy() when $default != null:
return $default(_that.cleanupAtPercent,_that.cleanupToPercent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StoragePolicy implements StoragePolicy {
  const _StoragePolicy({this.cleanupAtPercent = 90, this.cleanupToPercent = 85});
  factory _StoragePolicy.fromJson(Map<String, dynamic> json) => _$StoragePolicyFromJson(json);

@override@JsonKey() final  int cleanupAtPercent;
@override@JsonKey() final  int cleanupToPercent;

/// Create a copy of StoragePolicy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StoragePolicyCopyWith<_StoragePolicy> get copyWith => __$StoragePolicyCopyWithImpl<_StoragePolicy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StoragePolicyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StoragePolicy&&(identical(other.cleanupAtPercent, cleanupAtPercent) || other.cleanupAtPercent == cleanupAtPercent)&&(identical(other.cleanupToPercent, cleanupToPercent) || other.cleanupToPercent == cleanupToPercent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,cleanupAtPercent,cleanupToPercent);
}

@override
String toString() {
    return 'StoragePolicy(cleanupAtPercent: $cleanupAtPercent, cleanupToPercent: $cleanupToPercent)';
}


}

/// @nodoc
abstract mixin class _$StoragePolicyCopyWith<$Res> implements $StoragePolicyCopyWith<$Res> {
  factory _$StoragePolicyCopyWith(_StoragePolicy value, $Res Function(_StoragePolicy) _then) = __$StoragePolicyCopyWithImpl;
@override @useResult
$Res call({
 int cleanupAtPercent, int cleanupToPercent
});




}
/// @nodoc
class __$StoragePolicyCopyWithImpl<$Res>
    implements _$StoragePolicyCopyWith<$Res> {
  __$StoragePolicyCopyWithImpl(this._self, this._then);

  final _StoragePolicy _self;
  final $Res Function(_StoragePolicy) _then;

/// Create a copy of StoragePolicy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cleanupAtPercent = null,Object? cleanupToPercent = null,}) {
  return _then(_StoragePolicy(
cleanupAtPercent: null == cleanupAtPercent ? _self.cleanupAtPercent : cleanupAtPercent // ignore: cast_nullable_to_non_nullable
as int,cleanupToPercent: null == cleanupToPercent ? _self.cleanupToPercent : cleanupToPercent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Storage {

 int get totalBytes; int get usedBytes; int get importantBytes; int get importantLimitBytes; String get cardHealth; Retention get retention; StoragePolicy get policy;
/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StorageCopyWith<Storage> get copyWith => _$StorageCopyWithImpl<Storage>(this as Storage, _$identity);

  /// Serializes this Storage to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Storage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Storage&&(identical(other.totalBytes, _this.totalBytes) || other.totalBytes == _this.totalBytes)&&(identical(other.usedBytes, _this.usedBytes) || other.usedBytes == _this.usedBytes)&&(identical(other.importantBytes, _this.importantBytes) || other.importantBytes == _this.importantBytes)&&(identical(other.importantLimitBytes, _this.importantLimitBytes) || other.importantLimitBytes == _this.importantLimitBytes)&&(identical(other.cardHealth, _this.cardHealth) || other.cardHealth == _this.cardHealth)&&(identical(other.retention, _this.retention) || other.retention == _this.retention)&&(identical(other.policy, _this.policy) || other.policy == _this.policy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Storage;
  return Object.hash(runtimeType,_this.totalBytes,_this.usedBytes,_this.importantBytes,_this.importantLimitBytes,_this.cardHealth,_this.retention,_this.policy);
}

@override
String toString() {
  final _this = this as Storage;
  return 'Storage(totalBytes: ${_this.totalBytes}, usedBytes: ${_this.usedBytes}, importantBytes: ${_this.importantBytes}, importantLimitBytes: ${_this.importantLimitBytes}, cardHealth: ${_this.cardHealth}, retention: ${_this.retention}, policy: ${_this.policy})';
}


}

/// @nodoc
abstract mixin class $StorageCopyWith<$Res>  {
  factory $StorageCopyWith(Storage value, $Res Function(Storage) _then) = _$StorageCopyWithImpl;
@useResult
$Res call({
 int totalBytes, int usedBytes, int importantBytes, int importantLimitBytes, String cardHealth, Retention retention, StoragePolicy policy
});


$RetentionCopyWith<$Res> get retention;$StoragePolicyCopyWith<$Res> get policy;

}
/// @nodoc
class _$StorageCopyWithImpl<$Res>
    implements $StorageCopyWith<$Res> {
  _$StorageCopyWithImpl(this._self, this._then);

  final Storage _self;
  final $Res Function(Storage) _then;

/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalBytes = null,Object? usedBytes = null,Object? importantBytes = null,Object? importantLimitBytes = null,Object? cardHealth = null,Object? retention = null,Object? policy = null,}) {
  return _then(Storage(
totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,importantBytes: null == importantBytes ? _self.importantBytes : importantBytes // ignore: cast_nullable_to_non_nullable
as int,importantLimitBytes: null == importantLimitBytes ? _self.importantLimitBytes : importantLimitBytes // ignore: cast_nullable_to_non_nullable
as int,cardHealth: null == cardHealth ? _self.cardHealth : cardHealth // ignore: cast_nullable_to_non_nullable
as String,retention: null == retention ? _self.retention : retention // ignore: cast_nullable_to_non_nullable
as Retention,policy: null == policy ? _self.policy : policy // ignore: cast_nullable_to_non_nullable
as StoragePolicy,
  ));
}
/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RetentionCopyWith<$Res> get retention {
  
  return $RetentionCopyWith<$Res>(_self.retention, (value) {
    return _then(_self.copyWith(retention: value));
  });
}/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoragePolicyCopyWith<$Res> get policy {
  
  return $StoragePolicyCopyWith<$Res>(_self.policy, (value) {
    return _then(_self.copyWith(policy: value));
  });
}
}


/// Adds pattern-matching-related methods to [Storage].
extension StoragePatterns on Storage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Storage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Storage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Storage value)  $default,){
final _that = this;
switch (_that) {
case _Storage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Storage value)?  $default,){
final _that = this;
switch (_that) {
case _Storage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalBytes,  int usedBytes,  int importantBytes,  int importantLimitBytes,  String cardHealth,  Retention retention,  StoragePolicy policy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Storage() when $default != null:
return $default(_that.totalBytes,_that.usedBytes,_that.importantBytes,_that.importantLimitBytes,_that.cardHealth,_that.retention,_that.policy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalBytes,  int usedBytes,  int importantBytes,  int importantLimitBytes,  String cardHealth,  Retention retention,  StoragePolicy policy)  $default,) {final _that = this;
switch (_that) {
case _Storage():
return $default(_that.totalBytes,_that.usedBytes,_that.importantBytes,_that.importantLimitBytes,_that.cardHealth,_that.retention,_that.policy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalBytes,  int usedBytes,  int importantBytes,  int importantLimitBytes,  String cardHealth,  Retention retention,  StoragePolicy policy)?  $default,) {final _that = this;
switch (_that) {
case _Storage() when $default != null:
return $default(_that.totalBytes,_that.usedBytes,_that.importantBytes,_that.importantLimitBytes,_that.cardHealth,_that.retention,_that.policy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Storage implements Storage {
  const _Storage({this.totalBytes = 0, this.usedBytes = 0, this.importantBytes = 0, this.importantLimitBytes = 0, this.cardHealth = 'good', this.retention = const Retention(), this.policy = const StoragePolicy()});
  factory _Storage.fromJson(Map<String, dynamic> json) => _$StorageFromJson(json);

@override@JsonKey() final  int totalBytes;
@override@JsonKey() final  int usedBytes;
@override@JsonKey() final  int importantBytes;
@override@JsonKey() final  int importantLimitBytes;
@override@JsonKey() final  String cardHealth;
@override@JsonKey() final  Retention retention;
@override@JsonKey() final  StoragePolicy policy;

/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StorageCopyWith<_Storage> get copyWith => __$StorageCopyWithImpl<_Storage>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StorageToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Storage&&(identical(other.totalBytes, totalBytes) || other.totalBytes == totalBytes)&&(identical(other.usedBytes, usedBytes) || other.usedBytes == usedBytes)&&(identical(other.importantBytes, importantBytes) || other.importantBytes == importantBytes)&&(identical(other.importantLimitBytes, importantLimitBytes) || other.importantLimitBytes == importantLimitBytes)&&(identical(other.cardHealth, cardHealth) || other.cardHealth == cardHealth)&&(identical(other.retention, retention) || other.retention == retention)&&(identical(other.policy, policy) || other.policy == policy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,totalBytes,usedBytes,importantBytes,importantLimitBytes,cardHealth,retention,policy);
}

@override
String toString() {
    return 'Storage(totalBytes: $totalBytes, usedBytes: $usedBytes, importantBytes: $importantBytes, importantLimitBytes: $importantLimitBytes, cardHealth: $cardHealth, retention: $retention, policy: $policy)';
}


}

/// @nodoc
abstract mixin class _$StorageCopyWith<$Res> implements $StorageCopyWith<$Res> {
  factory _$StorageCopyWith(_Storage value, $Res Function(_Storage) _then) = __$StorageCopyWithImpl;
@override @useResult
$Res call({
 int totalBytes, int usedBytes, int importantBytes, int importantLimitBytes, String cardHealth, Retention retention, StoragePolicy policy
});


@override $RetentionCopyWith<$Res> get retention;@override $StoragePolicyCopyWith<$Res> get policy;

}
/// @nodoc
class __$StorageCopyWithImpl<$Res>
    implements _$StorageCopyWith<$Res> {
  __$StorageCopyWithImpl(this._self, this._then);

  final _Storage _self;
  final $Res Function(_Storage) _then;

/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalBytes = null,Object? usedBytes = null,Object? importantBytes = null,Object? importantLimitBytes = null,Object? cardHealth = null,Object? retention = null,Object? policy = null,}) {
  return _then(_Storage(
totalBytes: null == totalBytes ? _self.totalBytes : totalBytes // ignore: cast_nullable_to_non_nullable
as int,usedBytes: null == usedBytes ? _self.usedBytes : usedBytes // ignore: cast_nullable_to_non_nullable
as int,importantBytes: null == importantBytes ? _self.importantBytes : importantBytes // ignore: cast_nullable_to_non_nullable
as int,importantLimitBytes: null == importantLimitBytes ? _self.importantLimitBytes : importantLimitBytes // ignore: cast_nullable_to_non_nullable
as int,cardHealth: null == cardHealth ? _self.cardHealth : cardHealth // ignore: cast_nullable_to_non_nullable
as String,retention: null == retention ? _self.retention : retention // ignore: cast_nullable_to_non_nullable
as Retention,policy: null == policy ? _self.policy : policy // ignore: cast_nullable_to_non_nullable
as StoragePolicy,
  ));
}

/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RetentionCopyWith<$Res> get retention {
  
  return $RetentionCopyWith<$Res>(_self.retention, (value) {
    return _then(_self.copyWith(retention: value));
  });
}/// Create a copy of Storage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoragePolicyCopyWith<$Res> get policy {
  
  return $StoragePolicyCopyWith<$Res>(_self.policy, (value) {
    return _then(_self.copyWith(policy: value));
  });
}
}


/// @nodoc
mixin _$LiveSession {

 String get sessionId; String get cameraId; String get transport; String get quality; int get estKbps; int get heartbeatIntervalS; int get idleTimeoutS; String? get sdpAnswer; String? get mjpegUrl; bool get nightVision;
/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveSessionCopyWith<LiveSession> get copyWith => _$LiveSessionCopyWithImpl<LiveSession>(this as LiveSession, _$identity);

  /// Serializes this LiveSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveSession&&(identical(other.sessionId, _this.sessionId) || other.sessionId == _this.sessionId)&&(identical(other.cameraId, _this.cameraId) || other.cameraId == _this.cameraId)&&(identical(other.transport, _this.transport) || other.transport == _this.transport)&&(identical(other.quality, _this.quality) || other.quality == _this.quality)&&(identical(other.estKbps, _this.estKbps) || other.estKbps == _this.estKbps)&&(identical(other.heartbeatIntervalS, _this.heartbeatIntervalS) || other.heartbeatIntervalS == _this.heartbeatIntervalS)&&(identical(other.idleTimeoutS, _this.idleTimeoutS) || other.idleTimeoutS == _this.idleTimeoutS)&&(identical(other.sdpAnswer, _this.sdpAnswer) || other.sdpAnswer == _this.sdpAnswer)&&(identical(other.mjpegUrl, _this.mjpegUrl) || other.mjpegUrl == _this.mjpegUrl)&&(identical(other.nightVision, _this.nightVision) || other.nightVision == _this.nightVision));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveSession;
  return Object.hash(runtimeType,_this.sessionId,_this.cameraId,_this.transport,_this.quality,_this.estKbps,_this.heartbeatIntervalS,_this.idleTimeoutS,_this.sdpAnswer,_this.mjpegUrl,_this.nightVision);
}

@override
String toString() {
  final _this = this as LiveSession;
  return 'LiveSession(sessionId: ${_this.sessionId}, cameraId: ${_this.cameraId}, transport: ${_this.transport}, quality: ${_this.quality}, estKbps: ${_this.estKbps}, heartbeatIntervalS: ${_this.heartbeatIntervalS}, idleTimeoutS: ${_this.idleTimeoutS}, sdpAnswer: ${_this.sdpAnswer}, mjpegUrl: ${_this.mjpegUrl}, nightVision: ${_this.nightVision})';
}


}

/// @nodoc
abstract mixin class $LiveSessionCopyWith<$Res>  {
  factory $LiveSessionCopyWith(LiveSession value, $Res Function(LiveSession) _then) = _$LiveSessionCopyWithImpl;
@useResult
$Res call({
 String sessionId, String cameraId, String transport, String quality, int estKbps, int heartbeatIntervalS, int idleTimeoutS, String? sdpAnswer, String? mjpegUrl, bool nightVision
});




}
/// @nodoc
class _$LiveSessionCopyWithImpl<$Res>
    implements $LiveSessionCopyWith<$Res> {
  _$LiveSessionCopyWithImpl(this._self, this._then);

  final LiveSession _self;
  final $Res Function(LiveSession) _then;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sessionId = null,Object? cameraId = null,Object? transport = null,Object? quality = null,Object? estKbps = null,Object? heartbeatIntervalS = null,Object? idleTimeoutS = null,Object? sdpAnswer = freezed,Object? mjpegUrl = freezed,Object? nightVision = null,}) {
  return _then(LiveSession(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,cameraId: null == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String,transport: null == transport ? _self.transport : transport // ignore: cast_nullable_to_non_nullable
as String,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as String,estKbps: null == estKbps ? _self.estKbps : estKbps // ignore: cast_nullable_to_non_nullable
as int,heartbeatIntervalS: null == heartbeatIntervalS ? _self.heartbeatIntervalS : heartbeatIntervalS // ignore: cast_nullable_to_non_nullable
as int,idleTimeoutS: null == idleTimeoutS ? _self.idleTimeoutS : idleTimeoutS // ignore: cast_nullable_to_non_nullable
as int,sdpAnswer: freezed == sdpAnswer ? _self.sdpAnswer : sdpAnswer // ignore: cast_nullable_to_non_nullable
as String?,mjpegUrl: freezed == mjpegUrl ? _self.mjpegUrl : mjpegUrl // ignore: cast_nullable_to_non_nullable
as String?,nightVision: null == nightVision ? _self.nightVision : nightVision // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveSession].
extension LiveSessionPatterns on LiveSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveSession value)  $default,){
final _that = this;
switch (_that) {
case _LiveSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveSession value)?  $default,){
final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sessionId,  String cameraId,  String transport,  String quality,  int estKbps,  int heartbeatIntervalS,  int idleTimeoutS,  String? sdpAnswer,  String? mjpegUrl,  bool nightVision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
return $default(_that.sessionId,_that.cameraId,_that.transport,_that.quality,_that.estKbps,_that.heartbeatIntervalS,_that.idleTimeoutS,_that.sdpAnswer,_that.mjpegUrl,_that.nightVision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sessionId,  String cameraId,  String transport,  String quality,  int estKbps,  int heartbeatIntervalS,  int idleTimeoutS,  String? sdpAnswer,  String? mjpegUrl,  bool nightVision)  $default,) {final _that = this;
switch (_that) {
case _LiveSession():
return $default(_that.sessionId,_that.cameraId,_that.transport,_that.quality,_that.estKbps,_that.heartbeatIntervalS,_that.idleTimeoutS,_that.sdpAnswer,_that.mjpegUrl,_that.nightVision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sessionId,  String cameraId,  String transport,  String quality,  int estKbps,  int heartbeatIntervalS,  int idleTimeoutS,  String? sdpAnswer,  String? mjpegUrl,  bool nightVision)?  $default,) {final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
return $default(_that.sessionId,_that.cameraId,_that.transport,_that.quality,_that.estKbps,_that.heartbeatIntervalS,_that.idleTimeoutS,_that.sdpAnswer,_that.mjpegUrl,_that.nightVision);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveSession implements LiveSession {
  const _LiveSession({required this.sessionId, required this.cameraId, required this.transport, required this.quality, this.estKbps = 0, this.heartbeatIntervalS = 5, this.idleTimeoutS = 15, this.sdpAnswer, this.mjpegUrl, this.nightVision = false});
  factory _LiveSession.fromJson(Map<String, dynamic> json) => _$LiveSessionFromJson(json);

@override final  String sessionId;
@override final  String cameraId;
@override final  String transport;
@override final  String quality;
@override@JsonKey() final  int estKbps;
@override@JsonKey() final  int heartbeatIntervalS;
@override@JsonKey() final  int idleTimeoutS;
@override final  String? sdpAnswer;
@override final  String? mjpegUrl;
@override@JsonKey() final  bool nightVision;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveSessionCopyWith<_LiveSession> get copyWith => __$LiveSessionCopyWithImpl<_LiveSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveSession&&(identical(other.sessionId, sessionId) || other.sessionId == sessionId)&&(identical(other.cameraId, cameraId) || other.cameraId == cameraId)&&(identical(other.transport, transport) || other.transport == transport)&&(identical(other.quality, quality) || other.quality == quality)&&(identical(other.estKbps, estKbps) || other.estKbps == estKbps)&&(identical(other.heartbeatIntervalS, heartbeatIntervalS) || other.heartbeatIntervalS == heartbeatIntervalS)&&(identical(other.idleTimeoutS, idleTimeoutS) || other.idleTimeoutS == idleTimeoutS)&&(identical(other.sdpAnswer, sdpAnswer) || other.sdpAnswer == sdpAnswer)&&(identical(other.mjpegUrl, mjpegUrl) || other.mjpegUrl == mjpegUrl)&&(identical(other.nightVision, nightVision) || other.nightVision == nightVision));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sessionId,cameraId,transport,quality,estKbps,heartbeatIntervalS,idleTimeoutS,sdpAnswer,mjpegUrl,nightVision);
}

@override
String toString() {
    return 'LiveSession(sessionId: $sessionId, cameraId: $cameraId, transport: $transport, quality: $quality, estKbps: $estKbps, heartbeatIntervalS: $heartbeatIntervalS, idleTimeoutS: $idleTimeoutS, sdpAnswer: $sdpAnswer, mjpegUrl: $mjpegUrl, nightVision: $nightVision)';
}


}

/// @nodoc
abstract mixin class _$LiveSessionCopyWith<$Res> implements $LiveSessionCopyWith<$Res> {
  factory _$LiveSessionCopyWith(_LiveSession value, $Res Function(_LiveSession) _then) = __$LiveSessionCopyWithImpl;
@override @useResult
$Res call({
 String sessionId, String cameraId, String transport, String quality, int estKbps, int heartbeatIntervalS, int idleTimeoutS, String? sdpAnswer, String? mjpegUrl, bool nightVision
});




}
/// @nodoc
class __$LiveSessionCopyWithImpl<$Res>
    implements _$LiveSessionCopyWith<$Res> {
  __$LiveSessionCopyWithImpl(this._self, this._then);

  final _LiveSession _self;
  final $Res Function(_LiveSession) _then;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sessionId = null,Object? cameraId = null,Object? transport = null,Object? quality = null,Object? estKbps = null,Object? heartbeatIntervalS = null,Object? idleTimeoutS = null,Object? sdpAnswer = freezed,Object? mjpegUrl = freezed,Object? nightVision = null,}) {
  return _then(_LiveSession(
sessionId: null == sessionId ? _self.sessionId : sessionId // ignore: cast_nullable_to_non_nullable
as String,cameraId: null == cameraId ? _self.cameraId : cameraId // ignore: cast_nullable_to_non_nullable
as String,transport: null == transport ? _self.transport : transport // ignore: cast_nullable_to_non_nullable
as String,quality: null == quality ? _self.quality : quality // ignore: cast_nullable_to_non_nullable
as String,estKbps: null == estKbps ? _self.estKbps : estKbps // ignore: cast_nullable_to_non_nullable
as int,heartbeatIntervalS: null == heartbeatIntervalS ? _self.heartbeatIntervalS : heartbeatIntervalS // ignore: cast_nullable_to_non_nullable
as int,idleTimeoutS: null == idleTimeoutS ? _self.idleTimeoutS : idleTimeoutS // ignore: cast_nullable_to_non_nullable
as int,sdpAnswer: freezed == sdpAnswer ? _self.sdpAnswer : sdpAnswer // ignore: cast_nullable_to_non_nullable
as String?,mjpegUrl: freezed == mjpegUrl ? _self.mjpegUrl : mjpegUrl // ignore: cast_nullable_to_non_nullable
as String?,nightVision: null == nightVision ? _self.nightVision : nightVision // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$EmergencyContact {

 String get name; String get phone;
/// Create a copy of EmergencyContact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmergencyContactCopyWith<EmergencyContact> get copyWith => _$EmergencyContactCopyWithImpl<EmergencyContact>(this as EmergencyContact, _$identity);

  /// Serializes this EmergencyContact to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EmergencyContact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmergencyContact&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.phone, _this.phone) || other.phone == _this.phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EmergencyContact;
  return Object.hash(runtimeType,_this.name,_this.phone);
}

@override
String toString() {
  final _this = this as EmergencyContact;
  return 'EmergencyContact(name: ${_this.name}, phone: ${_this.phone})';
}


}

/// @nodoc
abstract mixin class $EmergencyContactCopyWith<$Res>  {
  factory $EmergencyContactCopyWith(EmergencyContact value, $Res Function(EmergencyContact) _then) = _$EmergencyContactCopyWithImpl;
@useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class _$EmergencyContactCopyWithImpl<$Res>
    implements $EmergencyContactCopyWith<$Res> {
  _$EmergencyContactCopyWithImpl(this._self, this._then);

  final EmergencyContact _self;
  final $Res Function(EmergencyContact) _then;

/// Create a copy of EmergencyContact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? phone = null,}) {
  return _then(EmergencyContact(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [EmergencyContact].
extension EmergencyContactPatterns on EmergencyContact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmergencyContact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmergencyContact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmergencyContact value)  $default,){
final _that = this;
switch (_that) {
case _EmergencyContact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmergencyContact value)?  $default,){
final _that = this;
switch (_that) {
case _EmergencyContact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String phone)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmergencyContact() when $default != null:
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String phone)  $default,) {final _that = this;
switch (_that) {
case _EmergencyContact():
return $default(_that.name,_that.phone);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String phone)?  $default,) {final _that = this;
switch (_that) {
case _EmergencyContact() when $default != null:
return $default(_that.name,_that.phone);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EmergencyContact implements EmergencyContact {
  const _EmergencyContact({this.name = '', this.phone = ''});
  factory _EmergencyContact.fromJson(Map<String, dynamic> json) => _$EmergencyContactFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String phone;

/// Create a copy of EmergencyContact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmergencyContactCopyWith<_EmergencyContact> get copyWith => __$EmergencyContactCopyWithImpl<_EmergencyContact>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EmergencyContactToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmergencyContact&&(identical(other.name, name) || other.name == name)&&(identical(other.phone, phone) || other.phone == phone));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,phone);
}

@override
String toString() {
    return 'EmergencyContact(name: $name, phone: $phone)';
}


}

/// @nodoc
abstract mixin class _$EmergencyContactCopyWith<$Res> implements $EmergencyContactCopyWith<$Res> {
  factory _$EmergencyContactCopyWith(_EmergencyContact value, $Res Function(_EmergencyContact) _then) = __$EmergencyContactCopyWithImpl;
@override @useResult
$Res call({
 String name, String phone
});




}
/// @nodoc
class __$EmergencyContactCopyWithImpl<$Res>
    implements _$EmergencyContactCopyWith<$Res> {
  __$EmergencyContactCopyWithImpl(this._self, this._then);

  final _EmergencyContact _self;
  final $Res Function(_EmergencyContact) _then;

/// Create a copy of EmergencyContact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? phone = null,}) {
  return _then(_EmergencyContact(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Profile {

 String get uid; String get email; bool get emailVerified; String get displayName; String get phone; String? get photoUrl; EmergencyContact? get emergencyContact;
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileCopyWith<Profile> get copyWith => _$ProfileCopyWithImpl<Profile>(this as Profile, _$identity);

  /// Serializes this Profile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Profile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Profile&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.emailVerified, _this.emailVerified) || other.emailVerified == _this.emailVerified)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.emergencyContact, _this.emergencyContact) || other.emergencyContact == _this.emergencyContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Profile;
  return Object.hash(runtimeType,_this.uid,_this.email,_this.emailVerified,_this.displayName,_this.phone,_this.photoUrl,_this.emergencyContact);
}

@override
String toString() {
  final _this = this as Profile;
  return 'Profile(uid: ${_this.uid}, email: ${_this.email}, emailVerified: ${_this.emailVerified}, displayName: ${_this.displayName}, phone: ${_this.phone}, photoUrl: ${_this.photoUrl}, emergencyContact: ${_this.emergencyContact})';
}


}

/// @nodoc
abstract mixin class $ProfileCopyWith<$Res>  {
  factory $ProfileCopyWith(Profile value, $Res Function(Profile) _then) = _$ProfileCopyWithImpl;
@useResult
$Res call({
 String uid, String email, bool emailVerified, String displayName, String phone, String? photoUrl, EmergencyContact? emergencyContact
});


$EmergencyContactCopyWith<$Res>? get emergencyContact;

}
/// @nodoc
class _$ProfileCopyWithImpl<$Res>
    implements $ProfileCopyWith<$Res> {
  _$ProfileCopyWithImpl(this._self, this._then);

  final Profile _self;
  final $Res Function(Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? email = null,Object? emailVerified = null,Object? displayName = null,Object? phone = null,Object? photoUrl = freezed,Object? emergencyContact = freezed,}) {
  return _then(Profile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,emergencyContact: freezed == emergencyContact ? _self.emergencyContact : emergencyContact // ignore: cast_nullable_to_non_nullable
as EmergencyContact?,
  ));
}
/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmergencyContactCopyWith<$Res>? get emergencyContact {
    if (_self.emergencyContact == null) {
    return null;
  }

  return $EmergencyContactCopyWith<$Res>(_self.emergencyContact!, (value) {
    return _then(_self.copyWith(emergencyContact: value));
  });
}
}


/// Adds pattern-matching-related methods to [Profile].
extension ProfilePatterns on Profile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Profile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Profile value)  $default,){
final _that = this;
switch (_that) {
case _Profile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Profile value)?  $default,){
final _that = this;
switch (_that) {
case _Profile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String email,  bool emailVerified,  String displayName,  String phone,  String? photoUrl,  EmergencyContact? emergencyContact)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.uid,_that.email,_that.emailVerified,_that.displayName,_that.phone,_that.photoUrl,_that.emergencyContact);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String email,  bool emailVerified,  String displayName,  String phone,  String? photoUrl,  EmergencyContact? emergencyContact)  $default,) {final _that = this;
switch (_that) {
case _Profile():
return $default(_that.uid,_that.email,_that.emailVerified,_that.displayName,_that.phone,_that.photoUrl,_that.emergencyContact);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String email,  bool emailVerified,  String displayName,  String phone,  String? photoUrl,  EmergencyContact? emergencyContact)?  $default,) {final _that = this;
switch (_that) {
case _Profile() when $default != null:
return $default(_that.uid,_that.email,_that.emailVerified,_that.displayName,_that.phone,_that.photoUrl,_that.emergencyContact);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Profile implements Profile {
  const _Profile({required this.uid, this.email = '', this.emailVerified = false, this.displayName = '', this.phone = '', this.photoUrl, this.emergencyContact});
  factory _Profile.fromJson(Map<String, dynamic> json) => _$ProfileFromJson(json);

@override final  String uid;
@override@JsonKey() final  String email;
@override@JsonKey() final  bool emailVerified;
@override@JsonKey() final  String displayName;
@override@JsonKey() final  String phone;
@override final  String? photoUrl;
@override final  EmergencyContact? emergencyContact;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileCopyWith<_Profile> get copyWith => __$ProfileCopyWithImpl<_Profile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Profile&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.email, email) || other.email == email)&&(identical(other.emailVerified, emailVerified) || other.emailVerified == emailVerified)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.emergencyContact, emergencyContact) || other.emergencyContact == emergencyContact));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,email,emailVerified,displayName,phone,photoUrl,emergencyContact);
}

@override
String toString() {
    return 'Profile(uid: $uid, email: $email, emailVerified: $emailVerified, displayName: $displayName, phone: $phone, photoUrl: $photoUrl, emergencyContact: $emergencyContact)';
}


}

/// @nodoc
abstract mixin class _$ProfileCopyWith<$Res> implements $ProfileCopyWith<$Res> {
  factory _$ProfileCopyWith(_Profile value, $Res Function(_Profile) _then) = __$ProfileCopyWithImpl;
@override @useResult
$Res call({
 String uid, String email, bool emailVerified, String displayName, String phone, String? photoUrl, EmergencyContact? emergencyContact
});


@override $EmergencyContactCopyWith<$Res>? get emergencyContact;

}
/// @nodoc
class __$ProfileCopyWithImpl<$Res>
    implements _$ProfileCopyWith<$Res> {
  __$ProfileCopyWithImpl(this._self, this._then);

  final _Profile _self;
  final $Res Function(_Profile) _then;

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? email = null,Object? emailVerified = null,Object? displayName = null,Object? phone = null,Object? photoUrl = freezed,Object? emergencyContact = freezed,}) {
  return _then(_Profile(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,emailVerified: null == emailVerified ? _self.emailVerified : emailVerified // ignore: cast_nullable_to_non_nullable
as bool,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,emergencyContact: freezed == emergencyContact ? _self.emergencyContact : emergencyContact // ignore: cast_nullable_to_non_nullable
as EmergencyContact?,
  ));
}

/// Create a copy of Profile
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmergencyContactCopyWith<$Res>? get emergencyContact {
    if (_self.emergencyContact == null) {
    return null;
  }

  return $EmergencyContactCopyWith<$Res>(_self.emergencyContact!, (value) {
    return _then(_self.copyWith(emergencyContact: value));
  });
}
}


/// @nodoc
mixin _$MyHub {

 String get hubId; String get name; String get role; bool get online; DateTime? get lastSeenAt; String get certSha256; bool get notifyHubOffline;
/// Create a copy of MyHub
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyHubCopyWith<MyHub> get copyWith => _$MyHubCopyWithImpl<MyHub>(this as MyHub, _$identity);

  /// Serializes this MyHub to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as MyHub;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyHub&&(identical(other.hubId, _this.hubId) || other.hubId == _this.hubId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.online, _this.online) || other.online == _this.online)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&(identical(other.certSha256, _this.certSha256) || other.certSha256 == _this.certSha256)&&(identical(other.notifyHubOffline, _this.notifyHubOffline) || other.notifyHubOffline == _this.notifyHubOffline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyHub;
  return Object.hash(runtimeType,_this.hubId,_this.name,_this.role,_this.online,_this.lastSeenAt,_this.certSha256,_this.notifyHubOffline);
}

@override
String toString() {
  final _this = this as MyHub;
  return 'MyHub(hubId: ${_this.hubId}, name: ${_this.name}, role: ${_this.role}, online: ${_this.online}, lastSeenAt: ${_this.lastSeenAt}, certSha256: ${_this.certSha256}, notifyHubOffline: ${_this.notifyHubOffline})';
}


}

/// @nodoc
abstract mixin class $MyHubCopyWith<$Res>  {
  factory $MyHubCopyWith(MyHub value, $Res Function(MyHub) _then) = _$MyHubCopyWithImpl;
@useResult
$Res call({
 String hubId, String name, String role, bool online, DateTime? lastSeenAt, String certSha256, bool notifyHubOffline
});




}
/// @nodoc
class _$MyHubCopyWithImpl<$Res>
    implements $MyHubCopyWith<$Res> {
  _$MyHubCopyWithImpl(this._self, this._then);

  final MyHub _self;
  final $Res Function(MyHub) _then;

/// Create a copy of MyHub
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? hubId = null,Object? name = null,Object? role = null,Object? online = null,Object? lastSeenAt = freezed,Object? certSha256 = null,Object? notifyHubOffline = null,}) {
  return _then(MyHub(
hubId: null == hubId ? _self.hubId : hubId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,certSha256: null == certSha256 ? _self.certSha256 : certSha256 // ignore: cast_nullable_to_non_nullable
as String,notifyHubOffline: null == notifyHubOffline ? _self.notifyHubOffline : notifyHubOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [MyHub].
extension MyHubPatterns on MyHub {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyHub value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyHub() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyHub value)  $default,){
final _that = this;
switch (_that) {
case _MyHub():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyHub value)?  $default,){
final _that = this;
switch (_that) {
case _MyHub() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String hubId,  String name,  String role,  bool online,  DateTime? lastSeenAt,  String certSha256,  bool notifyHubOffline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyHub() when $default != null:
return $default(_that.hubId,_that.name,_that.role,_that.online,_that.lastSeenAt,_that.certSha256,_that.notifyHubOffline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String hubId,  String name,  String role,  bool online,  DateTime? lastSeenAt,  String certSha256,  bool notifyHubOffline)  $default,) {final _that = this;
switch (_that) {
case _MyHub():
return $default(_that.hubId,_that.name,_that.role,_that.online,_that.lastSeenAt,_that.certSha256,_that.notifyHubOffline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String hubId,  String name,  String role,  bool online,  DateTime? lastSeenAt,  String certSha256,  bool notifyHubOffline)?  $default,) {final _that = this;
switch (_that) {
case _MyHub() when $default != null:
return $default(_that.hubId,_that.name,_that.role,_that.online,_that.lastSeenAt,_that.certSha256,_that.notifyHubOffline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MyHub implements MyHub {
  const _MyHub({required this.hubId, this.name = '', required this.role, this.online = false, this.lastSeenAt, this.certSha256 = '', this.notifyHubOffline = true});
  factory _MyHub.fromJson(Map<String, dynamic> json) => _$MyHubFromJson(json);

@override final  String hubId;
@override@JsonKey() final  String name;
@override final  String role;
@override@JsonKey() final  bool online;
@override final  DateTime? lastSeenAt;
@override@JsonKey() final  String certSha256;
@override@JsonKey() final  bool notifyHubOffline;

/// Create a copy of MyHub
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyHubCopyWith<_MyHub> get copyWith => __$MyHubCopyWithImpl<_MyHub>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MyHubToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyHub&&(identical(other.hubId, hubId) || other.hubId == hubId)&&(identical(other.name, name) || other.name == name)&&(identical(other.role, role) || other.role == role)&&(identical(other.online, online) || other.online == online)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.certSha256, certSha256) || other.certSha256 == certSha256)&&(identical(other.notifyHubOffline, notifyHubOffline) || other.notifyHubOffline == notifyHubOffline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,hubId,name,role,online,lastSeenAt,certSha256,notifyHubOffline);
}

@override
String toString() {
    return 'MyHub(hubId: $hubId, name: $name, role: $role, online: $online, lastSeenAt: $lastSeenAt, certSha256: $certSha256, notifyHubOffline: $notifyHubOffline)';
}


}

/// @nodoc
abstract mixin class _$MyHubCopyWith<$Res> implements $MyHubCopyWith<$Res> {
  factory _$MyHubCopyWith(_MyHub value, $Res Function(_MyHub) _then) = __$MyHubCopyWithImpl;
@override @useResult
$Res call({
 String hubId, String name, String role, bool online, DateTime? lastSeenAt, String certSha256, bool notifyHubOffline
});




}
/// @nodoc
class __$MyHubCopyWithImpl<$Res>
    implements _$MyHubCopyWith<$Res> {
  __$MyHubCopyWithImpl(this._self, this._then);

  final _MyHub _self;
  final $Res Function(_MyHub) _then;

/// Create a copy of MyHub
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? hubId = null,Object? name = null,Object? role = null,Object? online = null,Object? lastSeenAt = freezed,Object? certSha256 = null,Object? notifyHubOffline = null,}) {
  return _then(_MyHub(
hubId: null == hubId ? _self.hubId : hubId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,lastSeenAt: freezed == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime?,certSha256: null == certSha256 ? _self.certSha256 : certSha256 // ignore: cast_nullable_to_non_nullable
as String,notifyHubOffline: null == notifyHubOffline ? _self.notifyHubOffline : notifyHubOffline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$Member {

 String get uid; String get displayName; String get email; String? get photoUrl; String get role; DateTime? get joinedAt;
/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberCopyWith<Member> get copyWith => _$MemberCopyWithImpl<Member>(this as Member, _$identity);

  /// Serializes this Member to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Member;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Member&&(identical(other.uid, _this.uid) || other.uid == _this.uid)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Member;
  return Object.hash(runtimeType,_this.uid,_this.displayName,_this.email,_this.photoUrl,_this.role,_this.joinedAt);
}

@override
String toString() {
  final _this = this as Member;
  return 'Member(uid: ${_this.uid}, displayName: ${_this.displayName}, email: ${_this.email}, photoUrl: ${_this.photoUrl}, role: ${_this.role}, joinedAt: ${_this.joinedAt})';
}


}

/// @nodoc
abstract mixin class $MemberCopyWith<$Res>  {
  factory $MemberCopyWith(Member value, $Res Function(Member) _then) = _$MemberCopyWithImpl;
@useResult
$Res call({
 String uid, String displayName, String email, String? photoUrl, String role, DateTime? joinedAt
});




}
/// @nodoc
class _$MemberCopyWithImpl<$Res>
    implements $MemberCopyWith<$Res> {
  _$MemberCopyWithImpl(this._self, this._then);

  final Member _self;
  final $Res Function(Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? uid = null,Object? displayName = null,Object? email = null,Object? photoUrl = freezed,Object? role = null,Object? joinedAt = freezed,}) {
  return _then(Member(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Member].
extension MemberPatterns on Member {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Member value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Member value)  $default,){
final _that = this;
switch (_that) {
case _Member():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Member value)?  $default,){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String uid,  String displayName,  String email,  String? photoUrl,  String role,  DateTime? joinedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.uid,_that.displayName,_that.email,_that.photoUrl,_that.role,_that.joinedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String uid,  String displayName,  String email,  String? photoUrl,  String role,  DateTime? joinedAt)  $default,) {final _that = this;
switch (_that) {
case _Member():
return $default(_that.uid,_that.displayName,_that.email,_that.photoUrl,_that.role,_that.joinedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String uid,  String displayName,  String email,  String? photoUrl,  String role,  DateTime? joinedAt)?  $default,) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.uid,_that.displayName,_that.email,_that.photoUrl,_that.role,_that.joinedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Member implements Member {
  const _Member({required this.uid, this.displayName = '', this.email = '', this.photoUrl, required this.role, this.joinedAt});
  factory _Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

@override final  String uid;
@override@JsonKey() final  String displayName;
@override@JsonKey() final  String email;
@override final  String? photoUrl;
@override final  String role;
@override final  DateTime? joinedAt;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberCopyWith<_Member> get copyWith => __$MemberCopyWithImpl<_Member>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Member&&(identical(other.uid, uid) || other.uid == uid)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.email, email) || other.email == email)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.role, role) || other.role == role)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,uid,displayName,email,photoUrl,role,joinedAt);
}

@override
String toString() {
    return 'Member(uid: $uid, displayName: $displayName, email: $email, photoUrl: $photoUrl, role: $role, joinedAt: $joinedAt)';
}


}

/// @nodoc
abstract mixin class _$MemberCopyWith<$Res> implements $MemberCopyWith<$Res> {
  factory _$MemberCopyWith(_Member value, $Res Function(_Member) _then) = __$MemberCopyWithImpl;
@override @useResult
$Res call({
 String uid, String displayName, String email, String? photoUrl, String role, DateTime? joinedAt
});




}
/// @nodoc
class __$MemberCopyWithImpl<$Res>
    implements _$MemberCopyWith<$Res> {
  __$MemberCopyWithImpl(this._self, this._then);

  final _Member _self;
  final $Res Function(_Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? uid = null,Object? displayName = null,Object? email = null,Object? photoUrl = freezed,Object? role = null,Object? joinedAt = freezed,}) {
  return _then(_Member(
uid: null == uid ? _self.uid : uid // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$InvitedBy {

 String get displayName;
/// Create a copy of InvitedBy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvitedByCopyWith<InvitedBy> get copyWith => _$InvitedByCopyWithImpl<InvitedBy>(this as InvitedBy, _$identity);

  /// Serializes this InvitedBy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvitedBy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvitedBy&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvitedBy;
  return Object.hash(runtimeType,_this.displayName);
}

@override
String toString() {
  final _this = this as InvitedBy;
  return 'InvitedBy(displayName: ${_this.displayName})';
}


}

/// @nodoc
abstract mixin class $InvitedByCopyWith<$Res>  {
  factory $InvitedByCopyWith(InvitedBy value, $Res Function(InvitedBy) _then) = _$InvitedByCopyWithImpl;
@useResult
$Res call({
 String displayName
});




}
/// @nodoc
class _$InvitedByCopyWithImpl<$Res>
    implements $InvitedByCopyWith<$Res> {
  _$InvitedByCopyWithImpl(this._self, this._then);

  final InvitedBy _self;
  final $Res Function(InvitedBy) _then;

/// Create a copy of InvitedBy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,}) {
  return _then(InvitedBy(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InvitedBy].
extension InvitedByPatterns on InvitedBy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvitedBy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvitedBy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvitedBy value)  $default,){
final _that = this;
switch (_that) {
case _InvitedBy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvitedBy value)?  $default,){
final _that = this;
switch (_that) {
case _InvitedBy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvitedBy() when $default != null:
return $default(_that.displayName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName)  $default,) {final _that = this;
switch (_that) {
case _InvitedBy():
return $default(_that.displayName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName)?  $default,) {final _that = this;
switch (_that) {
case _InvitedBy() when $default != null:
return $default(_that.displayName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvitedBy implements InvitedBy {
  const _InvitedBy({this.displayName = ''});
  factory _InvitedBy.fromJson(Map<String, dynamic> json) => _$InvitedByFromJson(json);

@override@JsonKey() final  String displayName;

/// Create a copy of InvitedBy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvitedByCopyWith<_InvitedBy> get copyWith => __$InvitedByCopyWithImpl<_InvitedBy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvitedByToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvitedBy&&(identical(other.displayName, displayName) || other.displayName == displayName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,displayName);
}

@override
String toString() {
    return 'InvitedBy(displayName: $displayName)';
}


}

/// @nodoc
abstract mixin class _$InvitedByCopyWith<$Res> implements $InvitedByCopyWith<$Res> {
  factory _$InvitedByCopyWith(_InvitedBy value, $Res Function(_InvitedBy) _then) = __$InvitedByCopyWithImpl;
@override @useResult
$Res call({
 String displayName
});




}
/// @nodoc
class __$InvitedByCopyWithImpl<$Res>
    implements _$InvitedByCopyWith<$Res> {
  __$InvitedByCopyWithImpl(this._self, this._then);

  final _InvitedBy _self;
  final $Res Function(_InvitedBy) _then;

/// Create a copy of InvitedBy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,}) {
  return _then(_InvitedBy(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$Invite {

 String get id; String get hubId; String get hubName; String get email; String get role; String get status; InvitedBy get invitedBy; DateTime? get expiresAt; String get link;
/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteCopyWith<Invite> get copyWith => _$InviteCopyWithImpl<Invite>(this as Invite, _$identity);

  /// Serializes this Invite to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Invite;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Invite&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.hubId, _this.hubId) || other.hubId == _this.hubId)&&(identical(other.hubName, _this.hubName) || other.hubName == _this.hubName)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.invitedBy, _this.invitedBy) || other.invitedBy == _this.invitedBy)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.link, _this.link) || other.link == _this.link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Invite;
  return Object.hash(runtimeType,_this.id,_this.hubId,_this.hubName,_this.email,_this.role,_this.status,_this.invitedBy,_this.expiresAt,_this.link);
}

@override
String toString() {
  final _this = this as Invite;
  return 'Invite(id: ${_this.id}, hubId: ${_this.hubId}, hubName: ${_this.hubName}, email: ${_this.email}, role: ${_this.role}, status: ${_this.status}, invitedBy: ${_this.invitedBy}, expiresAt: ${_this.expiresAt}, link: ${_this.link})';
}


}

/// @nodoc
abstract mixin class $InviteCopyWith<$Res>  {
  factory $InviteCopyWith(Invite value, $Res Function(Invite) _then) = _$InviteCopyWithImpl;
@useResult
$Res call({
 String id, String hubId, String hubName, String email, String role, String status, InvitedBy invitedBy, DateTime? expiresAt, String link
});


$InvitedByCopyWith<$Res> get invitedBy;

}
/// @nodoc
class _$InviteCopyWithImpl<$Res>
    implements $InviteCopyWith<$Res> {
  _$InviteCopyWithImpl(this._self, this._then);

  final Invite _self;
  final $Res Function(Invite) _then;

/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? hubId = null,Object? hubName = null,Object? email = null,Object? role = null,Object? status = null,Object? invitedBy = null,Object? expiresAt = freezed,Object? link = null,}) {
  return _then(Invite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hubId: null == hubId ? _self.hubId : hubId // ignore: cast_nullable_to_non_nullable
as String,hubName: null == hubName ? _self.hubName : hubName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,invitedBy: null == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as InvitedBy,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvitedByCopyWith<$Res> get invitedBy {
  
  return $InvitedByCopyWith<$Res>(_self.invitedBy, (value) {
    return _then(_self.copyWith(invitedBy: value));
  });
}
}


/// Adds pattern-matching-related methods to [Invite].
extension InvitePatterns on Invite {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Invite value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Invite() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Invite value)  $default,){
final _that = this;
switch (_that) {
case _Invite():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Invite value)?  $default,){
final _that = this;
switch (_that) {
case _Invite() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String hubId,  String hubName,  String email,  String role,  String status,  InvitedBy invitedBy,  DateTime? expiresAt,  String link)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Invite() when $default != null:
return $default(_that.id,_that.hubId,_that.hubName,_that.email,_that.role,_that.status,_that.invitedBy,_that.expiresAt,_that.link);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String hubId,  String hubName,  String email,  String role,  String status,  InvitedBy invitedBy,  DateTime? expiresAt,  String link)  $default,) {final _that = this;
switch (_that) {
case _Invite():
return $default(_that.id,_that.hubId,_that.hubName,_that.email,_that.role,_that.status,_that.invitedBy,_that.expiresAt,_that.link);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String hubId,  String hubName,  String email,  String role,  String status,  InvitedBy invitedBy,  DateTime? expiresAt,  String link)?  $default,) {final _that = this;
switch (_that) {
case _Invite() when $default != null:
return $default(_that.id,_that.hubId,_that.hubName,_that.email,_that.role,_that.status,_that.invitedBy,_that.expiresAt,_that.link);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Invite implements Invite {
  const _Invite({required this.id, required this.hubId, this.hubName = '', this.email = '', required this.role, this.status = 'pending', this.invitedBy = const InvitedBy(), this.expiresAt, this.link = ''});
  factory _Invite.fromJson(Map<String, dynamic> json) => _$InviteFromJson(json);

@override final  String id;
@override final  String hubId;
@override@JsonKey() final  String hubName;
@override@JsonKey() final  String email;
@override final  String role;
@override@JsonKey() final  String status;
@override@JsonKey() final  InvitedBy invitedBy;
@override final  DateTime? expiresAt;
@override@JsonKey() final  String link;

/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteCopyWith<_Invite> get copyWith => __$InviteCopyWithImpl<_Invite>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Invite&&(identical(other.id, id) || other.id == id)&&(identical(other.hubId, hubId) || other.hubId == hubId)&&(identical(other.hubName, hubName) || other.hubName == hubName)&&(identical(other.email, email) || other.email == email)&&(identical(other.role, role) || other.role == role)&&(identical(other.status, status) || other.status == status)&&(identical(other.invitedBy, invitedBy) || other.invitedBy == invitedBy)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.link, link) || other.link == link));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,hubId,hubName,email,role,status,invitedBy,expiresAt,link);
}

@override
String toString() {
    return 'Invite(id: $id, hubId: $hubId, hubName: $hubName, email: $email, role: $role, status: $status, invitedBy: $invitedBy, expiresAt: $expiresAt, link: $link)';
}


}

/// @nodoc
abstract mixin class _$InviteCopyWith<$Res> implements $InviteCopyWith<$Res> {
  factory _$InviteCopyWith(_Invite value, $Res Function(_Invite) _then) = __$InviteCopyWithImpl;
@override @useResult
$Res call({
 String id, String hubId, String hubName, String email, String role, String status, InvitedBy invitedBy, DateTime? expiresAt, String link
});


@override $InvitedByCopyWith<$Res> get invitedBy;

}
/// @nodoc
class __$InviteCopyWithImpl<$Res>
    implements _$InviteCopyWith<$Res> {
  __$InviteCopyWithImpl(this._self, this._then);

  final _Invite _self;
  final $Res Function(_Invite) _then;

/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? hubId = null,Object? hubName = null,Object? email = null,Object? role = null,Object? status = null,Object? invitedBy = null,Object? expiresAt = freezed,Object? link = null,}) {
  return _then(_Invite(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,hubId: null == hubId ? _self.hubId : hubId // ignore: cast_nullable_to_non_nullable
as String,hubName: null == hubName ? _self.hubName : hubName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,invitedBy: null == invitedBy ? _self.invitedBy : invitedBy // ignore: cast_nullable_to_non_nullable
as InvitedBy,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,link: null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of Invite
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvitedByCopyWith<$Res> get invitedBy {
  
  return $InvitedByCopyWith<$Res>(_self.invitedBy, (value) {
    return _then(_self.copyWith(invitedBy: value));
  });
}
}


/// @nodoc
mixin _$IceServer {

 List<String> get urls; String? get username; String? get credential;
/// Create a copy of IceServer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IceServerCopyWith<IceServer> get copyWith => _$IceServerCopyWithImpl<IceServer>(this as IceServer, _$identity);

  /// Serializes this IceServer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as IceServer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IceServer&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.credential, _this.credential) || other.credential == _this.credential));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as IceServer;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.urls),_this.username,_this.credential);
}

@override
String toString() {
  final _this = this as IceServer;
  return 'IceServer(urls: ${_this.urls}, username: ${_this.username}, credential: ${_this.credential})';
}


}

/// @nodoc
abstract mixin class $IceServerCopyWith<$Res>  {
  factory $IceServerCopyWith(IceServer value, $Res Function(IceServer) _then) = _$IceServerCopyWithImpl;
@useResult
$Res call({
 List<String> urls, String? username, String? credential
});




}
/// @nodoc
class _$IceServerCopyWithImpl<$Res>
    implements $IceServerCopyWith<$Res> {
  _$IceServerCopyWithImpl(this._self, this._then);

  final IceServer _self;
  final $Res Function(IceServer) _then;

/// Create a copy of IceServer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? urls = null,Object? username = freezed,Object? credential = freezed,}) {
  return _then(IceServer(
urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [IceServer].
extension IceServerPatterns on IceServer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IceServer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IceServer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IceServer value)  $default,){
final _that = this;
switch (_that) {
case _IceServer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IceServer value)?  $default,){
final _that = this;
switch (_that) {
case _IceServer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> urls,  String? username,  String? credential)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IceServer() when $default != null:
return $default(_that.urls,_that.username,_that.credential);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> urls,  String? username,  String? credential)  $default,) {final _that = this;
switch (_that) {
case _IceServer():
return $default(_that.urls,_that.username,_that.credential);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> urls,  String? username,  String? credential)?  $default,) {final _that = this;
switch (_that) {
case _IceServer() when $default != null:
return $default(_that.urls,_that.username,_that.credential);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _IceServer implements IceServer {
  const _IceServer({required  List<String> urls, this.username, this.credential}): _urls = urls;
  factory _IceServer.fromJson(Map<String, dynamic> json) => _$IceServerFromJson(json);

 final  List<String> _urls;
@override List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

@override final  String? username;
@override final  String? credential;

/// Create a copy of IceServer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IceServerCopyWith<_IceServer> get copyWith => __$IceServerCopyWithImpl<_IceServer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$IceServerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IceServer&&const DeepCollectionEquality().equals(other.urls, _urls)&&(identical(other.username, username) || other.username == username)&&(identical(other.credential, credential) || other.credential == credential));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_urls),username,credential);
}

@override
String toString() {
    return 'IceServer(urls: $urls, username: $username, credential: $credential)';
}


}

/// @nodoc
abstract mixin class _$IceServerCopyWith<$Res> implements $IceServerCopyWith<$Res> {
  factory _$IceServerCopyWith(_IceServer value, $Res Function(_IceServer) _then) = __$IceServerCopyWithImpl;
@override @useResult
$Res call({
 List<String> urls, String? username, String? credential
});




}
/// @nodoc
class __$IceServerCopyWithImpl<$Res>
    implements _$IceServerCopyWith<$Res> {
  __$IceServerCopyWithImpl(this._self, this._then);

  final _IceServer _self;
  final $Res Function(_IceServer) _then;

/// Create a copy of IceServer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? urls = null,Object? username = freezed,Object? credential = freezed,}) {
  return _then(_IceServer(
urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,username: freezed == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String?,credential: freezed == credential ? _self.credential : credential // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WifiNetwork {

 String get ssid; int get rssi; bool get secure; String? get band;
/// Create a copy of WifiNetwork
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WifiNetworkCopyWith<WifiNetwork> get copyWith => _$WifiNetworkCopyWithImpl<WifiNetwork>(this as WifiNetwork, _$identity);

  /// Serializes this WifiNetwork to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WifiNetwork;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WifiNetwork&&(identical(other.ssid, _this.ssid) || other.ssid == _this.ssid)&&(identical(other.rssi, _this.rssi) || other.rssi == _this.rssi)&&(identical(other.secure, _this.secure) || other.secure == _this.secure)&&(identical(other.band, _this.band) || other.band == _this.band));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WifiNetwork;
  return Object.hash(runtimeType,_this.ssid,_this.rssi,_this.secure,_this.band);
}

@override
String toString() {
  final _this = this as WifiNetwork;
  return 'WifiNetwork(ssid: ${_this.ssid}, rssi: ${_this.rssi}, secure: ${_this.secure}, band: ${_this.band})';
}


}

/// @nodoc
abstract mixin class $WifiNetworkCopyWith<$Res>  {
  factory $WifiNetworkCopyWith(WifiNetwork value, $Res Function(WifiNetwork) _then) = _$WifiNetworkCopyWithImpl;
@useResult
$Res call({
 String ssid, int rssi, bool secure, String? band
});




}
/// @nodoc
class _$WifiNetworkCopyWithImpl<$Res>
    implements $WifiNetworkCopyWith<$Res> {
  _$WifiNetworkCopyWithImpl(this._self, this._then);

  final WifiNetwork _self;
  final $Res Function(WifiNetwork) _then;

/// Create a copy of WifiNetwork
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ssid = null,Object? rssi = null,Object? secure = null,Object? band = freezed,}) {
  return _then(WifiNetwork(
ssid: null == ssid ? _self.ssid : ssid // ignore: cast_nullable_to_non_nullable
as String,rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,secure: null == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool,band: freezed == band ? _self.band : band // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WifiNetwork].
extension WifiNetworkPatterns on WifiNetwork {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WifiNetwork value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WifiNetwork() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WifiNetwork value)  $default,){
final _that = this;
switch (_that) {
case _WifiNetwork():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WifiNetwork value)?  $default,){
final _that = this;
switch (_that) {
case _WifiNetwork() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ssid,  int rssi,  bool secure,  String? band)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WifiNetwork() when $default != null:
return $default(_that.ssid,_that.rssi,_that.secure,_that.band);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ssid,  int rssi,  bool secure,  String? band)  $default,) {final _that = this;
switch (_that) {
case _WifiNetwork():
return $default(_that.ssid,_that.rssi,_that.secure,_that.band);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ssid,  int rssi,  bool secure,  String? band)?  $default,) {final _that = this;
switch (_that) {
case _WifiNetwork() when $default != null:
return $default(_that.ssid,_that.rssi,_that.secure,_that.band);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WifiNetwork implements WifiNetwork {
  const _WifiNetwork({required this.ssid, this.rssi = 0, this.secure = true, this.band});
  factory _WifiNetwork.fromJson(Map<String, dynamic> json) => _$WifiNetworkFromJson(json);

@override final  String ssid;
@override@JsonKey() final  int rssi;
@override@JsonKey() final  bool secure;
@override final  String? band;

/// Create a copy of WifiNetwork
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WifiNetworkCopyWith<_WifiNetwork> get copyWith => __$WifiNetworkCopyWithImpl<_WifiNetwork>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WifiNetworkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WifiNetwork&&(identical(other.ssid, ssid) || other.ssid == ssid)&&(identical(other.rssi, rssi) || other.rssi == rssi)&&(identical(other.secure, secure) || other.secure == secure)&&(identical(other.band, band) || other.band == band));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ssid,rssi,secure,band);
}

@override
String toString() {
    return 'WifiNetwork(ssid: $ssid, rssi: $rssi, secure: $secure, band: $band)';
}


}

/// @nodoc
abstract mixin class _$WifiNetworkCopyWith<$Res> implements $WifiNetworkCopyWith<$Res> {
  factory _$WifiNetworkCopyWith(_WifiNetwork value, $Res Function(_WifiNetwork) _then) = __$WifiNetworkCopyWithImpl;
@override @useResult
$Res call({
 String ssid, int rssi, bool secure, String? band
});




}
/// @nodoc
class __$WifiNetworkCopyWithImpl<$Res>
    implements _$WifiNetworkCopyWith<$Res> {
  __$WifiNetworkCopyWithImpl(this._self, this._then);

  final _WifiNetwork _self;
  final $Res Function(_WifiNetwork) _then;

/// Create a copy of WifiNetwork
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ssid = null,Object? rssi = null,Object? secure = null,Object? band = freezed,}) {
  return _then(_WifiNetwork(
ssid: null == ssid ? _self.ssid : ssid // ignore: cast_nullable_to_non_nullable
as String,rssi: null == rssi ? _self.rssi : rssi // ignore: cast_nullable_to_non_nullable
as int,secure: null == secure ? _self.secure : secure // ignore: cast_nullable_to_non_nullable
as bool,band: freezed == band ? _self.band : band // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
