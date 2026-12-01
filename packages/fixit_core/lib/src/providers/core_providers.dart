import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/address.dart';
import '../models/catalogue.dart';
import '../models/customer.dart';
import '../models/pro.dart';
import '../models/profile.dart';
import '../models/professional.dart';
import '../repositories/auth_repository.dart';
import '../repositories/catalogue_repository.dart';
import '../repositories/customer_repositories.dart';
import '../repositories/pro_repository.dart';
import '../repositories/profile_repository.dart';
import '../repositories/push_repository.dart';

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
/// Shows the Google button only when the server can actually do it.
final googleSignInEnabledProvider = FutureProvider<bool>((ref) => ref.watch(authRepositoryProvider).isGoogleEnabled());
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
final localitiesProvider = FutureProvider<List<Locality>>(
  (ref) => ref.watch(catalogueRepositoryProvider).fetchLocalities(),
);

// ------------------------------------------------------- customer data -------
final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => SupabaseBookingRepository(ref.watch(supabaseClientProvider)),
);
final recordRepositoryProvider = Provider<RecordRepository>(
  (ref) => SupabaseRecordRepository(ref.watch(supabaseClientProvider)),
);
final storeRepositoryProvider = Provider<StoreRepository>(
  (ref) => SupabaseStoreRepository(ref.watch(supabaseClientProvider)),
);
final rewardsRepositoryProvider = Provider<RewardsRepository>(
  (ref) => SupabaseRewardsRepository(ref.watch(supabaseClientProvider)),
);
final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => SupabaseChatRepository(ref.watch(supabaseClientProvider)),
);
final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => SupabaseNotificationRepository(ref.watch(supabaseClientProvider)),
);
final pushTokenRepositoryProvider = Provider<PushTokenRepository>(
  (ref) => SupabasePushTokenRepository(ref.watch(supabaseClientProvider)),
);
final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => SupabaseAccountRepository(ref.watch(supabaseClientProvider)),
);

/// Re-reads per user: each of these depends on the signed-in user, so they
/// refresh on sign-in/out.
Future<T> _forUser<T>(Ref ref, T empty, Future<T> Function() load) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return empty;
  return load();
}

final allServicesProvider = FutureProvider<List<Service>>(
  (ref) => ref.watch(catalogueRepositoryProvider).fetchAllServices(),
);
final servicesForCategoryProvider = FutureProvider.family<List<Service>, int>(
  (ref, categoryId) => ref.watch(catalogueRepositoryProvider).fetchServices(categoryId),
);
final popularServicesProvider = FutureProvider<List<PopularService>>(
  (ref) => _forUser(ref, const [], () => ref.watch(bookingRepositoryProvider).popularServices()),
);

final myBookingsProvider = FutureProvider<List<Booking>>(
  (ref) => _forUser(ref, const [], () => ref.watch(bookingRepositoryProvider).myBookings()),
);
final bookingDetailProvider = FutureProvider.family<Booking?, String>(
  (ref, id) => ref.watch(bookingRepositoryProvider).bookingDetail(id),
);
final proProfileProvider = FutureProvider.family<ProProfile?, String>(
  (ref, id) => ref.watch(bookingRepositoryProvider).proProfile(id),
);

/// Realtime: ticks when one of my bookings changes.
final bookingChangesProvider = StreamProvider<void>((ref) async* {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return;
  yield* ref.watch(bookingRepositoryProvider).changes();
});

final myRecordsProvider = FutureProvider<List<ServiceRecord>>(
  (ref) => _forUser(ref, const [], () => ref.watch(recordRepositoryProvider).myRecords()),
);
final householdHistoryProvider = FutureProvider<HouseholdHistory>(
  (ref) => _forUser(ref, const HouseholdHistory(), () => ref.watch(recordRepositoryProvider).householdHistory()),
);

