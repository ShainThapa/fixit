// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'professional.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Professional {

 String get id; ProType get proType; VerificationStatus get verificationStatus; String? get verificationNote; String? get bio; int get experienceYears; double get ratingAvg; int get jobsCompleted; bool get online;
/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfessionalCopyWith<Professional> get copyWith => _$ProfessionalCopyWithImpl<Professional>(this as Professional, _$identity);

  /// Serializes this Professional to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Professional;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Professional&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.proType, _this.proType) || other.proType == _this.proType)&&(identical(other.verificationStatus, _this.verificationStatus) || other.verificationStatus == _this.verificationStatus)&&(identical(other.verificationNote, _this.verificationNote) || other.verificationNote == _this.verificationNote)&&(identical(other.bio, _this.bio) || other.bio == _this.bio)&&(identical(other.experienceYears, _this.experienceYears) || other.experienceYears == _this.experienceYears)&&(identical(other.ratingAvg, _this.ratingAvg) || other.ratingAvg == _this.ratingAvg)&&(identical(other.jobsCompleted, _this.jobsCompleted) || other.jobsCompleted == _this.jobsCompleted)&&(identical(other.online, _this.online) || other.online == _this.online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Professional;
  return Object.hash(runtimeType,_this.id,_this.proType,_this.verificationStatus,_this.verificationNote,_this.bio,_this.experienceYears,_this.ratingAvg,_this.jobsCompleted,_this.online);
}

@override
String toString() {
  final _this = this as Professional;
  return 'Professional(id: ${_this.id}, proType: ${_this.proType}, verificationStatus: ${_this.verificationStatus}, verificationNote: ${_this.verificationNote}, bio: ${_this.bio}, experienceYears: ${_this.experienceYears}, ratingAvg: ${_this.ratingAvg}, jobsCompleted: ${_this.jobsCompleted}, online: ${_this.online})';
}


}

/// @nodoc
abstract mixin class $ProfessionalCopyWith<$Res>  {
  factory $ProfessionalCopyWith(Professional value, $Res Function(Professional) _then) = _$ProfessionalCopyWithImpl;
@useResult
$Res call({
 String id, ProType proType, VerificationStatus verificationStatus, String? verificationNote, String? bio, int experienceYears, double ratingAvg, int jobsCompleted, bool online
});




}
/// @nodoc
class _$ProfessionalCopyWithImpl<$Res>
    implements $ProfessionalCopyWith<$Res> {
  _$ProfessionalCopyWithImpl(this._self, this._then);

  final Professional _self;
  final $Res Function(Professional) _then;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? proType = null,Object? verificationStatus = null,Object? verificationNote = freezed,Object? bio = freezed,Object? experienceYears = null,Object? ratingAvg = null,Object? jobsCompleted = null,Object? online = null,}) {
  return _then(Professional(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,proType: null == proType ? _self.proType : proType // ignore: cast_nullable_to_non_nullable
as ProType,verificationStatus: null == verificationStatus ? _self.verificationStatus : verificationStatus // ignore: cast_nullable_to_non_nullable
as VerificationStatus,verificationNote: freezed == verificationNote ? _self.verificationNote : verificationNote // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: null == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as int,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,jobsCompleted: null == jobsCompleted ? _self.jobsCompleted : jobsCompleted // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Professional].
extension ProfessionalPatterns on Professional {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Professional value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Professional() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Professional value)  $default,){
final _that = this;
switch (_that) {
case _Professional():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Professional value)?  $default,){
final _that = this;
switch (_that) {
case _Professional() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProType proType,  VerificationStatus verificationStatus,  String? verificationNote,  String? bio,  int experienceYears,  double ratingAvg,  int jobsCompleted,  bool online)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Professional() when $default != null:
return $default(_that.id,_that.proType,_that.verificationStatus,_that.verificationNote,_that.bio,_that.experienceYears,_that.ratingAvg,_that.jobsCompleted,_that.online);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProType proType,  VerificationStatus verificationStatus,  String? verificationNote,  String? bio,  int experienceYears,  double ratingAvg,  int jobsCompleted,  bool online)  $default,) {final _that = this;
switch (_that) {
case _Professional():
return $default(_that.id,_that.proType,_that.verificationStatus,_that.verificationNote,_that.bio,_that.experienceYears,_that.ratingAvg,_that.jobsCompleted,_that.online);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProType proType,  VerificationStatus verificationStatus,  String? verificationNote,  String? bio,  int experienceYears,  double ratingAvg,  int jobsCompleted,  bool online)?  $default,) {final _that = this;
switch (_that) {
case _Professional() when $default != null:
return $default(_that.id,_that.proType,_that.verificationStatus,_that.verificationNote,_that.bio,_that.experienceYears,_that.ratingAvg,_that.jobsCompleted,_that.online);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Professional implements Professional {
  const _Professional({required this.id, this.proType = ProType.independent, this.verificationStatus = VerificationStatus.draft, this.verificationNote, this.bio, this.experienceYears = 0, this.ratingAvg = 0, this.jobsCompleted = 0, this.online = false});
  factory _Professional.fromJson(Map<String, dynamic> json) => _$ProfessionalFromJson(json);

@override final  String id;
@override@JsonKey() final  ProType proType;
@override@JsonKey() final  VerificationStatus verificationStatus;
@override final  String? verificationNote;
@override final  String? bio;
@override@JsonKey() final  int experienceYears;
@override@JsonKey() final  double ratingAvg;
@override@JsonKey() final  int jobsCompleted;
@override@JsonKey() final  bool online;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfessionalCopyWith<_Professional> get copyWith => __$ProfessionalCopyWithImpl<_Professional>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfessionalToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Professional&&(identical(other.id, id) || other.id == id)&&(identical(other.proType, proType) || other.proType == proType)&&(identical(other.verificationStatus, verificationStatus) || other.verificationStatus == verificationStatus)&&(identical(other.verificationNote, verificationNote) || other.verificationNote == verificationNote)&&(identical(other.bio, bio) || other.bio == bio)&&(identical(other.experienceYears, experienceYears) || other.experienceYears == experienceYears)&&(identical(other.ratingAvg, ratingAvg) || other.ratingAvg == ratingAvg)&&(identical(other.jobsCompleted, jobsCompleted) || other.jobsCompleted == jobsCompleted)&&(identical(other.online, online) || other.online == online));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,proType,verificationStatus,verificationNote,bio,experienceYears,ratingAvg,jobsCompleted,online);
}

@override
String toString() {
    return 'Professional(id: $id, proType: $proType, verificationStatus: $verificationStatus, verificationNote: $verificationNote, bio: $bio, experienceYears: $experienceYears, ratingAvg: $ratingAvg, jobsCompleted: $jobsCompleted, online: $online)';
}


}

