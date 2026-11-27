import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'address.freezed.dart';
part 'address.g.dart';

/// A saved customer address. Nepali addresses rely on landmarks, so
/// [landmark] is required; the map pin is optional until P2 adds the picker.
@freezed
abstract class Address with _$Address {
  const factory Address({
    String? id,
    @Default('Home') String label,
    required District district,
    int? areaId,

    /// The place name the customer typed (e.g. Dhapakhel); [areaId] is the
    /// service area it belongs to.
    String? locality,
    required String wardTole,
    required String landmark,
    double? lat,
    double? lng,
    @Default(false) bool isDefault,
  }) = _Address;

  factory Address.fromJson(Map<String, Object?> json) => _$AddressFromJson(json);
}

/// Everything collected on the profile-setup screen, sent to the
/// `complete_onboarding` database function in one call.
@freezed
abstract class OnboardingData with _$OnboardingData {
  const factory OnboardingData({
    required UserRole role,
    required String fullName,
    required String phone,
    required String language,
    required Address address,
  }) = _OnboardingData;
}
