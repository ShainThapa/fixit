import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/catalogue.dart';

/// Read-only access to admin-managed catalogue data. Because the app reads
/// these at runtime, admin changes appear without an app release.
abstract interface class CatalogueRepository {
  Future<List<Category>> fetchCategories();
  Future<List<Service>> fetchServices(int categoryId);
  Future<List<ServiceArea>> fetchServiceAreas();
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
        .order('sort_order');
    return rows.map(Category.fromJson).toList();
  }

  @override
  Future<List<Service>> fetchServices(int categoryId) async {
    final rows = await _client
        .from('services')
        .select('id, category_id, name, name_ne, price_min, price_max, default_warranty_days')
        .eq('category_id', categoryId)
        .eq('active', true)
        .order('sort_order');
    return rows.map(Service.fromJson).toList();
  }

  @override
  Future<List<ServiceArea>> fetchServiceAreas() async {
    final rows = await _client
        .from('service_areas')
        .select('id, district, name, name_ne')
        .eq('active', true)
        .order('district')
        .order('name');
    return rows.map(ServiceArea.fromJson).toList();
  }
}
