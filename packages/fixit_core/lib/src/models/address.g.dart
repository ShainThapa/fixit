// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Address _$AddressFromJson(Map<String, dynamic> json) => _Address(
  id: json['id'] as String?,
  label: json['label'] as String? ?? 'Home',
  district: $enumDecode(_$DistrictEnumMap, json['district']),
  areaId: (json['area_id'] as num?)?.toInt(),
  wardTole: json['ward_tole'] as String,
  landmark: json['landmark'] as String,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
  isDefault: json['is_default'] as bool? ?? false,
);

Map<String, dynamic> _$AddressToJson(_Address instance) => <String, dynamic>{
  'id': instance.id,
  'label': instance.label,
  'district': _$DistrictEnumMap[instance.district]!,
  'area_id': instance.areaId,
  'ward_tole': instance.wardTole,
  'landmark': instance.landmark,
  'lat': instance.lat,
  'lng': instance.lng,
  'is_default': instance.isDefault,
};

const _$DistrictEnumMap = {
  District.kathmandu: 'kathmandu',
  District.lalitpur: 'lalitpur',
  District.bhaktapur: 'bhaktapur',
};
