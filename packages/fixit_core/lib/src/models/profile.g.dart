// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Profile _$ProfileFromJson(Map<String, dynamic> json) => _Profile(
  id: json['id'] as String,
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  fullName: json['full_name'] as String? ?? '',
  phone: json['phone'] as String?,
  avatarUrl: json['avatar_url'] as String?,
  language: json['language'] as String? ?? 'en',
  status:
      $enumDecodeNullable(_$AccountStatusEnumMap, json['status']) ??
      AccountStatus.active,
  onboardedAt: json['onboarded_at'] == null
      ? null
      : DateTime.parse(json['onboarded_at'] as String),
);

Map<String, dynamic> _$ProfileToJson(_Profile instance) => <String, dynamic>{
  'id': instance.id,
  'role': _$UserRoleEnumMap[instance.role]!,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'avatar_url': instance.avatarUrl,
  'language': instance.language,
  'status': _$AccountStatusEnumMap[instance.status]!,
  'onboarded_at': instance.onboardedAt?.toIso8601String(),
};

const _$UserRoleEnumMap = {
  UserRole.customer: 'customer',
  UserRole.professional: 'professional',
  UserRole.admin: 'admin',
  UserRole.superAdmin: 'super_admin',
};

const _$AccountStatusEnumMap = {
  AccountStatus.active: 'active',
  AccountStatus.suspended: 'suspended',
  AccountStatus.deleted: 'deleted',
};
