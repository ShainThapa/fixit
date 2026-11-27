// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalogue.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ServiceArea {

 int get id; District get district; String get name; String? get nameNe; double? get lat; double? get lng;
/// Create a copy of ServiceArea
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceAreaCopyWith<ServiceArea> get copyWith => _$ServiceAreaCopyWithImpl<ServiceArea>(this as ServiceArea, _$identity);

  /// Serializes this ServiceArea to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ServiceArea;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServiceArea&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameNe, _this.nameNe) || other.nameNe == _this.nameNe)&&(identical(other.lat, _this.lat) || other.lat == _this.lat)&&(identical(other.lng, _this.lng) || other.lng == _this.lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ServiceArea;
  return Object.hash(runtimeType,_this.id,_this.district,_this.name,_this.nameNe,_this.lat,_this.lng);
}

@override
String toString() {
  final _this = this as ServiceArea;
  return 'ServiceArea(id: ${_this.id}, district: ${_this.district}, name: ${_this.name}, nameNe: ${_this.nameNe}, lat: ${_this.lat}, lng: ${_this.lng})';
}


}

/// @nodoc
abstract mixin class $ServiceAreaCopyWith<$Res>  {
  factory $ServiceAreaCopyWith(ServiceArea value, $Res Function(ServiceArea) _then) = _$ServiceAreaCopyWithImpl;
@useResult
$Res call({
 int id, District district, String name, String? nameNe, double? lat, double? lng
});




}
/// @nodoc
class _$ServiceAreaCopyWithImpl<$Res>
    implements $ServiceAreaCopyWith<$Res> {
  _$ServiceAreaCopyWithImpl(this._self, this._then);

  final ServiceArea _self;
  final $Res Function(ServiceArea) _then;

/// Create a copy of ServiceArea
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? district = null,Object? name = null,Object? nameNe = freezed,Object? lat = freezed,Object? lng = freezed,}) {
  return _then(ServiceArea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ServiceArea].
extension ServiceAreaPatterns on ServiceArea {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServiceArea value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServiceArea() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServiceArea value)  $default,){
final _that = this;
switch (_that) {
case _ServiceArea():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServiceArea value)?  $default,){
final _that = this;
switch (_that) {
case _ServiceArea() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  District district,  String name,  String? nameNe,  double? lat,  double? lng)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServiceArea() when $default != null:
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  District district,  String name,  String? nameNe,  double? lat,  double? lng)  $default,) {final _that = this;
switch (_that) {
case _ServiceArea():
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.lat,_that.lng);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  District district,  String name,  String? nameNe,  double? lat,  double? lng)?  $default,) {final _that = this;
switch (_that) {
case _ServiceArea() when $default != null:
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.lat,_that.lng);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ServiceArea extends ServiceArea {
  const _ServiceArea({required this.id, required this.district, required this.name, this.nameNe, this.lat, this.lng}): super._();
  factory _ServiceArea.fromJson(Map<String, dynamic> json) => _$ServiceAreaFromJson(json);

@override final  int id;
@override final  District district;
@override final  String name;
@override final  String? nameNe;
@override final  double? lat;
@override final  double? lng;

/// Create a copy of ServiceArea
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceAreaCopyWith<_ServiceArea> get copyWith => __$ServiceAreaCopyWithImpl<_ServiceArea>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceAreaToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServiceArea&&(identical(other.id, id) || other.id == id)&&(identical(other.district, district) || other.district == district)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameNe, nameNe) || other.nameNe == nameNe)&&(identical(other.lat, lat) || other.lat == lat)&&(identical(other.lng, lng) || other.lng == lng));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,district,name,nameNe,lat,lng);
}

@override
String toString() {
    return 'ServiceArea(id: $id, district: $district, name: $name, nameNe: $nameNe, lat: $lat, lng: $lng)';
}


}

