import 'dart:typed_data';

import 'package:fixit_admin/src/data/admin_api.dart';

/// In-memory admin backend: canned rpc results and tables, and a log of calls.
class FakeAdminApi implements AdminApi {
  final calls = <(String, Map<String, dynamic>)>[];
  final upserts = <(String, Map<String, dynamic>)>[];

  static final pro = {
    'id': 'p-1',
    'full_name': 'Nabin Poudel',
    'phone': '+9779841000201',
    'email': 'nabin.poudel@fixit.test',
    'account_status': 'active',
    'pro_type': 'independent',
    'verification_status': 'pending',
    'submitted_at': '2026-11-22T10:00:00Z',
    'experience_years': 2,
    'skills': ['Electrical'],
    'areas': ['Thamel', 'Maharajgunj'],
    'documents': [
      {'type': 'citizenship_front', 'path': 'p-1/citizenship_front.jpg'},
      {'type': 'citizenship_back', 'path': 'p-1/citizenship_back.jpg'},
      {'type': 'trade_certificate', 'path': 'p-1/trade_certificate.jpg'},
      {'type': 'selfie', 'path': 'p-1/selfie.jpg'},
    ],
    'badges': [],
    'shifts': [],
  };

  static final customer = {
    'id': 'c-1',
    'full_name': 'Aasha Sharma',
    'phone': '+9779841000401',
    'email': 'demo.customer@fixit.test',
    'status': 'active',
    'area': 'Baneshwor, Kathmandu',
    'bookings': 8,
    'completed': 5,
    'cancelled': 1,
    'spend': 12050,
    'open_complaints': 1,
    'points': 294,
    'last_booking': '2026-11-23T10:00:00Z',
    'last_service': 'Leaking tap',
    'addresses': [
      {'label': 'Home', 'line': 'Ward 10, Baneshwor (Opposite Everest Bank)'},
    ],
    'history': [
      {'ref': 'BK-000001', 'service': 'Leaking tap', 'status': 'on_the_way', 'at': '2026-11-23T11:20:00Z'},
    ],
  };

  @override
  Future<dynamic> rpc(String fn, [Map<String, dynamic> params = const {}]) async {
    calls.add((fn, params));
    return switch (fn) {
      'admin_dashboard' => {
        'customers': 5,
        'verified_pros': 16,
        'active_pros': 15,
        'active_bookings': 2,
        'pending_verifications': 3,
        'awaiting_dispatch': 1,
        'open_claims': 2,
        'escalated_claims': 0,
        'open_disputes': 0,
        'per_day': [
          {'day': '2026-11-22', 'bookings': 1},
          {'day': '2026-11-23', 'bookings': 2},
        ],
        'by_category': [
          {'name': 'Plumbing', 'bookings': 6},
          {'name': 'Electrical', 'bookings': 4},
        ],
        'top_areas': [
          {'name': 'Baneshwor', 'district': 'kathmandu', 'bookings': 6, 'fixit_team': 1},
        ],
        'low_stock': [
          {'id': 'x', 'name': 'Drain cleaner granules 500 g', 'stock': 3},
        ],
        'pending_pros': [
          {'id': 'p-1', 'name': 'Nabin Poudel', 'since': '2026-11-22T10:00:00Z'},
        ],
        'activity': [],
        'fallback_reasons': {'no_availability': 2},
      },
      'admin_professionals' => [pro],
      'admin_customers' => [customer],
      'admin_bookings' => [],
      'admin_claims' => {'claims': [], 'disputes': []},
      'admin_payouts' => {'due': [], 'history': []},
      'admin_audit' => [],
      'admin_staff' => [],
      'admin_study' => [
        {
          'id': 's1',
          'participant': 'P01',
          'device': 'Redmi',
          'sus': 85.0,
          'feedback': {'liked': 'Warranty', 'confusing': '', 'would_use': 'Yes'},
          'tasks': [
            {'task': 'book_plumber', 'outcome': 'success', 'seconds': 90, 'errors': 0, 'taps': 12},
            {'task': 'claim_warranty', 'outcome': 'fail', 'seconds': 120, 'errors': 2, 'taps': 20},
          ],
        },
      ],
      'admin_set_account_status' || 'admin_decide_verification' => null,
      _ => null,
    };
  }

  @override
  Future<List<J>> rows(String table, {String select = '*', String? order, bool ascending = true}) async => const [];

  @override
  Future<void> upsert(String table, Map<String, dynamic> row, {String? onConflict}) async => upserts.add((table, row));

  @override
  Future<void> update(String table, Map<String, dynamic> values, String column, Object value) async {}

  @override
  Future<void> delete(String table, String column, Object value) async {}

  @override
  Future<String?> signedUrl(String bucket, String path) async => null;

  final uploads = <(String, String, int)>[];

  @override
  Future<void> upload(String bucket, String path, Uint8List bytes, {required String contentType}) async =>
      uploads.add((bucket, path, bytes.length));

  @override
  String publicUrl(String bucket, String path) => 'https://storage.test/$bucket/$path';
}
