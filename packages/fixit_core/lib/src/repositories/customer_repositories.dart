import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address.dart';
import '../models/catalogue.dart';
import '../models/customer.dart';

/// A user-facing failure from the backend (validation, permissions,
/// network). [message] is safe to show in a snackbar.
class AppFailure implements Exception {
  const AppFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Runs a backend call and turns SDK errors into [AppFailure]. The SQL
/// functions raise readable messages ("Pick a time at least 30 minutes from
/// now"), so those are passed through as they are.
Future<T> _guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on PostgrestException catch (e) {
    if (e.code == '23503') {
      throw const AppFailure('This item is still used elsewhere and can\'t be removed.');
    }
    throw AppFailure(e.message);
  } on StorageException catch (e) {
    throw AppFailure('Upload failed: ${e.message}');
  } on AuthException catch (e) {
    throw AppFailure(e.message);
  } on AppFailure {
    rethrow;
  } on Exception catch (_) {
    throw const AppFailure('Could not reach Fixit. Check your connection and try again.');
  }
}

String _uid(SupabaseClient c) {
  final id = c.auth.currentUser?.id;
  if (id == null) throw const AppFailure('Please sign in again.');
  return id;
}

String _photoName(int i, String original) {
  final ext = original.toLowerCase().endsWith('.webp') ? 'webp' : 'jpg';
  return '${DateTime.now().millisecondsSinceEpoch}_$i.$ext';
}

// ============================================================== bookings ====

abstract interface class BookingRepository {
  Future<List<TimeSlot>> availableSlots({required int serviceId, required int areaId, required DateTime day});

  /// [near] is the customer's pinned spot, if any; distances are measured
  /// from it instead of the area centre.
  Future<List<ProCard>> availablePros({
    required int serviceId,
    required int areaId,
    required DateTime start,
    required DateTime end,
    GeoPoint? near,
  });
  Future<DateTime?> earliestTeamSlot({required int serviceId, required int areaId, required DateTime from});
  Future<ProProfile?> proProfile(String proId);
  Future<BookingCreated> createBooking(BookingRequest request);
  Future<void> uploadBookingPhotos(String bookingId, List<PickedPhoto> photos);
  Future<List<Booking>> myBookings();
  Future<Booking?> bookingDetail(String bookingId);

  /// Emits whenever one of my bookings (or a pro's live location) changes.
  Stream<void> changes();
  Future<int> cancel(String bookingId, String reason);
  Future<void> reschedule(String bookingId, DateTime start);
  Future<void> reportProblem(String bookingId, String text);
  Future<int> submitReview({required String bookingId, required int rating, List<String> tags, String body});
  Future<List<PopularService>> popularServices();
  Future<String?> signedUrl(String bucket, String path);
}

typedef PopularService = ({Service service, String icon, double? rating, int bookings});