/// @nodoc
abstract mixin class _$ServiceAreaCopyWith<$Res> implements $ServiceAreaCopyWith<$Res> {
  factory _$ServiceAreaCopyWith(_ServiceArea value, $Res Function(_ServiceArea) _then) = __$ServiceAreaCopyWithImpl;
@override @useResult
$Res call({
 int id, District district, String name, String? nameNe, double? lat, double? lng
});




}
/// @nodoc
class __$ServiceAreaCopyWithImpl<$Res>
    implements _$ServiceAreaCopyWith<$Res> {
  __$ServiceAreaCopyWithImpl(this._self, this._then);

  final _ServiceArea _self;
  final $Res Function(_ServiceArea) _then;

/// Create a copy of ServiceArea
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? district = null,Object? name = null,Object? nameNe = freezed,Object? lat = freezed,Object? lng = freezed,}) {
  return _then(_ServiceArea(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,lat: freezed == lat ? _self.lat : lat // ignore: cast_nullable_to_non_nullable
as double?,lng: freezed == lng ? _self.lng : lng // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$Locality {

 int get id; District get district; String get name; String? get nameNe; int get areaId;
/// Create a copy of Locality
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LocalityCopyWith<Locality> get copyWith => _$LocalityCopyWithImpl<Locality>(this as Locality, _$identity);

  /// Serializes this Locality to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Locality;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Locality&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.district, _this.district) || other.district == _this.district)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameNe, _this.nameNe) || other.nameNe == _this.nameNe)&&(identical(other.areaId, _this.areaId) || other.areaId == _this.areaId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Locality;
  return Object.hash(runtimeType,_this.id,_this.district,_this.name,_this.nameNe,_this.areaId);
}

@override
String toString() {
  final _this = this as Locality;
  return 'Locality(id: ${_this.id}, district: ${_this.district}, name: ${_this.name}, nameNe: ${_this.nameNe}, areaId: ${_this.areaId})';
}


}

/// @nodoc
abstract mixin class $LocalityCopyWith<$Res>  {
  factory $LocalityCopyWith(Locality value, $Res Function(Locality) _then) = _$LocalityCopyWithImpl;
@useResult
$Res call({
 int id, District district, String name, String? nameNe, int areaId
});




}
/// @nodoc
class _$LocalityCopyWithImpl<$Res>
    implements $LocalityCopyWith<$Res> {
  _$LocalityCopyWithImpl(this._self, this._then);

  final Locality _self;
  final $Res Function(Locality) _then;

/// Create a copy of Locality
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? district = null,Object? name = null,Object? nameNe = freezed,Object? areaId = null,}) {
  return _then(Locality(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Locality].
extension LocalityPatterns on Locality {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Locality value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Locality() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Locality value)  $default,){
final _that = this;
switch (_that) {
case _Locality():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Locality value)?  $default,){
final _that = this;
switch (_that) {
case _Locality() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  District district,  String name,  String? nameNe,  int areaId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Locality() when $default != null:
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.areaId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  District district,  String name,  String? nameNe,  int areaId)  $default,) {final _that = this;
switch (_that) {
case _Locality():
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.areaId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  District district,  String name,  String? nameNe,  int areaId)?  $default,) {final _that = this;
switch (_that) {
case _Locality() when $default != null:
return $default(_that.id,_that.district,_that.name,_that.nameNe,_that.areaId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Locality extends Locality {
  const _Locality({required this.id, required this.district, required this.name, this.nameNe, required this.areaId}): super._();
  factory _Locality.fromJson(Map<String, dynamic> json) => _$LocalityFromJson(json);

@override final  int id;
@override final  District district;
@override final  String name;
@override final  String? nameNe;
@override final  int areaId;

/// Create a copy of Locality
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LocalityCopyWith<_Locality> get copyWith => __$LocalityCopyWithImpl<_Locality>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LocalityToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Locality&&(identical(other.id, id) || other.id == id)&&(identical(other.district, district) || other.district == district)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameNe, nameNe) || other.nameNe == nameNe)&&(identical(other.areaId, areaId) || other.areaId == areaId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,district,name,nameNe,areaId);
}

@override
String toString() {
    return 'Locality(id: $id, district: $district, name: $name, nameNe: $nameNe, areaId: $areaId)';
}


}

/// @nodoc
abstract mixin class _$LocalityCopyWith<$Res> implements $LocalityCopyWith<$Res> {
  factory _$LocalityCopyWith(_Locality value, $Res Function(_Locality) _then) = __$LocalityCopyWithImpl;
@override @useResult
$Res call({
 int id, District district, String name, String? nameNe, int areaId
});




}
/// @nodoc
class __$LocalityCopyWithImpl<$Res>
    implements _$LocalityCopyWith<$Res> {
  __$LocalityCopyWithImpl(this._self, this._then);

  final _Locality _self;
  final $Res Function(_Locality) _then;

/// Create a copy of Locality
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? district = null,Object? name = null,Object? nameNe = freezed,Object? areaId = null,}) {
  return _then(_Locality(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,district: null == district ? _self.district : district // ignore: cast_nullable_to_non_nullable
as District,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,areaId: null == areaId ? _self.areaId : areaId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Category {

 int get id; String get slug; String get name; String? get nameNe;/// Material Symbols icon name, e.g. "plumbing".
 String get icon; int get sortOrder;
/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCopyWith<Category> get copyWith => _$CategoryCopyWithImpl<Category>(this as Category, _$identity);

  /// Serializes this Category to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Category;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Category&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.slug, _this.slug) || other.slug == _this.slug)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameNe, _this.nameNe) || other.nameNe == _this.nameNe)&&(identical(other.icon, _this.icon) || other.icon == _this.icon)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Category;
  return Object.hash(runtimeType,_this.id,_this.slug,_this.name,_this.nameNe,_this.icon,_this.sortOrder);
}

@override
String toString() {
  final _this = this as Category;
  return 'Category(id: ${_this.id}, slug: ${_this.slug}, name: ${_this.name}, nameNe: ${_this.nameNe}, icon: ${_this.icon}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $CategoryCopyWith<$Res>  {
  factory $CategoryCopyWith(Category value, $Res Function(Category) _then) = _$CategoryCopyWithImpl;
@useResult
$Res call({
 int id, String slug, String name, String? nameNe, String icon, int sortOrder
});




}
/// @nodoc
class _$CategoryCopyWithImpl<$Res>
    implements $CategoryCopyWith<$Res> {
  _$CategoryCopyWithImpl(this._self, this._then);

  final Category _self;
  final $Res Function(Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nameNe = freezed,Object? icon = null,Object? sortOrder = null,}) {
  return _then(Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Category].
extension CategoryPatterns on Category {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Category value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Category value)  $default,){
final _that = this;
switch (_that) {
case _Category():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Category value)?  $default,){
final _that = this;
switch (_that) {
case _Category() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String slug,  String name,  String? nameNe,  String icon,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nameNe,_that.icon,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String slug,  String name,  String? nameNe,  String icon,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _Category():
return $default(_that.id,_that.slug,_that.name,_that.nameNe,_that.icon,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String slug,  String name,  String? nameNe,  String icon,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _Category() when $default != null:
return $default(_that.id,_that.slug,_that.name,_that.nameNe,_that.icon,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Category extends Category {
  const _Category({required this.id, required this.slug, required this.name, this.nameNe, this.icon = 'home_repair_service', this.sortOrder = 0}): super._();
  factory _Category.fromJson(Map<String, dynamic> json) => _$CategoryFromJson(json);

@override final  int id;
@override final  String slug;
@override final  String name;
@override final  String? nameNe;
/// Material Symbols icon name, e.g. "plumbing".
@override@JsonKey() final  String icon;
@override@JsonKey() final  int sortOrder;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryCopyWith<_Category> get copyWith => __$CategoryCopyWithImpl<_Category>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CategoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Category&&(identical(other.id, id) || other.id == id)&&(identical(other.slug, slug) || other.slug == slug)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameNe, nameNe) || other.nameNe == nameNe)&&(identical(other.icon, icon) || other.icon == icon)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,slug,name,nameNe,icon,sortOrder);
}

@override
String toString() {
    return 'Category(id: $id, slug: $slug, name: $name, nameNe: $nameNe, icon: $icon, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$CategoryCopyWith<$Res> implements $CategoryCopyWith<$Res> {
  factory _$CategoryCopyWith(_Category value, $Res Function(_Category) _then) = __$CategoryCopyWithImpl;
@override @useResult
$Res call({
 int id, String slug, String name, String? nameNe, String icon, int sortOrder
});




}
/// @nodoc
class __$CategoryCopyWithImpl<$Res>
    implements _$CategoryCopyWith<$Res> {
  __$CategoryCopyWithImpl(this._self, this._then);

  final _Category _self;
  final $Res Function(_Category) _then;

/// Create a copy of Category
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? slug = null,Object? name = null,Object? nameNe = freezed,Object? icon = null,Object? sortOrder = null,}) {
  return _then(_Category(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,slug: null == slug ? _self.slug : slug // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,icon: null == icon ? _self.icon : icon // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$Service {

 int get id; int get categoryId; String get name; String? get nameNe; int get priceMin; int get priceMax; int get defaultWarrantyDays;/// Price when Fixit Team does the job (null = same range).
 int? get fixitTeamPrice;/// Quick-pick problem chips, e.g. "leaking", "no water".
 List<String> get quickChips;
/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServiceCopyWith<Service> get copyWith => _$ServiceCopyWithImpl<Service>(this as Service, _$identity);

  /// Serializes this Service to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Service;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Service&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.nameNe, _this.nameNe) || other.nameNe == _this.nameNe)&&(identical(other.priceMin, _this.priceMin) || other.priceMin == _this.priceMin)&&(identical(other.priceMax, _this.priceMax) || other.priceMax == _this.priceMax)&&(identical(other.defaultWarrantyDays, _this.defaultWarrantyDays) || other.defaultWarrantyDays == _this.defaultWarrantyDays)&&(identical(other.fixitTeamPrice, _this.fixitTeamPrice) || other.fixitTeamPrice == _this.fixitTeamPrice)&&const DeepCollectionEquality().equals(other.quickChips, _this.quickChips));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Service;
  return Object.hash(runtimeType,_this.id,_this.categoryId,_this.name,_this.nameNe,_this.priceMin,_this.priceMax,_this.defaultWarrantyDays,_this.fixitTeamPrice,const DeepCollectionEquality().hash(_this.quickChips));
}

@override
String toString() {
  final _this = this as Service;
  return 'Service(id: ${_this.id}, categoryId: ${_this.categoryId}, name: ${_this.name}, nameNe: ${_this.nameNe}, priceMin: ${_this.priceMin}, priceMax: ${_this.priceMax}, defaultWarrantyDays: ${_this.defaultWarrantyDays}, fixitTeamPrice: ${_this.fixitTeamPrice}, quickChips: ${_this.quickChips})';
}


}

/// @nodoc
abstract mixin class $ServiceCopyWith<$Res>  {
  factory $ServiceCopyWith(Service value, $Res Function(Service) _then) = _$ServiceCopyWithImpl;
@useResult
$Res call({
 int id, int categoryId, String name, String? nameNe, int priceMin, int priceMax, int defaultWarrantyDays, int? fixitTeamPrice, List<String> quickChips
});




}
/// @nodoc
class _$ServiceCopyWithImpl<$Res>
    implements $ServiceCopyWith<$Res> {
  _$ServiceCopyWithImpl(this._self, this._then);

  final Service _self;
  final $Res Function(Service) _then;

/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? nameNe = freezed,Object? priceMin = null,Object? priceMax = null,Object? defaultWarrantyDays = null,Object? fixitTeamPrice = freezed,Object? quickChips = null,}) {
  return _then(Service(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,priceMin: null == priceMin ? _self.priceMin : priceMin // ignore: cast_nullable_to_non_nullable
as int,priceMax: null == priceMax ? _self.priceMax : priceMax // ignore: cast_nullable_to_non_nullable
as int,defaultWarrantyDays: null == defaultWarrantyDays ? _self.defaultWarrantyDays : defaultWarrantyDays // ignore: cast_nullable_to_non_nullable
as int,fixitTeamPrice: freezed == fixitTeamPrice ? _self.fixitTeamPrice : fixitTeamPrice // ignore: cast_nullable_to_non_nullable
as int?,quickChips: null == quickChips ? _self.quickChips : quickChips // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [Service].
extension ServicePatterns on Service {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Service value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Service() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Service value)  $default,){
final _that = this;
switch (_that) {
case _Service():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Service value)?  $default,){
final _that = this;
switch (_that) {
case _Service() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int categoryId,  String name,  String? nameNe,  int priceMin,  int priceMax,  int defaultWarrantyDays,  int? fixitTeamPrice,  List<String> quickChips)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Service() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.nameNe,_that.priceMin,_that.priceMax,_that.defaultWarrantyDays,_that.fixitTeamPrice,_that.quickChips);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int categoryId,  String name,  String? nameNe,  int priceMin,  int priceMax,  int defaultWarrantyDays,  int? fixitTeamPrice,  List<String> quickChips)  $default,) {final _that = this;
switch (_that) {
case _Service():
return $default(_that.id,_that.categoryId,_that.name,_that.nameNe,_that.priceMin,_that.priceMax,_that.defaultWarrantyDays,_that.fixitTeamPrice,_that.quickChips);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int categoryId,  String name,  String? nameNe,  int priceMin,  int priceMax,  int defaultWarrantyDays,  int? fixitTeamPrice,  List<String> quickChips)?  $default,) {final _that = this;
switch (_that) {
case _Service() when $default != null:
return $default(_that.id,_that.categoryId,_that.name,_that.nameNe,_that.priceMin,_that.priceMax,_that.defaultWarrantyDays,_that.fixitTeamPrice,_that.quickChips);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Service extends Service {
  const _Service({required this.id, required this.categoryId, required this.name, this.nameNe, required this.priceMin, required this.priceMax, this.defaultWarrantyDays = 30, this.fixitTeamPrice,  List<String> quickChips = const <String>[]}): _quickChips = quickChips,super._();
  factory _Service.fromJson(Map<String, dynamic> json) => _$ServiceFromJson(json);

@override final  int id;
@override final  int categoryId;
@override final  String name;
@override final  String? nameNe;
@override final  int priceMin;
@override final  int priceMax;
@override@JsonKey() final  int defaultWarrantyDays;
/// Price when Fixit Team does the job (null = same range).
@override final  int? fixitTeamPrice;
/// Quick-pick problem chips, e.g. "leaking", "no water".
 final  List<String> _quickChips;
/// Quick-pick problem chips, e.g. "leaking", "no water".
@override@JsonKey() List<String> get quickChips {
  if (_quickChips is EqualUnmodifiableListView) return _quickChips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_quickChips);
}


/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServiceCopyWith<_Service> get copyWith => __$ServiceCopyWithImpl<_Service>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ServiceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Service&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.nameNe, nameNe) || other.nameNe == nameNe)&&(identical(other.priceMin, priceMin) || other.priceMin == priceMin)&&(identical(other.priceMax, priceMax) || other.priceMax == priceMax)&&(identical(other.defaultWarrantyDays, defaultWarrantyDays) || other.defaultWarrantyDays == defaultWarrantyDays)&&(identical(other.fixitTeamPrice, fixitTeamPrice) || other.fixitTeamPrice == fixitTeamPrice)&&const DeepCollectionEquality().equals(other.quickChips, _quickChips));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,categoryId,name,nameNe,priceMin,priceMax,defaultWarrantyDays,fixitTeamPrice,const DeepCollectionEquality().hash(_quickChips));
}

