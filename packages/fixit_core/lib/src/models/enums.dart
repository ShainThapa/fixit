import 'package:json_annotation/json_annotation.dart';

/// Mirrors the Postgres `user_role` enum.
enum UserRole {
  customer,
  professional,
  admin,
  @JsonValue('super_admin')
  superAdmin;

  bool get isStaff => this == admin || this == superAdmin;
}

enum AccountStatus { active, suspended, deleted }

/// The three districts of the Kathmandu Valley that Fixit serves.
enum District { kathmandu, lalitpur, bhaktapur }

enum VerificationStatus {
  draft,
  pending,
  approved,
  @JsonValue('needs_info')
  needsInfo,
  rejected,
}

enum ProType {
  independent,
  @JsonValue('fixit_team')
  fixitTeam,
}

enum AppLanguage {
  en,
  ne;

  static AppLanguage fromCode(String? code) => code == 'ne' ? AppLanguage.ne : AppLanguage.en;
}
