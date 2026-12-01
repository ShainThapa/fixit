import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/customer.dart';
import '../models/pro.dart';
import 'customer_repositories.dart';

/// Everything the professional app reads and writes.
abstract interface class ProRepository {
  Future<ProDashboard> dashboard();
  Future<void> setOnline(bool online);

  /// Expires overdue offers (moving those bookings on), then lists requests.
  Future<List<ProJob>> requests();
  Future<List<ProJob>> jobs();
  Future<ProJob?> job(String bookingId);

  /// Emits when one of my offers or jobs changes (Realtime).
  Stream<void> changes();

  Future<void> respondToOffer(String offerId, {required bool accept, RejectReason? reason});
  Future<void> setStatus(String bookingId, String status);
  Future<void> shareLocation(String bookingId, double lat, double lng);
  Future<void> handBack(String bookingId, String reason);
  Future<List<String>> uploadRecordPhotos(String bookingId, List<({String kind, PickedPhoto photo})> photos);
  Future<({String recordId, String invoiceNo, int total})> completeJob({
    required String bookingId,
    required List<String> scopeChips,
    required String scopeText,
    required List<({String name, int qty, int unitPrice, String? productId})> parts,
    required int labour,
    required int visit,
    required int warrantyDays,
    required List<({String kind, String path})> photos,
    required String notes,
    required PaymentMethod payment,
  });
  Future<void> rateCustomer({required String bookingId, required String customerId, required int rating, String body});

  Future<EarningsSummary> earnings();
  Future<List<ProClaim>> claims();

  /// Bonuses awarded so far (amounts in NPR); empty until the first one.
  Future<List<int>> bonuses();
  Future<String?> respondToClaim(String claimId, {required bool accept, DateTime? revisit, String? reason});

  Future<ProAvailability> availability();
  Future<void> saveAvailability(List<AvailabilityRange> ranges, int travelBufferMin);
  Future<void> addDayOff(DateTime day, String? reason);
  Future<void> removeDayOff(String id);

  Future<ProSetup> setup();
  /// [places] null leaves places and areas as they are (verified pros change
  /// them with [requestAreaChange]). The first place's area is the base.
  Future<void> saveSetup({
    required String bio,
    required int experienceYears,
    required String warrantyPolicy,
    required Set<int> categoryIds,
    required Set<int> serviceIds,
    required List<ProPlace>? places,
  });

  /// Asks an admin to approve new places and areas (verified pros only).
  Future<void> requestAreaChange({required List<ProPlace> places, required int baseAreaId, String? note});

  /// Uploads a profile photo and returns its public URL.
  Future<String> uploadAvatar(PickedPhoto photo);
  Future<void> uploadDocument(DocumentType type, PickedPhoto photo);
  Future<void> submitVerification();
  Future<String?> signedUrl(String bucket, String path);
}

