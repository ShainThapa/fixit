import 'package:fixit_core/fixit_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the user is in the app's lifecycle. The router turns this into a
/// redirect, so every screen can assume the user is allowed to be there.
enum AppStage { misconfigured, loading, error, onboarding, signedOut, needsProfile, customer, professional, staff }

/// Pure function (no Flutter, no Supabase) so it is easy to unit test.
AppStage resolveStage({
  required bool configured,
  required bool onboardingSeen,
  required AsyncValue<AppUser?> auth,
  required AsyncValue<Profile?> profile,
}) {
  if (!configured) return AppStage.misconfigured;
  if (auth.hasError) return AppStage.error;
  if (!auth.hasValue) return AppStage.loading;

  final user = auth.value;
  if (user == null) {
    return onboardingSeen ? AppStage.signedOut : AppStage.onboarding;
  }

  if (profile.hasError) return AppStage.error;
  if (!profile.hasValue || profile.isLoading) return AppStage.loading;
  final p = profile.value;
  // The profile row is created by a database trigger at sign-up; if it is
  // missing something is wrong, so show the error screen with a retry.
  if (p == null) return AppStage.error;
  if (!p.isOnboarded) return AppStage.needsProfile;

  return switch (p.role) {
    UserRole.customer => AppStage.customer,
    UserRole.professional => AppStage.professional,
    UserRole.admin || UserRole.superAdmin => AppStage.staff,
  };
}

abstract final class Routes {
  static const config = '/config';
  static const splash = '/splash';
  static const error = '/error';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const verify = '/sign-in/verify';
  static const setup = '/setup';
  static const staffOnly = '/staff-only';

  // Customer tabs (Figma dock order).
  static const home = '/home';
  static const store = '/store';
  static const bookings = '/bookings';
  static const rewards = '/rewards';
  static const profile = '/profile';

  // Customer screens pushed over the tabs.
  static String book(int categoryId) => '/book/c/$categoryId';
  static const bookDescribe = '/book/describe';
  static const bookTime = '/book/time';
  static const bookPro = '/book/pro';
  static const bookConfirm = '/book/confirm';
  static const bookDone = '/book/done';
  static String proProfile(String id) => '/professional/$id';
  static String booking(String id) => '/booking/$id';
  static String track(String id) => '/booking/$id/track';
  static String chat(String id) => '/booking/$id/chat';
  static String review(String id) => '/booking/$id/review';
  static const records = '/records';
  static const householdHistory = '/records/history';
  static String record(String id) => '/record/$id';
  static String claim(String id) => '/record/$id/claim';
  static String product(String id) => '/product/$id';
  static const cart = '/cart';
  static const orders = '/orders';
  static String order(String id) => '/orders/$id';
  static const notifications = '/notifications';
  static const search = '/search';
  static const editProfile = '/account/edit';
  static const addresses = '/account/addresses';
  static const addressForm = '/account/address';
  static const paymentMethods = '/account/payments';
  static const appSettings = '/account/settings';
  static const help = '/account/help';
  static const legal = '/account/legal';

  // Professional tabs (Figma dock order) and screens.
  static const pro = '/pro';
  static const proRequests = '/pro/requests';
  static const proJobs = '/pro/schedule';
  static const proEarnings = '/pro/earnings';
  static const proMe = '/pro/me';
  static String proJob(String id) => '/pro/job/$id';
  static String proComplete(String id) => '/pro/job/$id/complete';
  static String proChat(String id) => '/pro/job/$id/chat';
  static String proAccepted(String id) => '/pro/accepted/$id';
  static const proClaims = '/pro/claims';
  static const proAvailability = '/pro/availability';
  static const proVerify = '/pro/verify';
  static const proSetup = '/pro/setup';

  /// Every path prefix a professional may visit (account screens are shared).
  static const proAreas = [pro, notifications, '/account'];

  /// Every path prefix a signed-in customer may visit.
  static const customerAreas = [
    home,
    store,
    bookings,
    rewards,
    profile,
    '/book',
    '/professional',
    '/booking',
    records,
    '/record',
    '/product',
    cart,
    orders,
    notifications,
    search,
    '/account',
  ];
}

/// Returns where to send the user, or null to stay on [location].
String? redirectFor(AppStage stage, String location) {
  bool at(List<String> allowed) => allowed.any((p) => location == p || location.startsWith('$p/'));

  final (allowed, home) = switch (stage) {
    AppStage.misconfigured => ([Routes.config], Routes.config),
    AppStage.loading => ([Routes.splash], Routes.splash),
    AppStage.error => ([Routes.error], Routes.error),
    AppStage.onboarding => ([Routes.onboarding], Routes.onboarding),
    AppStage.signedOut => ([Routes.welcome, Routes.signIn], Routes.welcome),
    AppStage.needsProfile => ([Routes.setup], Routes.setup),
    AppStage.customer => (Routes.customerAreas, Routes.home),
    AppStage.professional => (Routes.proAreas, Routes.pro),
    AppStage.staff => ([Routes.staffOnly], Routes.staffOnly),
  };
  return at(allowed) ? null : home;
}