class SupabaseBookingRepository implements BookingRepository {
  SupabaseBookingRepository(this._client);
  final SupabaseClient _client;

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<TimeSlot>> availableSlots({required int serviceId, required int areaId, required DateTime day}) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'get_available_slots',
          params: {'p_service': serviceId, 'p_area': areaId, 'p_date': _date(day)},
        );
        return rows.cast<Map<String, dynamic>>().map(TimeSlot.fromJson).toList();
      });

  @override
  Future<List<ProCard>> availablePros({
    required int serviceId,
    required int areaId,
    required DateTime start,
    required DateTime end,
    GeoPoint? near,
  }) => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'available_pros',
      params: {
        'p_service': serviceId,
        'p_area': areaId,
        'p_start': start.toUtc().toIso8601String(),
        'p_end': end.toUtc().toIso8601String(),
        'p_lat': near?.lat,
        'p_lng': near?.lng,
      },
    );
    return rows.cast<Map<String, dynamic>>().map(ProCard.fromJson).toList();
  });

  @override
  Future<DateTime?> earliestTeamSlot({required int serviceId, required int areaId, required DateTime from}) =>
      _guard(() async {
        final v = await _client.rpc<dynamic>(
          'earliest_team_slot',
          params: {'p_service': serviceId, 'p_area': areaId, 'p_from': from.toUtc().toIso8601String()},
        );
        return v == null ? null : DateTime.parse(v as String).toLocal();
      });

  @override
  Future<ProProfile?> proProfile(String proId) => _guard(() async {
    final j = await _client.rpc<dynamic>('pro_profile', params: {'p_pro': proId});
    return j == null ? null : ProProfile.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<BookingCreated> createBooking(BookingRequest r) => _guard(() async {
    final j = await _client.rpc<dynamic>(
      'create_booking',
      params: {
        'p_service': r.serviceId,
        'p_address_id': r.addressId,
        'p_start': r.start?.toUtc().toIso8601String(),
        'p_asap': r.asap,
        'p_urgent': r.urgent,
        'p_chips': r.chips,
        'p_text': r.description,
        'p_payment': r.payment.name,
        'p_pro_id': r.proId,
        'p_use_team': r.useFixitTeam,
        'p_voucher_id': r.voucherId,
      },
    );
    return BookingCreated.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<void> uploadBookingPhotos(String bookingId, List<PickedPhoto> photos) => _guard(() async {
    final uid = _uid(_client);
    for (var i = 0; i < photos.length; i++) {
      final path = '$uid/$bookingId/${_photoName(i, photos[i].name)}';
      await _client.storage
          .from('booking-photos')
          .uploadBinary(path, photos[i].bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
      await _client.from('booking_photos').insert({'booking_id': bookingId, 'storage_path': path});
    }
  });

  @override
  Future<List<Booking>> myBookings() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_bookings');
    return rows.cast<Map<String, dynamic>>().map(Booking.fromJson).toList();
  });

  @override
  Future<Booking?> bookingDetail(String bookingId) => _guard(() async {
    final j = await _client.rpc<dynamic>('booking_detail', params: {'p_booking': bookingId});
    return j == null ? null : Booking.fromJson(Map<String, dynamic>.from(j as Map));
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
            .channel('customer-bookings-$uid')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'bookings',
              filter: PostgresChangeFilter(type: PostgresChangeFilterType.eq, column: 'customer_id', value: uid),
              callback: ping,
            )
            // RLS limits these to my own bookings.
            .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'pro_locations', callback: ping)
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'warranty_claims',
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
  Future<int> cancel(String bookingId, String reason) => _guard(() async {
    final fee = await _client.rpc<dynamic>('cancel_booking', params: {'p_booking': bookingId, 'p_reason': reason});
    return (fee as num?)?.toInt() ?? 0;
  });

  @override
  Future<void> reschedule(String bookingId, DateTime start) => _guard(
    () => _client.rpc<void>(
      'reschedule_booking',
      params: {'p_booking': bookingId, 'p_start': start.toUtc().toIso8601String()},
    ),
  );

  @override
  Future<void> reportProblem(String bookingId, String text) =>
      _guard(() => _client.rpc<void>('report_problem', params: {'p_booking': bookingId, 'p_text': text}));

  @override
  Future<int> submitReview({
    required String bookingId,
    required int rating,
    List<String> tags = const [],
    String body = '',
  }) => _guard(() async {
    final pts = await _client.rpc<dynamic>(
      'submit_review',
      params: {'p_booking': bookingId, 'p_rating': rating, 'p_tags': tags, 'p_body': body},
    );
    return (pts as num?)?.toInt() ?? 0;
  });

  @override
  Future<List<PopularService>> popularServices() => _guard(() async {
    final rows = await _client.rpc<dynamic>('popular_services', params: {'p_limit': 6});
    return [
      for (final j in (rows as List).cast<Map<String, dynamic>>())
        (
          service: Service.fromJson(j),
          icon: (j['icon'] as String?) ?? '',
          rating: (j['rating'] as num?)?.toDouble(),
          bookings: (j['bookings'] as num?)?.toInt() ?? 0,
        ),
    ];
  });

  @override
  Future<String?> signedUrl(String bucket, String path) =>
      _guard(() => _client.storage.from(bucket).createSignedUrl(path, 3600));
}

// =============================================================== records ====

abstract interface class RecordRepository {
  Future<List<ServiceRecord>> myRecords();
  Future<HouseholdHistory> householdHistory();
  Future<String> createClaim({
    required ServiceRecord record,
    required String description,
    List<PickedPhoto> photos,
    DateTime? preferredStart,
  });
}

class SupabaseRecordRepository implements RecordRepository {
  SupabaseRecordRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ServiceRecord>> myRecords() => _guard(() async {
    // Overdue claims move to the admin queue before we show their status.
    await _client.rpc<dynamic>('escalate_overdue_claims');
    final rows = await _client.rpc<List<dynamic>>('my_records');
    return rows.cast<Map<String, dynamic>>().map(ServiceRecord.fromJson).toList();
  });

  @override
  Future<HouseholdHistory> householdHistory() => _guard(() async {
    final j = await _client.rpc<dynamic>('household_history');
    return HouseholdHistory.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<String> createClaim({
    required ServiceRecord record,
    required String description,
    List<PickedPhoto> photos = const [],
    DateTime? preferredStart,
  }) => _guard(() async {
    final uid = _uid(_client);
    final paths = <String>[];
    for (var i = 0; i < photos.length; i++) {
      final path = '$uid/${record.bookingId}/claim_${_photoName(i, photos[i].name)}';
      await _client.storage
          .from('record-photos')
          .uploadBinary(path, photos[i].bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
      paths.add(path);
    }
    final id = await _client.rpc<dynamic>(
      'create_warranty_claim',
      params: {
        'p_record': record.id,
        'p_description': description,
        'p_photos': paths,
        'p_preferred_start': preferredStart?.toUtc().toIso8601String(),
      },
    );
    return id as String;
  });
}

// ================================================================= store ====

typedef PlacedOrder = ({String id, String ref, int total});

abstract interface class StoreRepository {
  Future<List<ProductCategory>> categories();
  Future<List<Product>> products();
  Future<List<PromoCode>> activePromos();
  Future<PromoCode?> findPromo(String code);
  Future<PlacedOrder> placeOrder({
    required List<CartLine> lines,
    required PaymentMethod payment,
    int points,
    String? promoCode,
    String? voucherId,
    String? addressId,
    String? bookingId,
    String? paymentRef,
  });
  Future<List<StoreOrder>> myOrders();
  Future<void> cancelOrder(String orderId);
  Future<({int fee, int freeAbove})> deliveryRules();
}

class SupabaseStoreRepository implements StoreRepository {
  SupabaseStoreRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<ProductCategory>> categories() => _guard(() async {
    final rows = await _client
        .from('product_categories')
        .select('id, name, name_ne')
        .order('sort_order', ascending: true);
    return rows.map(ProductCategory.fromJson).toList();
  });

  @override
  Future<List<Product>> products() => _guard(() async {
    final rows = await _client
        .from('products')
        .select('id, category_id, name, name_ne, description, image_path, price, stock, low_stock_at')
        .eq('active', true)
        .order('name', ascending: true);
    return [
      for (final r in rows)
        Product.fromJson({
          ...r,
          if (r['image_path'] != null)
            'image_url': _client.storage.from('product-images').getPublicUrl(r['image_path'] as String),
        }),
    ];
  });

  @override
  Future<List<PromoCode>> activePromos() => _guard(() async {
    final rows = await _client
        .from('promo_codes')
        .select('code, kind, amount, max_discount')
        .order('created_at', ascending: true);
    return rows.map(PromoCode.fromJson).toList();
  });

  @override
  Future<PromoCode?> findPromo(String code) => _guard(() async {
    final row = await _client
        .from('promo_codes')
        .select('code, kind, amount, max_discount')
        .eq('code', code.trim().toUpperCase())
        .maybeSingle();
    return row == null ? null : PromoCode.fromJson(row);
  });

  @override
  Future<PlacedOrder> placeOrder({
    required List<CartLine> lines,
    required PaymentMethod payment,
    int points = 0,
    String? promoCode,
    String? voucherId,
    String? addressId,
    String? bookingId,
    String? paymentRef,
  }) => _guard(() async {
    final j = await _client.rpc<dynamic>(
      'place_order',
      params: {
        'p_items': [
          for (final l in lines) {'product_id': l.product.id, 'qty': l.qty},
        ],
        'p_payment': payment.name,
        'p_points': points,
        'p_promo': promoCode,
        'p_voucher_id': voucherId,
        'p_address_id': addressId,
        'p_booking_id': bookingId,
        'p_payment_ref': paymentRef,
      },
    );
    final m = Map<String, dynamic>.from(j as Map);
    return (id: m['id'] as String, ref: m['ref'] as String, total: (m['total'] as num).toInt());
  });

  @override
  Future<List<StoreOrder>> myOrders() => _guard(() async {
    final rows = await _client.rpc<List<dynamic>>('my_orders');
    return rows.cast<Map<String, dynamic>>().map(StoreOrder.fromJson).toList();
  });

  @override
  Future<void> cancelOrder(String orderId) =>
      _guard(() => _client.rpc<void>('cancel_order', params: {'p_order': orderId}));

  @override
  Future<({int fee, int freeAbove})> deliveryRules() => _guard(() async {
    final rows = await _client.from('app_settings').select('key, value').inFilter('key', [
      'delivery_fee',
      'free_delivery_above',
    ]);
    int read(String k, int d) => (rows.where((r) => r['key'] == k).firstOrNull?['value'] as num?)?.toInt() ?? d;
    return (fee: read('delivery_fee', 100), freeAbove: read('free_delivery_above', 2000));
  });
}

// =============================================================== rewards ====

abstract interface class RewardsRepository {
  Future<RewardsSummary> summary();
  Future<List<RewardItem>> catalog();
  Future<List<Voucher>> myVouchers();
  Future<Voucher> redeem(int rewardId);
  Future<WelcomeOffer> welcomeOffer();

  /// Redeems the one-time welcome offer into a full-value voucher.
  Future<void> claimWelcomeOffer();
}

class SupabaseRewardsRepository implements RewardsRepository {
  SupabaseRewardsRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<RewardsSummary> summary() => _guard(() async {
    final uid = _uid(_client);
    final ledger = await _client
        .from('reward_ledger')
        .select('points, reason, booking_id, created_at')
        .eq('user_id', uid)
        .order('created_at', ascending: false);
    final rules = await _client.from('reward_rules').select('key, points, per_amount');
    return RewardsSummary(
      ledger: ledger.map(LedgerEntry.fromJson).toList(),
      rules: rules.map(RewardRule.fromJson).toList(),
    );
  });

  @override
  Future<List<RewardItem>> catalog() => _guard(() async {
    final rows = await _client.from('reward_catalog').select().order('sort_order', ascending: true);
    return rows.map(RewardItem.fromJson).toList();
  });

  @override
  Future<List<Voucher>> myVouchers() => _guard(() async {
    final rows = await _client
        .from('user_vouchers')
        .select('id, code, kind, value, category_id, expires_at, used_at, full_value')
        .eq('user_id', _uid(_client))
        .order('redeemed_at', ascending: false);
    return rows.map(Voucher.fromJson).toList();
  });

  @override
  Future<Voucher> redeem(int rewardId) => _guard(() async {
    final j = await _client.rpc<dynamic>('redeem_voucher', params: {'p_catalog': rewardId});
    return Voucher.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<WelcomeOffer> welcomeOffer() => _guard(() async {
    final j = await _client.rpc<dynamic>('welcome_offer_status');
    return WelcomeOffer.fromJson(Map<String, dynamic>.from(j as Map));
  });

  @override
  Future<void> claimWelcomeOffer() => _guard(() => _client.rpc<dynamic>('claim_welcome_offer'));
}

// ================================================================== chat ====

abstract interface class ChatRepository {
  String? get myId;
  Future<Conversation?> conversation(String conversationId);
  Stream<List<ChatMessage>> messages(String conversationId);
  Future<void> send(String conversationId, String body);
  Future<void> sendPhoto(String conversationId, String bookingId, PickedPhoto photo);
  Future<void> markRead(String conversationId);
  Future<String?> photoUrl(String path);
}

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._client);
  final SupabaseClient _client;

  @override
  String? get myId => _client.auth.currentUser?.id;

  @override
  Future<Conversation?> conversation(String conversationId) => _guard(() async {
    final row = await _client
        .from('conversations')
        .select('id, booking_id, closed_at')
        .eq('id', conversationId)
        .maybeSingle();
    return row == null ? null : Conversation.fromJson(row);
  });

  @override
  Stream<List<ChatMessage>> messages(String conversationId) => _client
      .from('messages')
      .stream(primaryKey: ['id'])
      .eq('conversation_id', conversationId)
      // stream() orders descending unless told otherwise.
      .order('created_at', ascending: true)
      .map((rows) => rows.map(ChatMessage.fromJson).toList());

  @override
  Future<void> send(String conversationId, String body) => _guard(
    () => _client.from('messages').insert({
      'conversation_id': conversationId,
      'sender_id': _uid(_client),
      'body': body.trim(),
    }),
  );

  @override
  Future<void> sendPhoto(String conversationId, String bookingId, PickedPhoto photo) => _guard(() async {
    final uid = _uid(_client);
    final path = '$uid/$bookingId/${_photoName(0, photo.name)}';
    await _client.storage
        .from('chat-photos')
        .uploadBinary(path, photo.bytes, fileOptions: const FileOptions(contentType: 'image/jpeg'));
    await _client.from('messages').insert({'conversation_id': conversationId, 'sender_id': uid, 'photo_path': path});
  });

  @override
  Future<void> markRead(String conversationId) => _guard(
    () => _client
        .from('messages')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('conversation_id', conversationId)
        .neq('sender_id', _uid(_client))
        .isFilter('read_at', null),
  );

  @override
  Future<String?> photoUrl(String path) =>
      _guard(() => _client.storage.from('chat-photos').createSignedUrl(path, 3600));
}

// ========================================================= notifications ====

abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watch();
  Future<void> markRead(int id);
  Future<void> markAllRead();
}

class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository(this._client);
  final SupabaseClient _client;

  @override
  Stream<List<AppNotification>> watch() {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return Stream.value(const []);
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .order('created_at', ascending: true)
        .limit(100)
        .map((rows) => rows.map(AppNotification.fromJson).toList());
  }

  @override
  Future<void> markRead(int id) => _guard(
    () => _client.from('notifications').update({'read_at': DateTime.now().toUtc().toIso8601String()}).eq('id', id),
  );

  @override
  Future<void> markAllRead() => _guard(
    () => _client
        .from('notifications')
        .update({'read_at': DateTime.now().toUtc().toIso8601String()})
        .eq('user_id', _uid(_client))
        .isFilter('read_at', null),
  );
}

// =============================================================== account ====

abstract interface class AccountRepository {
  Future<AccountDetails> details();
  Future<void> updateProfile({required String fullName, required String? phone});
  Future<void> setPreferredPayment(PaymentMethod method);
  Future<void> setNotificationPrefs(NotificationPrefs prefs);
  Future<void> saveAddress(Address address);
  Future<void> deleteAddress(String id);
  Future<void> setDefaultAddress(String id);
  Future<List<Faq>> faqs();
  Future<void> deleteAccount();

  /// Admin-set values the customer needs to see (fees, limits).
  Future<Map<String, Object?>> appSettings();
}

class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<AccountDetails> details() => _guard(() async {
    final uid = _uid(_client);
    final row = await _client
        .from('profiles')
        .select('preferred_payment, notification_prefs, referral_code')
        .eq('id', uid)
        .single();
    return AccountDetails(
      email: _client.auth.currentUser?.email,
      preferredPayment: PaymentMethod.parse(row['preferred_payment']),
      prefs: NotificationPrefs.fromJson(row['notification_prefs'] as Map<String, dynamic>?),
      referralCode: row['referral_code'] as String?,
    );
  });

  @override
  Future<void> updateProfile({required String fullName, required String? phone}) => _guard(
    () => _client.from('profiles').update({'full_name': fullName.trim(), 'phone': phone}).eq('id', _uid(_client)),
  );

  @override
  Future<void> setPreferredPayment(PaymentMethod method) =>
      _guard(() => _client.from('profiles').update({'preferred_payment': method.name}).eq('id', _uid(_client)));

  @override
  Future<void> setNotificationPrefs(NotificationPrefs prefs) =>
      _guard(() => _client.from('profiles').update({'notification_prefs': prefs.toJson()}).eq('id', _uid(_client)));

  @override
  Future<void> saveAddress(Address a) => _guard(() async {
    final uid = _uid(_client);
    final data = {
      'user_id': uid,
      'label': a.label.trim().isEmpty ? 'Home' : a.label.trim(),
      'district': a.district.name,
      'area_id': a.areaId,
      'locality': (a.locality?.trim().isEmpty ?? true) ? null : a.locality!.trim(),
      'ward_tole': a.wardTole.trim(),
      'landmark': a.landmark.trim(),
      'lat': a.lat,
      'lng': a.lng,
    };
    if (a.id == null) {
      final existing = await _client.from('addresses').select('id').eq('user_id', uid);
      final row = await _client
          .from('addresses')
          .insert({...data, 'is_default': existing.isEmpty})
          .select('id')
          .single();
      if (a.isDefault && existing.isNotEmpty) await setDefaultAddress(row['id'] as String);
    } else {
      await _client.from('addresses').update(data).eq('id', a.id!);
      if (a.isDefault) await setDefaultAddress(a.id!);
    }
  });

  @override
  Future<void> deleteAddress(String id) => _guard(() => _client.from('addresses').delete().eq('id', id));

  @override
  Future<void> setDefaultAddress(String id) =>
      _guard(() => _client.rpc<void>('set_default_address', params: {'p_address': id}));

  @override
  Future<List<Faq>> faqs() => _guard(() async {
    final rows = await _client.from('faqs').select().order('sort_order', ascending: true);
    return rows.map(Faq.fromJson).toList();
  });

  @override
  Future<void> deleteAccount() => _guard(() => _client.rpc<void>('delete_my_account'));

  @override
  Future<Map<String, Object?>> appSettings() => _guard(() async {
    final rows = await _client.from('app_settings').select('key, value');
    return {for (final r in rows) r['key'] as String: r['value']};
  });
}
