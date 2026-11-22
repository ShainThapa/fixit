import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'professional.freezed.dart';
part 'professional.g.dart';

/// A row of `public.professionals` (extra data for users with the
/// professional role).
@freezed
abstract class Professional with _$Professional {
  const factory Professional({
    required String id,
    @Default(ProType.independent) ProType proType,
    @Default(VerificationStatus.draft) VerificationStatus verificationStatus,
    String? verificationNote,
    String? bio,
    @Default(0) int experienceYears,
    @Default(0) double ratingAvg,
    @Default(0) int jobsCompleted,
    @Default(false) bool online,
  }) = _Professional;

  factory Professional.fromJson(Map<String, Object?> json) => _$ProfessionalFromJson(json);
}
