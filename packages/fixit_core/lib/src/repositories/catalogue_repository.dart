import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/catalogue.dart';

/// Read-only access to admin-managed catalogue data. Because the app reads
/// these at runtime, admin changes appear without an app release.
abstract interface class CatalogueRepository {
  Future<List<Category>> fetchCategories();
  Future<List<Service>> fetchServices(int categoryId);

  /// Every active service (for search and "popular" lists).
  Future<List<Service>> fetchAllServices();
  Future<List<ServiceArea>> fetchServiceAreas();

  /// Named places inside the service areas, for place suggestions.
  Future<List<Locality>> fetchLocalities();
}

class SupabaseCatalogueRepository implements CatalogueRepository {
  SupabaseCatalogueRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<Category>> fetchCategories() async {
    final rows = await _client
        .from('categories')
        .select('id, slug, name, name_ne, icon, sort_order')
        .eq('active', true)
        .order('sort_order', ascending: true);
    return rows.map(Category.fromJson).toList();
  }

  @override
  Future<List<Service>> fetchServices(int categoryId) async {
    final rows = await _client
        .from('services')
        .select(_serviceColumns)
        .eq('category_id', categoryId)
        .eq('active', true)
        .order('sort_order', ascending: true);
    return rows.map(Service.fromJson).toList();
  }

  static const _serviceColumns =
      'id, category_id, name, name_ne, price_min, price_max, default_warranty_days, '
      'fixit_team_price, quick_chips';

  @override
  Future<List<Service>> fetchAllServices() async {
    final rows = await _client
        .from('services')
        .select(_serviceColumns)
        .eq('active', true)
        .order('category_id', ascending: true)
        .order('sort_order', ascending: true);
    return rows.map(Service.fromJson).toList();
  }

  @override
  Future<List<ServiceArea>> fetchServiceAreas() async {
    final rows = await _client
        .from('service_areas')
        .select('id, district, name, name_ne, lat, lng')
        .eq('active', true)
        .order('district', ascending: true)
        .order('name', ascending: true);
    return rows.map(ServiceArea.fromJson).toList();
  }

  @override
  Future<List<Locality>> fetchLocalities() async {
    final rows = await _client
        .from('localities')
        .select('id, district, name, name_ne, area_id')
        .order('name', ascending: true);
    return rows.map(Locality.fromJson).toList();
  }
}
