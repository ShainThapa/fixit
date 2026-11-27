// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'professional.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Professional _$ProfessionalFromJson(Map<String, dynamic> json) =>
    _Professional(
      id: json['id'] as String,
      proType:
          $enumDecodeNullable(_$ProTypeEnumMap, json['pro_type']) ??
          ProType.independent,
      verificationStatus:
          $enumDecodeNullable(
            _$VerificationStatusEnumMap,
            json['verification_status'],
          ) ??
          VerificationStatus.draft,
      verificationNote: json['verification_note'] as String?,
      bio: json['bio'] as String?,
      experienceYears: (json['experience_years'] as num?)?.toInt() ?? 0,
      ratingAvg: (json['rating_avg'] as num?)?.toDouble() ?? 0,
      jobsCompleted: (json['jobs_completed'] as num?)?.toInt() ?? 0,
      online: json['online'] as bool? ?? false,
    );

Map<String, dynamic> _$ProfessionalToJson(_Professional instance) =>
    <String, dynamic>{
      'id': instance.id,
      'pro_type': _$ProTypeEnumMap[instance.proType]!,
      'verification_status':
          _$VerificationStatusEnumMap[instance.verificationStatus]!,
      'verification_note': instance.verificationNote,
      'bio': instance.bio,
      'experience_years': instance.experienceYears,
      'rating_avg': instance.ratingAvg,
      'jobs_completed': instance.jobsCompleted,
      'online': instance.online,
    };

const _$ProTypeEnumMap = {
  ProType.independent: 'independent',
  ProType.fixitTeam: 'fixit_team',
};

const _$VerificationStatusEnumMap = {
  VerificationStatus.draft: 'draft',
  VerificationStatus.pending: 'pending',
  VerificationStatus.approved: 'approved',
  VerificationStatus.needsInfo: 'needs_info',
  VerificationStatus.rejected: 'rejected',
};
