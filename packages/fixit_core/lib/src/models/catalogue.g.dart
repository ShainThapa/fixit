// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogue.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServiceArea _$ServiceAreaFromJson(Map<String, dynamic> json) => _ServiceArea(
  id: (json['id'] as num).toInt(),
  district: $enumDecode(_$DistrictEnumMap, json['district']),
  name: json['name'] as String,
  nameNe: json['name_ne'] as String?,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
);

Map<String, dynamic> _$ServiceAreaToJson(_ServiceArea instance) =>
    <String, dynamic>{
      'id': instance.id,
      'district': _$DistrictEnumMap[instance.district]!,
      'name': instance.name,
      'name_ne': instance.nameNe,
      'lat': instance.lat,
      'lng': instance.lng,
    };

const _$DistrictEnumMap = {
  District.kathmandu: 'kathmandu',
  District.lalitpur: 'lalitpur',
  District.bhaktapur: 'bhaktapur',
};

_Locality _$LocalityFromJson(Map<String, dynamic> json) => _Locality(
  id: (json['id'] as num).toInt(),
  district: $enumDecode(_$DistrictEnumMap, json['district']),
  name: json['name'] as String,
  nameNe: json['name_ne'] as String?,
  areaId: (json['area_id'] as num).toInt(),
);

Map<String, dynamic> _$LocalityToJson(_Locality instance) => <String, dynamic>{
  'id': instance.id,
  'district': _$DistrictEnumMap[instance.district]!,
  'name': instance.name,
  'name_ne': instance.nameNe,
  'area_id': instance.areaId,
};

_Category _$CategoryFromJson(Map<String, dynamic> json) => _Category(
  id: (json['id'] as num).toInt(),
  slug: json['slug'] as String,
  name: json['name'] as String,
  nameNe: json['name_ne'] as String?,
  icon: json['icon'] as String? ?? 'home_repair_service',
  sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$CategoryToJson(_Category instance) => <String, dynamic>{
  'id': instance.id,
  'slug': instance.slug,
  'name': instance.name,
  'name_ne': instance.nameNe,
  'icon': instance.icon,
  'sort_order': instance.sortOrder,
};

_Service _$ServiceFromJson(Map<String, dynamic> json) => _Service(
  id: (json['id'] as num).toInt(),
  categoryId: (json['category_id'] as num).toInt(),
  name: json['name'] as String,
  nameNe: json['name_ne'] as String?,
  priceMin: (json['price_min'] as num).toInt(),
  priceMax: (json['price_max'] as num).toInt(),
  defaultWarrantyDays: (json['default_warranty_days'] as num?)?.toInt() ?? 30,
  fixitTeamPrice: (json['fixit_team_price'] as num?)?.toInt(),
  quickChips:
      (json['quick_chips'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
);

Map<String, dynamic> _$ServiceToJson(_Service instance) => <String, dynamic>{
  'id': instance.id,
  'category_id': instance.categoryId,
  'name': instance.name,
  'name_ne': instance.nameNe,
  'price_min': instance.priceMin,
  'price_max': instance.priceMax,
  'default_warranty_days': instance.defaultWarrantyDays,
  'fixit_team_price': instance.fixitTeamPrice,
  'quick_chips': instance.quickChips,
};
