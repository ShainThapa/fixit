import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address.dart';
import '../models/profile.dart';
import '../models/professional.dart';

abstract interface class ProfileRepository {
  Future<Profile?> fetchProfile(String userId);

  /// Returns null if the user has no `professionals` row.
  Future<Professional?> fetchProfessional(String userId);

  Future<List<Address>> fetchAddresses(String userId);

  /// Saves profile setup in one transaction (see `complete_onboarding` SQL).
  Future<void> completeOnboarding(OnboardingData data);

  Future<void> updateLanguage(String userId, String languageCode);
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<Profile?> fetchProfile(String userId) async {
    final row = await _client
        .from('profiles')
        .select('id, role, full_name, phone, avatar_url, language, status, onboarded_at')
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  }

  @override
  Future<Professional?> fetchProfessional(String userId) async {
    final row = await _client
        .from('professionals')
        .select(
          'id, pro_type, verification_status, verification_note, bio, '
          'experience_years, rating_avg, jobs_completed, online',
        )
        .eq('id', userId)
        .maybeSingle();
    return row == null ? null : Professional.fromJson(row);
  }

  @override
  Future<List<Address>> fetchAddresses(String userId) async {
    final rows = await _client
        .from('addresses')
        .select('id, label, district, area_id, locality, ward_tole, landmark, lat, lng, is_default')
        .eq('user_id', userId)
        .order('is_default', ascending: false);
    return rows.map(Address.fromJson).toList();
  }

  @override
  Future<void> completeOnboarding(OnboardingData data) async {
    final a = data.address;
    await _client.rpc<void>(
      'complete_onboarding',
      params: {
        'p_role': data.role.name,
        'p_full_name': data.fullName.trim(),
        'p_phone': data.phone,
        'p_language': data.language,
        'p_district': a.district.name,
        'p_area_id': a.areaId,
        'p_ward_tole': a.wardTole.trim(),
        'p_landmark': a.landmark.trim(),
        'p_lat': a.lat,
        'p_lng': a.lng,
        'p_locality': a.locality?.trim(),
      },
    );
  }

  @override
  Future<void> updateLanguage(String userId, String languageCode) async {
    await _client.from('profiles').update({'language': languageCode}).eq('id', userId);
  }
}