Future<T> _guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on PostgrestException catch (e) {
    throw AppFailure(e.message);
  } on StorageException catch (e) {
    throw AppFailure('Upload failed: ${e.message}');
  } on AppFailure {
    rethrow;
  } on Exception {
    throw const AppFailure('Could not reach Fixit. Check your connection and try again.');
  }
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SupabaseProRepository implements ProRepository {
  SupabaseProRepository(this._client);
  final SupabaseClient _client;

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const AppFailure('Please sign in again.');
    return id;
  }

  @override
  Future<ProDashboard> dashboard() => _guard(() async {
    final j = await _client.rpc<dynamic>('pro_dashboard');
    return ProDashboard.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<void> setOnline(bool online) =>
      _guard(() => _client.from('professionals').update({'online': online}).eq('id', _uid));

  @override
  Future<List<ProJob>> requests() => _guard(() async {
    await _client.rpc<dynamic>('expire_offers');
    final rows = await _client.rpc<List<dynamic>>('pro_requests');
    return [for (final r in rows) ProJob.fromJson(Map<String, dynamic>.from(r as Map))];
  });

  @override
  Future<List<ProJob>> jobs() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('pro_jobs');
    return [for (final r in rows) ProJob.fromJson(Map<String, dynamic>.from(r as Map))];
  });

  @override
  Future<ProJob?> job(String bookingId) => _guard(() async {
    final j = await _client.rpc<dynamic>('pro_job_detail', params: {'p_booking': bookingId});
    return j == null ? null : ProJob.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Stream<void> changes() {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return const Stream.empty();
    late final StreamController<void> controller;
    RealtimeChannel? channel;
    controller = StreamController<void>(
      onListen: () {
        void ping(PostgresChangePayload _) {
          if (!controller.isClosed) controller.add(null);
        }

        channel = _client
            .channel('pro-$uid')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'booking_request_offers',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'professional_id', value: uid),
              callback: ping,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'bookings',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'pro_id', value: uid),
              callback: ping,
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'warranty_claims',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'professional_id', value: uid),
              callback: ping,
            )
            .subscribe();
      },
      onCancel: () async {
        if (channel != null) await _client.removeChannel(channel!);
      },
    );
    return controller.stream;
  }

  @override
  Future<void> respondToOffer(String offerId, {required bool accept, RejectReason? reason}) => _guard(
    () => _client.rpc<void>(
      'respond_to_offer',
      params: {'p_offer': offerId, 'p_accept': accept, 'p_reason': reason?.code},
    ),
  );

  @override
  Future<void> setStatus(String bookingId, String status) =>
      _guard(() => _client.rpc<void>('pro_set_status', params: {'p_booking': bookingId, 'p_status': status}));

  @override
  Future<void> shareLocation(String bookingId, double lat, double lng) => _guard(
    () => _client.from('pro_locations').upsert({
      'booking_id': bookingId,
      'professional_id': _uid,
      'lat': lat,
      'lng': lng,
    }),
  );

  @override
  Future<void> handBack(String bookingId, String reason) =>
      _guard(() => _client.rpc<void>('pro_drop_job', params: {'p_booking': bookingId, 'p_reason': reason}));

  @override
  Future<List<String>> uploadRecordPhotos(String bookingId, List<({String kind, PickedPhoto photo})> photos) =>
      _guard(() async {
        final paths = <String>[];
        for (var i = 0; i < photos.length; i++) {
          final path = '$_uid/$bookingId/${photos[i].kind}_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
          await _client.storage
              .from('record-photos')
              .uploadBinary(path, photos[i].photo.bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
          paths.add(path);
        }
        return paths;
      });

  @override
  Future<({String recordId, String invoiceNo, int total})> completeJob({
    required String bookingId,
    required List<String> scopeChips,
    required String scopeText,
    required List<({String name, int qty, int unitPrice, String? productId})> parts,
    required int labour,
    required int visit,
    required int warrantyDays,
    required List<({String kind, String path})> photos,
    required String notes,
    required PaymentMethod payment,
  }) => _guard(() async {
    final j = await _client.rpc<dynamic>(
      'complete_job',
      params: {
        'p_booking': bookingId,
        'p_scope_chips': scopeChips,
        'p_scope_text': scopeText,
        'p_parts': [
          for (final p in parts) {'name': p.name, 'qty': p.qty, 'unit_price': p.unitPrice, 'product_id': p.productId},
        ],
        'p_labour': labour,
        'p_visit': visit,
        'p_warranty_days': warrantyDays,
        'p_photos': [
          for (final p in photos) {'kind': p.kind, 'path': p.path},
        ],
        'p_notes': notes,
        'p_payment': payment.name,
      },
    );
    final m = Map<String, dynamic>.from(j as Map);
    return (
      recordId: m['record_id'] as String,
      invoiceNo: m['invoice_no'] as String,
      total: (m['total'] as num).toInt(),
    );
  });

  @override
  Future<void> rateCustomer({
    required String bookingId,
    required String customerId,
    required int rating,
    String body = '',
  }) => _guard(
    () => _client.from('reviews').insert({
      'booking_id': bookingId,
      'direction': 'pro_to_customer',
      'reviewer_id': _uid,
      'reviewee_id': customerId,
      'rating': rating,
      'body': body.trim().isEmpty ? null : body.trim(),
    }),
  );

  @override
  Future<EarningsSummary> earnings() => _guard(() async {
    final j = Map<String, dynamic>.from(await _client.rpc<dynamic>('pro_earnings') as Map);
    return EarningsSummary(
      jobs: [for (final x in j['jobs'] as List) EarningJob.fromJson(Map<String, dynamic>.from(x as Map))],
      payouts: [for (final x in j['payouts'] as List) Payout.fromJson(Map<String, dynamic>.from(x as Map))],
    );
  });

  @override
  Future<List<int>> bonuses() => _guard(() async {
    final rows = await _client.from('pro_bonuses').select('amount').eq('professional_id', _uid);
    return [for (final r in rows) (r['amount'] as num).toInt()];
  });

  @override
  Future<List<ProClaim>> claims() => _guard(() async {
    await _client.rpc<dynamic>('escalate_overdue_claims');
    final rows = await _client.rpc<List<dynamic>>('pro_claims');
    return [for (final r in rows) ProClaim.fromJson(Map<String, dynamic>.from(r as Map))];
  });

  @override
  Future<String?> respondToClaim(String claimId, {required bool accept, DateTime? revisit, String? reason}) =>
      _guard(() async {
        final id = await _client.rpc<dynamic>(
          'respond_to_claim',
          params: {
            'p_claim': claimId,
            'p_accept': accept,
            'p_revisit': revisit?.toUtc().toIso8601String(),
            'p_reason': reason,
          },
        );
        return id as String?;
      });

  @override
  Future<ProAvailability> availability() => _guard(() async {
    final uid = _uid;
    final rules = await _client
        .from('availability_rules')
        .select('weekday, start_time, end_time, max_bookings_day')
        .eq('professional_id', uid)
        .order('weekday', ascending: true)
        .order('start_time', ascending: true);
    final shifts = await _client
        .from('staff_shifts')
        .select('weekday, start_time, end_time')
        .eq('professional_id', uid)
        .order('weekday', ascending: true);
    final off = await _client
        .from('availability_exceptions')
        .select('id, day, reason')
        .eq('professional_id', uid)
        .gte('day', _date(DateTime.now()))
        .order('day', ascending: true);
    final holidays = await _client
        .from('public_holidays')
        .select('day, name, name_ne')
        .gte('day', _date(DateTime.now()))
        .order('day', ascending: true);
    final pro = await _client.from('professionals').select('travel_buffer_min').eq('id', uid).single();
    return ProAvailability(
      ranges: rules.map(AvailabilityRange.fromJson).toList(),
      shifts: shifts.map(AvailabilityRange.fromJson).toList(),
      daysOff: off.map(DayOff.fromJson).toList(),
      holidays: holidays.map(Holiday.fromJson).toList(),
      travelBufferMin: (pro['travel_buffer_min'] as num).toInt(),
    );
  });

  @override
  Future<void> saveAvailability(List<AvailabilityRange> ranges, int travelBufferMin) => _guard(
    () => _client.rpc<void>(
      'save_availability',
      params: {
        'p_rules': [for (final r in ranges) r.toJson()],
        'p_buffer': travelBufferMin,
      },
    ),
  );

  @override
  Future<void> addDayOff(DateTime day, String? reason) => _guard(
    () => _client.from('availability_exceptions').upsert({
      'professional_id': _uid,
      'day': _date(day),
      'reason': reason,
    }, onConflict: 'professional_id,day'),
  );

  @override
  Future<void> removeDayOff(String id) => _guard(() => _client.from('availability_exceptions').delete().eq('id', id));

  @override
  Future<ProSetup> setup() => _guard(() async {
    final uid = _uid;
    final pro = await _client
        .from('professionals')
        .select('bio, experience_years, warranty_policy, verification_status, base_area_id')
        .eq('id', uid)
        .single();
    final profile = await _client.from('profiles').select('avatar_url').eq('id', uid).single();
    final skills = await _client.from('professional_skills').select('category_id').eq('professional_id', uid);
    final services = await _client.from('professional_services').select('service_id').eq('professional_id', uid);
    final places = await _client
        .from('professional_places')
        .select('name, area_id')
        .eq('professional_id', uid)
        .order('created_at', ascending: true);
    final request = await _client
        .from('area_change_requests')
        .select('id, area_ids, base_area_id, places, status, note, admin_note, created_at')
        .eq('professional_id', uid)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
    final areas = await _client.from('professional_areas').select('area_id').eq('professional_id', uid);
    final docs = await _client
        .from('verification_documents')
        .select('doc_type, storage_path')
        .eq('professional_id', uid);
    final badges = await _client
        .from('verification_badges')
        .select('badge, checked_at, reference_no')
        .eq('professional_id', uid);
    return ProSetup(
      bio: pro['bio'] as String?,
      experienceYears: (pro['experience_years'] as num?)?.toInt() ?? 0,
      warrantyPolicy: pro['warranty_policy'] as String?,
      categoryIds: {for (final s in skills) (s['category_id'] as num).toInt()},
      serviceIds: {for (final s in services) (s['service_id'] as num).toInt()},
      areaIds: {for (final a in areas) (a['area_id'] as num).toInt()},
      places: [for (final p in places) ProPlace.fromJson(p)],
      baseAreaId: (pro['base_area_id'] as num?)?.toInt(),
      approved: pro['verification_status'] == 'approved',
      avatarUrl: profile['avatar_url'] as String?,
      latestAreaRequest: request == null ? null : AreaChangeRequest.fromJson(request),
      documents: {for (final d in docs) d['doc_type'] as String: d['storage_path'] as String},
      badges: ProCard.fromJson({'id': uid, 'full_name': '', 'badges': badges}).badges,
    );
  });

  @override
  Future<void> saveSetup({
    required String bio,
    required int experienceYears,
    required String warrantyPolicy,
    required Set<int> categoryIds,
    required Set<int> serviceIds,
    required List<ProPlace>? places,
  }) => _guard(() async {
    final uid = _uid;
    final areaIds = places == null ? null : {for (final p in places) p.areaId};
    await _client
        .from('professionals')
        .update({
          'bio': bio.trim().isEmpty ? null : bio.trim(),
          'experience_years': experienceYears,
          'warranty_policy': warrantyPolicy.trim().isEmpty ? null : warrantyPolicy.trim(),
          if (areaIds != null && areaIds.isNotEmpty) 'base_area_id': areaIds.first,
        })
        .eq('id', uid);
    await _client.from('professional_skills').delete().eq('professional_id', uid);
    if (categoryIds.isNotEmpty) {
      await _client.from('professional_skills').insert([
        for (final c in categoryIds) {'professional_id': uid, 'category_id': c},
      ]);
    }
    await _client.from('professional_services').delete().eq('professional_id', uid);
    if (serviceIds.isNotEmpty) {
      await _client.from('professional_services').insert([
        for (final s in serviceIds) {'professional_id': uid, 'service_id': s},
      ]);
    }
    if (places == null || areaIds == null) return;
    await _client.from('professional_areas').delete().eq('professional_id', uid);
    if (areaIds.isNotEmpty) {
      await _client.from('professional_areas').insert([
        for (final a in areaIds) {'professional_id': uid, 'area_id': a},
      ]);
    }
    await _client.from('professional_places').delete().eq('professional_id', uid);
    if (places.isNotEmpty) {
      await _client.from('professional_places').insert([
        for (final p in places) {'professional_id': uid, 'name': p.name, 'area_id': p.areaId},
      ]);
    }
  });

  @override
  Future<void> requestAreaChange({required List<ProPlace> places, required int baseAreaId, String? note}) => _guard(
    () => _client.rpc<void>(
      'pro_request_area_change',
      params: {'p_places': [for (final p in places) p.toJson()], 'p_base_area': baseAreaId, 'p_note': note},
    ),
  );

  @override
  Future<String> uploadAvatar(PickedPhoto photo) => _guard(() async {
    final uid = _uid;
    final path = '$uid/avatar.jpg';
    await _client.storage
        .from('avatars')
        .uploadBinary(path, photo.bytes, fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
    // The version query makes apps fetch the new photo instead of a cached one.
    final url = '${_client.storage.from('avatars').getPublicUrl(path)}?v=${DateTime.now().millisecondsSinceEpoch}';
    await _client.from('profiles').update({'avatar_url': url}).eq('id', uid);
    return url;
  });

  @override
  Future<void> uploadDocument(DocumentType type, PickedPhoto photo) => _guard(() async {
    final uid = _uid;
    final path = '$uid/${type.code}.jpg';
    await _client.storage
        .from('verification-docs')
        .uploadBinary(path, photo.bytes, fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
    await _client.from('verification_documents').upsert({
      'professional_id': uid,
      'doc_type': type.code,
      'storage_path': path,
      'uploaded_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'professional_id,doc_type');
  });

  @override
  Future<void> submitVerification() => _guard(() => _client.rpc<void>('submit_verification'));

  @override
  Future<String?> signedUrl(String bucket, String path) =>
      _guard(() => _client.storage.from(bucket).createSignedUrl(path, 3600));
}