final productCategoriesProvider = FutureProvider<List<ProductCategory>>(
  (ref) => ref.watch(storeRepositoryProvider).categories(),
);
final productsProvider = FutureProvider<List<Product>>((ref) => ref.watch(storeRepositoryProvider).products());
final activePromosProvider = FutureProvider<List<PromoCode>>(
  (ref) => _forUser(ref, const [], () => ref.watch(storeRepositoryProvider).activePromos()),
);
final myOrdersProvider = FutureProvider<List<StoreOrder>>(
  (ref) => _forUser(ref, const [], () => ref.watch(storeRepositoryProvider).myOrders()),
);
final deliveryRulesProvider = FutureProvider<({int fee, int freeAbove})>(
  (ref) => ref.watch(storeRepositoryProvider).deliveryRules(),
);

final rewardsSummaryProvider = FutureProvider<RewardsSummary>(
  (ref) =>
      _forUser(ref, const RewardsSummary(ledger: [], rules: []), () => ref.watch(rewardsRepositoryProvider).summary()),
);
final rewardCatalogProvider = FutureProvider<List<RewardItem>>(
  (ref) => _forUser(ref, const [], () => ref.watch(rewardsRepositoryProvider).catalog()),
);
final myVouchersProvider = FutureProvider<List<Voucher>>(
  (ref) => _forUser(ref, const [], () => ref.watch(rewardsRepositoryProvider).myVouchers()),
);
final welcomeOfferProvider = FutureProvider<WelcomeOffer>(
  (ref) => _forUser(ref, const WelcomeOffer(), () => ref.watch(rewardsRepositoryProvider).welcomeOffer()),
);

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) async* {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) {
    yield const [];
    return;
  }
  // Newest first.
  yield* ref
      .watch(notificationRepositoryProvider)
      .watch()
      .map((list) => [...list]..sort((a, b) => b.createdAt.compareTo(a.createdAt)));
});
final unreadNotificationsProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).value?.where((n) => n.unread).length ?? 0,
);

final accountDetailsProvider = FutureProvider<AccountDetails>(
  (ref) => _forUser(ref, const AccountDetails(), () => ref.watch(accountRepositoryProvider).details()),
);
final faqsProvider = FutureProvider<List<Faq>>((ref) => ref.watch(accountRepositoryProvider).faqs());

// ---------------------------------------------------- professional data ------
final proRepositoryProvider = Provider<ProRepository>(
  (ref) => SupabaseProRepository(ref.watch(supabaseClientProvider)),
);

final proDashboardProvider = FutureProvider<ProDashboard>(
  (ref) => _forUser(ref, const ProDashboard(), () => ref.watch(proRepositoryProvider).dashboard()),
);
final proBonusesProvider = FutureProvider<List<int>>(
  (ref) => _forUser(ref, const [], () => ref.watch(proRepositoryProvider).bonuses()),
);
final proRequestsProvider = FutureProvider<List<ProJob>>(
  (ref) => _forUser(ref, const [], () => ref.watch(proRepositoryProvider).requests()),
);
final proJobsProvider = FutureProvider<List<ProJob>>(
  (ref) => _forUser(ref, const [], () => ref.watch(proRepositoryProvider).jobs()),
);
final proJobProvider = FutureProvider.family<ProJob?, String>((ref, id) => ref.watch(proRepositoryProvider).job(id));
final proEarningsProvider = FutureProvider<EarningsSummary>(
  (ref) => _forUser(ref, const EarningsSummary(jobs: []), () => ref.watch(proRepositoryProvider).earnings()),
);
final proClaimsProvider = FutureProvider<List<ProClaim>>(
  (ref) => _forUser(ref, const [], () => ref.watch(proRepositoryProvider).claims()),
);
final proAvailabilityProvider = FutureProvider<ProAvailability>(
  (ref) => _forUser(ref, const ProAvailability(), () => ref.watch(proRepositoryProvider).availability()),
);
final proSetupProvider = FutureProvider<ProSetup>(
  (ref) => _forUser(ref, const ProSetup(), () => ref.watch(proRepositoryProvider).setup()),
);

/// Realtime: ticks when one of my offers, jobs or claims changes.
final proChangesProvider = StreamProvider<void>((ref) async* {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return;
  yield* ref.watch(proRepositoryProvider).changes();
});