/// @nodoc
abstract mixin class _$ProfessionalCopyWith<$Res> implements $ProfessionalCopyWith<$Res> {
  factory _$ProfessionalCopyWith(_Professional value, $Res Function(_Professional) _then) = __$ProfessionalCopyWithImpl;
@override @useResult
$Res call({
 String id, ProType proType, VerificationStatus verificationStatus, String? verificationNote, String? bio, int experienceYears, double ratingAvg, int jobsCompleted, bool online
});




}
/// @nodoc
class __$ProfessionalCopyWithImpl<$Res>
    implements _$ProfessionalCopyWith<$Res> {
  __$ProfessionalCopyWithImpl(this._self, this._then);

  final _Professional _self;
  final $Res Function(_Professional) _then;

/// Create a copy of Professional
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? proType = null,Object? verificationStatus = null,Object? verificationNote = freezed,Object? bio = freezed,Object? experienceYears = null,Object? ratingAvg = null,Object? jobsCompleted = null,Object? online = null,}) {
  return _then(_Professional(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,proType: null == proType ? _self.proType : proType // ignore: cast_nullable_to_non_nullable
as ProType,verificationStatus: null == verificationStatus ? _self.verificationStatus : verificationStatus // ignore: cast_nullable_to_non_nullable
as VerificationStatus,verificationNote: freezed == verificationNote ? _self.verificationNote : verificationNote // ignore: cast_nullable_to_non_nullable
as String?,bio: freezed == bio ? _self.bio : bio // ignore: cast_nullable_to_non_nullable
as String?,experienceYears: null == experienceYears ? _self.experienceYears : experienceYears // ignore: cast_nullable_to_non_nullable
as int,ratingAvg: null == ratingAvg ? _self.ratingAvg : ratingAvg // ignore: cast_nullable_to_non_nullable
as double,jobsCompleted: null == jobsCompleted ? _self.jobsCompleted : jobsCompleted // ignore: cast_nullable_to_non_nullable
as int,online: null == online ? _self.online : online // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
