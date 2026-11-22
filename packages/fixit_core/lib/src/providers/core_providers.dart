import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address.dart';
import '../models/catalogue.dart';
import '../models/profile.dart';
import '../models/professional.dart';
import '../repositories/auth_repository.dart';
import '../repositories/catalogue_repository.dart';
import '../repositories/profile_repository.dart';

/// Overridden in `main()` once SharedPreferences has loaded.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider in main()'),
);

/// Whether Supabase config was supplied at build time. Overridden in main().
final supabaseConfiguredProvider = Provider<bool>((ref) => false);

final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);

// Repositories. Tests override these with fakes.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
);
final catalogueRepositoryProvider = Provider<CatalogueRepository>(
  (ref) => SupabaseCatalogueRepository(ref.watch(supabaseClientProvider)),
);

/// The signed-in user, or null.
final authStateProvider = StreamProvider<AppUser?>((ref) {
  if (!ref.watch(supabaseConfiguredProvider)) return Stream.value(null);
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// The signed-in user's profile. Re-fetched when the user changes; call
/// `ref.invalidate(currentProfileProvider)` after editing it.
final currentProfileProvider = FutureProvider<Profile?>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfile(user.id);
});

final currentProfessionalProvider = FutureProvider<Professional?>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).fetchProfessional(user.id);
});

final myAddressesProvider = FutureProvider<List<Address>>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return const [];
  return ref.watch(profileRepositoryProvider).fetchAddresses(user.id);
});

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(catalogueRepositoryProvider).fetchCategories(),
);

final serviceAreasProvider = FutureProvider<List<ServiceArea>>(
  (ref) => ref.watch(catalogueRepositoryProvider).fetchServiceAreas(),
);
