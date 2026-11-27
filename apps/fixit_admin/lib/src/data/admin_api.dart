import 'dart:typed_data';

import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A JSON row with typed getters, so screens stay short.
class J {
  const J(this.m);
  final Map<String, dynamic> m;

  dynamic operator [](String k) => m[k];
  String s(String k, [String fallback = '']) => m[k]?.toString() ?? fallback;
  String? sn(String k) => m[k]?.toString();
  int i(String k) => (m[k] as num?)?.toInt() ?? 0;
  double d(String k) => (m[k] as num?)?.toDouble() ?? 0;
  bool b(String k) => m[k] == true;
  DateTime? t(String k) => m[k] == null ? null : DateTime.tryParse(m[k].toString())?.toLocal();
  List<J> l(String k) => [for (final x in (m[k] as List? ?? const [])) J(Map<String, dynamic>.from(x as Map))];
  List<String> strings(String k) => [for (final x in (m[k] as List? ?? const [])) x.toString()];
  J o(String k) => J(Map<String, dynamic>.from((m[k] as Map?) ?? const {}));
  bool has(String k) => m[k] != null;
  String get id => s('id');
}

/// The admin console's whole data layer: SQL functions (rpc) and direct table
/// access. Row Level Security limits both to admins; the SQL functions check
/// the role again.
abstract interface class AdminApi {
  Future<dynamic> rpc(String fn, [Map<String, dynamic> params]);
  Future<List<J>> rows(String table, {String select, String? order, bool ascending});
  Future<void> upsert(String table, Map<String, dynamic> row, {String? onConflict});
  Future<void> update(String table, Map<String, dynamic> values, String column, Object value);
  Future<void> delete(String table, String column, Object value);
  Future<String?> signedUrl(String bucket, String path);

  /// Uploads [bytes] to a storage bucket at [path] (replacing any file there).
  Future<void> upload(String bucket, String path, Uint8List bytes, {required String contentType});

  /// Public URL of a file in a public bucket (e.g. product-images).
  String publicUrl(String bucket, String path);
}

class SupabaseAdminApi implements AdminApi {
  SupabaseAdminApi(this._c);
  final SupabaseClient _c;

  Future<T> _guard<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on PostgrestException catch (e) {
      throw AppFailure(e.message);
    } on StorageException catch (e) {
      throw AppFailure(e.message);
    } on Exception {
      throw const AppFailure('Could not reach Fixit. Check the connection and try again.');
    }
  }

  @override
  Future<dynamic> rpc(String fn, [Map<String, dynamic> params = const {}]) =>
      _guard(() => _c.rpc<dynamic>(fn, params: params));

  @override
  Future<List<J>> rows(String table, {String select = '*', String? order, bool ascending = true}) => _guard(() async {
    final q = _c.from(table).select(select);
    final res = order == null ? await q : await q.order(order, ascending: ascending);
    return [for (final r in res) J(r)];
  });

  @override
  Future<void> upsert(String table, Map<String, dynamic> row, {String? onConflict}) =>
      _guard(() => _c.from(table).upsert(row, onConflict: onConflict));

  @override
  Future<void> update(String table, Map<String, dynamic> values, String column, Object value) =>
      _guard(() => _c.from(table).update(values).eq(column, value));

  @override
  Future<void> delete(String table, String column, Object value) =>
      _guard(() => _c.from(table).delete().eq(column, value));

  @override
  Future<String?> signedUrl(String bucket, String path) =>
      _guard(() => _c.storage.from(bucket).createSignedUrl(path, 3600));

  @override
  Future<void> upload(String bucket, String path, Uint8List bytes, {required String contentType}) => _guard(
    () => _c.storage
        .from(bucket)
        .uploadBinary(path, bytes, fileOptions: FileOptions(contentType: contentType, upsert: true)),
  );

  @override
  String publicUrl(String bucket, String path) => _c.storage.from(bucket).getPublicUrl(path);
}

final adminApiProvider = Provider<AdminApi>((ref) => SupabaseAdminApi(ref.watch(supabaseClientProvider)));

List<J> _list(dynamic v) => [for (final x in (v as List? ?? const [])) J(Map<String, dynamic>.from(x as Map))];
J _obj(dynamic v) => J(Map<String, dynamic>.from((v as Map?) ?? const {}));

// One provider per data set; screens invalidate them after an action.
final dashboardProvider = FutureProvider<J>(
  (ref) async => _obj(await ref.watch(adminApiProvider).rpc('admin_dashboard')),
);
final prosProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_professionals')),
);
final areaChangesProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_area_change_requests')),
);
final customersProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_customers')),
);
final bookingsProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_bookings')),
);
final adminBookingProvider = FutureProvider.family<J, String>(
  (ref, id) async => _obj(await ref.watch(adminApiProvider).rpc('admin_booking_detail', {'p_booking': id})),
);
final candidatesProvider = FutureProvider.family<List<J>, String>(
  (ref, id) async => _list(await ref.watch(adminApiProvider).rpc('admin_candidates', {'p_booking': id})),
);
final claimsProvider = FutureProvider<J>((ref) async => _obj(await ref.watch(adminApiProvider).rpc('admin_claims')));
final payoutsProvider = FutureProvider<J>((ref) async => _obj(await ref.watch(adminApiProvider).rpc('admin_payouts')));
final auditProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_audit', {'p_limit': 500})),
);
final studyProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_study')),
);
final staffProvider = FutureProvider<List<J>>(
  (ref) async => _list(await ref.watch(adminApiProvider).rpc('admin_staff')),
);

final settingsRowsProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('app_settings', order: 'key'),
);
final categoriesAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('categories', order: 'sort_order'),
);
final servicesAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('services', order: 'sort_order'),
);
final areasAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('service_areas', order: 'name'),
);
final productsAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('products', order: 'name'),
);
final productCatsAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('product_categories', order: 'sort_order'),
);
final ordersAdminProvider = FutureProvider<List<J>>(
  (ref) => ref
      .watch(adminApiProvider)
      .rows(
        'orders',
        select: '*, order_items(name, qty, unit_price), profiles!orders_user_id_fkey(full_name, phone)',
        order: 'created_at',
        ascending: false,
      ),
);
final rewardRulesProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('reward_rules', order: 'key'),
);
final promosProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('promo_codes', order: 'created_at', ascending: false),
);
final rewardCatalogAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('reward_catalog', order: 'sort_order'),
);
final faqsAdminProvider = FutureProvider<List<J>>(
  (ref) => ref.watch(adminApiProvider).rows('faqs', order: 'sort_order'),
);
