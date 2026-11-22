import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'profile.freezed.dart';
part 'profile.g.dart';

/// A row of `public.profiles` (one per auth user).
@freezed
abstract class Profile with _$Profile {
  const Profile._();

  const factory Profile({
    required String id,
    required UserRole role,
    @Default('') String fullName,
    String? phone,
    String? avatarUrl,
    @Default('en') String language,
    @Default(AccountStatus.active) AccountStatus status,

    /// Null until the user finishes profile setup.
    DateTime? onboardedAt,
  }) = _Profile;

  factory Profile.fromJson(Map<String, Object?> json) => _$ProfileFromJson(json);

  bool get isOnboarded => onboardedAt != null;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;
}