@override
String toString() {
    return 'Service(id: $id, categoryId: $categoryId, name: $name, nameNe: $nameNe, priceMin: $priceMin, priceMax: $priceMax, defaultWarrantyDays: $defaultWarrantyDays, fixitTeamPrice: $fixitTeamPrice, quickChips: $quickChips)';
}


}

/// @nodoc
abstract mixin class _$ServiceCopyWith<$Res> implements $ServiceCopyWith<$Res> {
  factory _$ServiceCopyWith(_Service value, $Res Function(_Service) _then) = __$ServiceCopyWithImpl;
@override @useResult
$Res call({
 int id, int categoryId, String name, String? nameNe, int priceMin, int priceMax, int defaultWarrantyDays, int? fixitTeamPrice, List<String> quickChips
});




}
/// @nodoc
class __$ServiceCopyWithImpl<$Res>
    implements _$ServiceCopyWith<$Res> {
  __$ServiceCopyWithImpl(this._self, this._then);

  final _Service _self;
  final $Res Function(_Service) _then;

/// Create a copy of Service
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? name = null,Object? nameNe = freezed,Object? priceMin = null,Object? priceMax = null,Object? defaultWarrantyDays = null,Object? fixitTeamPrice = freezed,Object? quickChips = null,}) {
  return _then(_Service(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,nameNe: freezed == nameNe ? _self.nameNe : nameNe // ignore: cast_nullable_to_non_nullable
as String?,priceMin: null == priceMin ? _self.priceMin : priceMin // ignore: cast_nullable_to_non_nullable
as int,priceMax: null == priceMax ? _self.priceMax : priceMax // ignore: cast_nullable_to_non_nullable
as int,defaultWarrantyDays: null == defaultWarrantyDays ? _self.defaultWarrantyDays : defaultWarrantyDays // ignore: cast_nullable_to_non_nullable
as int,fixitTeamPrice: freezed == fixitTeamPrice ? _self.fixitTeamPrice : fixitTeamPrice // ignore: cast_nullable_to_non_nullable
as int?,quickChips: null == quickChips ? _self._quickChips : quickChips // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
